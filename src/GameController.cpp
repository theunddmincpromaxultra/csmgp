// Implementation of GameController.
//
// Persistence layout on disk:
//
//   <AppDataLocation>/saves/slot_<n>.json
//
// Each slot stores:
//   {
//     "version": 1,
//     "manager": "...",
//     "team": "...", "tag": "...", "logo": "qrc:/...",
//     "isCustom": true|false,
//     "budget": int, "reputation": int,
//     "matchesPlayed": int, "wins": int, "losses": int,
//     "trophies": int, "week": int,
//     "roster": [ { ...player... }, ... ],
//     "savedAt": "ISO 8601 string"
//   }
//
// Settings (background, music volume, music on/off) are kept in QSettings
// because they're global (not per slot).
#include "GameController.h"

#include "TeamModel.h"
#include "SaveSlotModel.h"
#include "RosterModel.h"
#include "FreeAgentsModel.h"

#include <QCoreApplication>
#include <QDate>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPair>
#include <QRandomGenerator>
#include <QSettings>
#include <QStandardPaths>
#include <QUrl>
#include <QVariantList>

namespace {
constexpr int kMaxSlots = 6;

// Russian calendar labels. The HUD displays the date in Cyrillic so we
// resolve the names manually instead of relying on QLocale, which depends
// on whether the user's system has Russian locale data installed.
const QString kWeekdaysShort[7] = {
    QStringLiteral("ПН"), QStringLiteral("ВТ"), QStringLiteral("СР"),
    QStringLiteral("ЧТ"), QStringLiteral("ПТ"), QStringLiteral("СБ"),
    QStringLiteral("ВС")
};
const QString kMonthsGenitive[12] = {
    QStringLiteral("января"),   QStringLiteral("февраля"),
    QStringLiteral("марта"),    QStringLiteral("апреля"),
    QStringLiteral("мая"),      QStringLiteral("июня"),
    QStringLiteral("июля"),     QStringLiteral("августа"),
    QStringLiteral("сентября"), QStringLiteral("октября"),
    QStringLiteral("ноября"),   QStringLiteral("декабря")
};
const QString kMonthsShort[12] = {
    QStringLiteral("ЯНВ"), QStringLiteral("ФЕВ"), QStringLiteral("МАР"),
    QStringLiteral("АПР"), QStringLiteral("МАЙ"), QStringLiteral("ИЮН"),
    QStringLiteral("ИЮЛ"), QStringLiteral("АВГ"), QStringLiteral("СЕН"),
    QStringLiteral("ОКТ"), QStringLiteral("НОЯ"), QStringLiteral("ДЕК")
};
}

GameController::GameController(QObject *parent)
    : QObject(parent)
{
    m_teamModel = new TeamModel(this);
    m_saveSlotModel = new SaveSlotModel(this);
    m_rosterModel = new RosterModel(this);
    m_freeAgentsModel = new FreeAgentsModel(this);

    // Make sure the save directory exists from the start so a Save button
    // never silently fails on a fresh install.
    QDir().mkpath(saveDir());

    loadSettings();
    rescanSlots();
}

GameController::~GameController() = default;

void GameController::setManagerName(const QString &v)
{
    if (m_managerName == v) return;
    m_managerName = v;
    emit managerNameChanged();
}

void GameController::setTeamName(const QString &v)
{
    if (m_teamName == v) return;
    m_teamName = v;
    emit teamNameChanged();
}

void GameController::setTeamLogo(const QString &v)
{
    if (m_teamLogo == v) return;
    m_teamLogo = v;
    emit teamLogoChanged();
}

void GameController::setTeamTag(const QString &v)
{
    if (m_teamTag == v) return;
    m_teamTag = v;
    emit teamTagChanged();
}

void GameController::setIsCustomTeam(bool v)
{
    if (m_isCustomTeam == v) return;
    m_isCustomTeam = v;
    emit isCustomTeamChanged();
}

void GameController::setBudget(int v)
{
    if (m_budget == v) return;
    m_budget = v;
    emit budgetChanged();
}

void GameController::setReputation(int v)
{
    if (m_reputation == v) return;
    m_reputation = v;
    emit reputationChanged();
}

QString GameController::currentWeekdayLabel() const
{
    const QDate d(m_currentYear, m_currentMonth, m_currentDay);
    if (!d.isValid()) return QStringLiteral("—");
    // QDate::dayOfWeek() returns 1=Monday .. 7=Sunday.
    return kWeekdaysShort[(d.dayOfWeek() - 1) % 7];
}

QString GameController::currentMonthLabel() const
{
    const int idx = qBound(1, m_currentMonth, 12) - 1;
    return kMonthsShort[idx];
}

QString GameController::currentDateLabel() const
{
    const QDate d(m_currentYear, m_currentMonth, m_currentDay);
    if (!d.isValid()) {
        return QStringLiteral("—");
    }
    const QString weekday = kWeekdaysShort[(d.dayOfWeek() - 1) % 7];
    const int idx = qBound(1, m_currentMonth, 12) - 1;
    return weekday + QStringLiteral(", ")
           + QString::number(m_currentDay) + QStringLiteral(" ")
           + kMonthsGenitive[idx] + QStringLiteral(" ")
           + QString::number(m_currentYear);
}

QStringList GameController::availableBackgrounds() const
{
    return {
        QStringLiteral("mirage_night"),
        QStringLiteral("neon_tech"),
        QStringLiteral("anarchy_ak"),
        QStringLiteral("golden_operative"),
        QStringLiteral("cs_clash")
    };
}

QStringList GameController::availableLogos() const
{
    // Default logos bundled for custom teams (in addition to letting users
    // pick a file from disk).
    return {
        QStringLiteral("qrc:/cs2/logos/default_wolves.svg"),
        QStringLiteral("qrc:/cs2/logos/default_phoenix.svg"),
        QStringLiteral("qrc:/cs2/logos/default_skull.svg"),
        QStringLiteral("qrc:/cs2/logos/default_dragon.svg"),
        QStringLiteral("qrc:/cs2/logos/default_eagle.svg"),
        QStringLiteral("qrc:/cs2/logos/default_shield.svg")
    };
}

QStringList GameController::availableMusicTracks() const
{
    return {
        QStringLiteral("track_1"),
        QStringLiteral("track_2"),
        QStringLiteral("track_3")
    };
}

QVariantList GameController::managerSkills() const
{
    QVariantList out;
    out.reserve(6);
    for (int v : m_managerSkills) {
        out.append(v);
    }
    return out;
}

QVariantList GameController::managerSkillLabels() const
{
    // Each entry pairs the negative-side label with the positive-side label.
    // The order here drives the slider order in the Select Manager page,
    // the order of `managerSkills`, and the persisted save format.
    static const QList<QPair<QString, QString>> kLabels = {
        { QStringLiteral("Коммуникация"),    QStringLiteral("Фин. грамотность") },
        { QStringLiteral("Продуктивность"),  QStringLiteral("Стрессоустойчивость") },
        { QStringLiteral("Делегирование"),   QStringLiteral("Публичный имидж") },
        { QStringLiteral("Лидерство"),       QStringLiteral("Видение") },
        { QStringLiteral("Мораль"),          QStringLiteral("Лояльность") },
        { QStringLiteral("Конфликтность"),   QStringLiteral("Иммунитет") }
    };
    QVariantList out;
    out.reserve(kLabels.size());
    for (const auto &pair : kLabels) {
        QVariantMap m;
        m[QStringLiteral("left")] = pair.first;
        m[QStringLiteral("right")] = pair.second;
        out.append(m);
    }
    return out;
}

QStringList GameController::availableCountries() const
{
    // Curated list of countries that ship with CS2 in their HLTV roster
    // pages plus a few extras so the Select Manager page is varied.
    return {
        QStringLiteral("Россия"),
        QStringLiteral("Украина"),
        QStringLiteral("Беларусь"),
        QStringLiteral("Казахстан"),
        QStringLiteral("Польша"),
        QStringLiteral("Германия"),
        QStringLiteral("Франция"),
        QStringLiteral("Великобритания"),
        QStringLiteral("Испания"),
        QStringLiteral("Италия"),
        QStringLiteral("Нидерланды"),
        QStringLiteral("Швеция"),
        QStringLiteral("Норвегия"),
        QStringLiteral("Дания"),
        QStringLiteral("Финляндия"),
        QStringLiteral("Чехия"),
        QStringLiteral("Словакия"),
        QStringLiteral("Болгария"),
        QStringLiteral("Турция"),
        QStringLiteral("Греция"),
        QStringLiteral("Португалия"),
        QStringLiteral("Швейцария"),
        QStringLiteral("Австрия"),
        QStringLiteral("Венгрия"),
        QStringLiteral("Румыния"),
        QStringLiteral("Сербия"),
        QStringLiteral("Латвия"),
        QStringLiteral("Литва"),
        QStringLiteral("Эстония"),
        QStringLiteral("США"),
        QStringLiteral("Канада"),
        QStringLiteral("Бразилия"),
        QStringLiteral("Аргентина"),
        QStringLiteral("Мексика"),
        QStringLiteral("Чили"),
        QStringLiteral("Австралия"),
        QStringLiteral("Новая Зеландия"),
        QStringLiteral("Япония"),
        QStringLiteral("Южная Корея"),
        QStringLiteral("Китай"),
        QStringLiteral("Монголия"),
        QStringLiteral("Индия"),
        QStringLiteral("Индонезия"),
        QStringLiteral("Сингапур"),
        QStringLiteral("Таиланд"),
        QStringLiteral("Вьетнам"),
        QStringLiteral("ОАЭ"),
        QStringLiteral("Израиль"),
        QStringLiteral("ЮАР"),
        QStringLiteral("Гренада")
    };
}

QStringList GameController::availableManagerAvatars() const
{
    // Bundled placeholder portraits — picked from a small set of stylised
    // silhouettes so the Select Manager page has something to show before
    // the user uploads a custom photo.
    return {
        QStringLiteral("qrc:/cs2/avatars/avatar_neon.svg"),
        QStringLiteral("qrc:/cs2/avatars/avatar_strategist.svg"),
        QStringLiteral("qrc:/cs2/avatars/avatar_field.svg"),
        QStringLiteral("qrc:/cs2/avatars/avatar_analyst.svg")
    };
}

QString GameController::musicSource() const
{
    // Audio files live next to the executable, in an `audio/` directory.
    // We intentionally do NOT bake them into the Qt resource system because
    // multi-MB WAV files cause the MSVC C++ compiler to run out of heap
    // when generating qrc_cs2.cpp (fatal error C1060). Loading from disk also
    // shrinks the .exe dramatically and lets users swap their own tracks.
    const QString fileName = m_musicTrack + QStringLiteral(".wav");
    const QString appDirPath = QCoreApplication::applicationDirPath()
                               + QStringLiteral("/audio/") + fileName;
    if (QFileInfo::exists(appDirPath)) {
        return QUrl::fromLocalFile(appDirPath).toString();
    }
    // Dev/IDE fallback: look in the source tree's resources/audio so the
    // game still plays music when run from the build directory before
    // windeployqt copies the audio folder next to the .exe.
    const QStringList devCandidates = {
        QCoreApplication::applicationDirPath() + QStringLiteral("/../resources/audio/") + fileName,
        QCoreApplication::applicationDirPath() + QStringLiteral("/../../resources/audio/") + fileName,
        QCoreApplication::applicationDirPath() + QStringLiteral("/../../../resources/audio/") + fileName,
    };
    for (const QString &p : devCandidates) {
        if (QFileInfo::exists(p)) {
            return QUrl::fromLocalFile(QFileInfo(p).absoluteFilePath()).toString();
        }
    }
    return QUrl::fromLocalFile(appDirPath).toString();
}

void GameController::setMusicTrack(const QString &v)
{
    if (m_musicTrack == v) return;
    m_musicTrack = v;
    persistSettings();
    emit musicTrackChanged();
    emit musicSourceChanged();
}

void GameController::setBackground(const QString &v)
{
    if (m_background == v) return;
    m_background = v;
    persistSettings();
    emit backgroundChanged();
}

void GameController::setMusicVolume(double v)
{
    v = qBound(0.0, v, 1.0);
    if (qFuzzyCompare(m_musicVolume, v)) return;
    m_musicVolume = v;
    persistSettings();
    emit musicVolumeChanged();
}

void GameController::setMusicEnabled(bool v)
{
    if (m_musicEnabled == v) return;
    m_musicEnabled = v;
    persistSettings();
    emit musicEnabledChanged();
}

void GameController::loadSettings()
{
    QSettings s;
    m_background = s.value(QStringLiteral("background"), m_background).toString();
    // Migrate legacy CS2-map background keys (v0.1.0 -> v0.2.x). Old saves and
    // QSettings may still reference these by string; remap to the new scenes.
    static const QHash<QString, QString> kLegacyBackgrounds {
        { QStringLiteral("inferno"), QStringLiteral("mirage_night") },
        { QStringLiteral("mirage"),  QStringLiteral("neon_tech") },
        { QStringLiteral("dust2"),   QStringLiteral("anarchy_ak") },
        { QStringLiteral("nuke"),    QStringLiteral("golden_operative") },
        { QStringLiteral("anubis"),  QStringLiteral("cs_clash") },
        // Also migrate the intermediate v0.2.1-dev keys if any were saved
        { QStringLiteral("burning_city"),    QStringLiteral("mirage_night") },
        { QStringLiteral("thunder_peaks"),   QStringLiteral("golden_operative") },
        { QStringLiteral("cosmic_dawn"),     QStringLiteral("neon_tech") },
        { QStringLiteral("frozen_wastes"),   QStringLiteral("cs_clash") },
        { QStringLiteral("volcanic_sky"),    QStringLiteral("anarchy_ak") },
    };
    if (kLegacyBackgrounds.contains(m_background)) {
        m_background = kLegacyBackgrounds.value(m_background);
    }
    m_musicVolume = s.value(QStringLiteral("musicVolume"), m_musicVolume).toDouble();
    m_musicEnabled = s.value(QStringLiteral("musicEnabled"), m_musicEnabled).toBool();
    m_musicTrack = s.value(QStringLiteral("musicTrack"), m_musicTrack).toString();
    // Old installs may have persisted the now-removed default track. Migrate
    // them to track_1 so the player isn't left pointing at a missing file.
    if (!availableMusicTracks().contains(m_musicTrack)) {
        m_musicTrack = QStringLiteral("track_1");
    }
    emit backgroundChanged();
    emit musicVolumeChanged();
    emit musicEnabledChanged();
    emit musicTrackChanged();
    emit musicSourceChanged();
}

void GameController::persistSettings()
{
    QSettings s;
    s.setValue(QStringLiteral("background"), m_background);
    s.setValue(QStringLiteral("musicVolume"), m_musicVolume);
    s.setValue(QStringLiteral("musicEnabled"), m_musicEnabled);
    s.setValue(QStringLiteral("musicTrack"), m_musicTrack);
}

QString GameController::saveDir() const
{
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
           + QStringLiteral("/saves");
}

QString GameController::slotFilePath(int slotIndex) const
{
    return saveDir() + QStringLiteral("/slot_%1.json").arg(slotIndex);
}

QVariantMap GameController::snapshotCareer() const
{
    QVariantMap m;
    // Bumped from 1 -> 2 when the manager-profile block was added. Older
    // version-1 slots still load (the profile block is just absent).
    m[QStringLiteral("version")] = 2;
    m[QStringLiteral("manager")] = m_managerName;
    m[QStringLiteral("team")] = m_teamName;
    m[QStringLiteral("tag")] = m_teamTag;
    m[QStringLiteral("logo")] = m_teamLogo;
    m[QStringLiteral("isCustom")] = m_isCustomTeam;
    m[QStringLiteral("budget")] = m_budget;
    m[QStringLiteral("reputation")] = m_reputation;
    m[QStringLiteral("matchesPlayed")] = m_matchesPlayed;
    m[QStringLiteral("wins")] = m_wins;
    m[QStringLiteral("losses")] = m_losses;
    m[QStringLiteral("trophies")] = m_trophies;
    m[QStringLiteral("week")] = m_currentWeek;
    m[QStringLiteral("calendarDay")] = m_currentDay;
    m[QStringLiteral("calendarMonth")] = m_currentMonth;
    m[QStringLiteral("calendarYear")] = m_currentYear;
    m[QStringLiteral("roster")] = m_rosterModel->toVariantList();
    m[QStringLiteral("savedAt")] = QDateTime::currentDateTimeUtc().toString(Qt::ISODate);

    QVariantMap profile;
    profile[QStringLiteral("nick")] = m_managerNick;
    profile[QStringLiteral("firstName")] = m_managerFirstName;
    profile[QStringLiteral("lastName")] = m_managerLastName;
    profile[QStringLiteral("gender")] = m_managerGender;
    profile[QStringLiteral("country")] = m_managerCountry;
    profile[QStringLiteral("birthDay")] = m_managerBirthDay;
    profile[QStringLiteral("birthMonth")] = m_managerBirthMonth;
    profile[QStringLiteral("birthYear")] = m_managerBirthYear;
    profile[QStringLiteral("avatar")] = m_managerAvatar;
    QVariantList skills;
    for (int v : m_managerSkills) skills.append(v);
    profile[QStringLiteral("skills")] = skills;
    m[QStringLiteral("managerProfile")] = profile;
    return m;
}

void GameController::restoreCareer(const QVariantMap &m)
{
    setManagerName(m.value(QStringLiteral("manager")).toString());
    setTeamName(m.value(QStringLiteral("team")).toString());
    setTeamTag(m.value(QStringLiteral("tag")).toString());
    setTeamLogo(m.value(QStringLiteral("logo")).toString());
    setIsCustomTeam(m.value(QStringLiteral("isCustom")).toBool());
    setBudget(m.value(QStringLiteral("budget")).toInt());
    setReputation(m.value(QStringLiteral("reputation")).toInt());
    m_matchesPlayed = m.value(QStringLiteral("matchesPlayed")).toInt();
    m_wins = m.value(QStringLiteral("wins")).toInt();
    m_losses = m.value(QStringLiteral("losses")).toInt();
    m_trophies = m.value(QStringLiteral("trophies")).toInt();
    m_currentWeek = m.value(QStringLiteral("week")).toInt();
    // Restore the calendar. Older slots (saved before the calendar feature)
    // simply lack these keys — default back to Jan 1, 2026 so the HUD has
    // something sensible to render.
    {
        const int day   = m.value(QStringLiteral("calendarDay"), 1).toInt();
        const int month = m.value(QStringLiteral("calendarMonth"), 1).toInt();
        const int year  = m.value(QStringLiteral("calendarYear"), 2026).toInt();
        if (QDate(year, month, day).isValid()) {
            m_currentDay = day;
            m_currentMonth = month;
            m_currentYear = year;
        } else {
            m_currentDay = 1;
            m_currentMonth = 1;
            m_currentYear = 2026;
        }
    }
    emit matchesPlayedChanged();
    emit winsChanged();
    emit lossesChanged();
    emit trophiesChanged();
    emit currentWeekChanged();
    emit currentDateChanged();
    m_rosterModel->setFromVariantList(m.value(QStringLiteral("roster")).toList());

    // Restore the extended manager profile from version-2 saves. Version-1
    // slots simply don't have the block and we leave the in-memory profile
    // as whatever the user configured before loading.
    const auto profile = m.value(QStringLiteral("managerProfile")).toMap();
    if (!profile.isEmpty()) {
        m_managerNick = profile.value(QStringLiteral("nick")).toString();
        m_managerFirstName = profile.value(QStringLiteral("firstName")).toString();
        m_managerLastName = profile.value(QStringLiteral("lastName")).toString();
        const QString g = profile.value(QStringLiteral("gender")).toString();
        m_managerGender = (g == QStringLiteral("F")) ? QStringLiteral("F")
                                                    : QStringLiteral("M");
        m_managerCountry = profile.value(QStringLiteral("country")).toString();
        const int bd = profile.value(QStringLiteral("birthDay"), 1).toInt();
        const int bm = profile.value(QStringLiteral("birthMonth"), 1).toInt();
        const int by = profile.value(QStringLiteral("birthYear"), 1995).toInt();
        if (QDate(by, bm, bd).isValid()) {
            m_managerBirthDay = bd;
            m_managerBirthMonth = bm;
            m_managerBirthYear = by;
        }
        m_managerAvatar = profile.value(QStringLiteral("avatar")).toString();
        const auto skills = profile.value(QStringLiteral("skills")).toList();
        for (int i = 0; i < 6; ++i) {
            int v = (i < skills.size()) ? skills.at(i).toInt() : 0;
            m_managerSkills[i] = qBound(-kSkillMax, v, kSkillMax);
        }
        emit managerProfileChanged();
    }
}

void GameController::rescanSlots()
{
    QVariantList list;
    for (int i = 0; i < kMaxSlots; ++i) {
        QVariantMap entry;
        entry[QStringLiteral("index")] = i;
        QFile f(slotFilePath(i));
        if (f.open(QIODevice::ReadOnly)) {
            const auto doc = QJsonDocument::fromJson(f.readAll());
            if (doc.isObject()) {
                const auto obj = doc.object();
                entry[QStringLiteral("empty")] = false;
                entry[QStringLiteral("manager")] = obj.value(QStringLiteral("manager")).toString();
                entry[QStringLiteral("team")] = obj.value(QStringLiteral("team")).toString();
                entry[QStringLiteral("tag")] = obj.value(QStringLiteral("tag")).toString();
                entry[QStringLiteral("logo")] = obj.value(QStringLiteral("logo")).toString();
                entry[QStringLiteral("budget")] = obj.value(QStringLiteral("budget")).toInt();
                entry[QStringLiteral("reputation")] = obj.value(QStringLiteral("reputation")).toInt();
                entry[QStringLiteral("matchesPlayed")] = obj.value(QStringLiteral("matchesPlayed")).toInt();
                entry[QStringLiteral("wins")] = obj.value(QStringLiteral("wins")).toInt();
                entry[QStringLiteral("losses")] = obj.value(QStringLiteral("losses")).toInt();
                entry[QStringLiteral("trophies")] = obj.value(QStringLiteral("trophies")).toInt();
                entry[QStringLiteral("week")] = obj.value(QStringLiteral("week")).toInt();
                entry[QStringLiteral("savedAt")] = obj.value(QStringLiteral("savedAt")).toString();
                entry[QStringLiteral("rosterSize")] = obj.value(QStringLiteral("roster")).toArray().size();

                // Compute win rate for the slot card so QML doesn't have to.
                const int mp = entry[QStringLiteral("matchesPlayed")].toInt();
                const int w = entry[QStringLiteral("wins")].toInt();
                entry[QStringLiteral("winRate")] = mp > 0
                    ? int(qRound(100.0 * w / mp)) : 0;
            }
        }
        if (!entry.contains(QStringLiteral("empty"))) {
            entry[QStringLiteral("empty")] = true;
        }
        list.append(entry);
    }
    m_saveSlotModel->setSlots(list);
    emit slotsChanged();
}

void GameController::startCustomCareer(const QString &teamName, const QString &teamTag,
                                       const QString &logo, const QString &managerName)
{
    setIsCustomTeam(true);
    setTeamName(teamName);
    setTeamTag(teamTag);
    setTeamLogo(logo);
    // If the dedicated Select Manager page has already populated the full
    // profile, prefer the formatted "FirstName LastName" — otherwise fall
    // back to whatever the caller supplied so the legacy text input still
    // works.
    const QString fullName = (m_managerFirstName + QStringLiteral(" ") + m_managerLastName).trimmed();
    setManagerName(fullName.isEmpty() ? managerName : fullName);
    setBudget(1000000);
    setReputation(35);   // custom teams start with low reputation
    m_matchesPlayed = m_wins = m_losses = m_trophies = 0;
    m_currentWeek = 1;
    m_currentDay = 1;
    m_currentMonth = 1;
    m_currentYear = 2026;
    emit matchesPlayedChanged();
    emit winsChanged();
    emit lossesChanged();
    emit trophiesChanged();
    emit currentWeekChanged();
    emit currentDateChanged();
    m_rosterModel->clear();
}

void GameController::startExistingCareer(int teamIndex, const QString &managerName)
{
    const auto data = m_teamModel->teamAt(teamIndex);
    if (data.isEmpty()) {
        emit toast(QStringLiteral("Не удалось найти команду"));
        return;
    }
    setIsCustomTeam(false);
    setTeamName(data.value(QStringLiteral("name")).toString());
    setTeamTag(data.value(QStringLiteral("tag")).toString());
    setTeamLogo(data.value(QStringLiteral("logo")).toString());
    setManagerName(managerName);
    setBudget(data.value(QStringLiteral("budget")).toInt());
    setReputation(data.value(QStringLiteral("reputation")).toInt());
    m_matchesPlayed = m_wins = m_losses = m_trophies = 0;
    m_currentWeek = 1;
    m_currentDay = 1;
    m_currentMonth = 1;
    m_currentYear = 2026;
    emit matchesPlayedChanged();
    emit winsChanged();
    emit lossesChanged();
    emit trophiesChanged();
    emit currentWeekChanged();
    emit currentDateChanged();
    m_rosterModel->setFromVariantList(data.value(QStringLiteral("roster")).toList());
}

bool GameController::loadSlot(int slotIndex)
{
    QFile f(slotFilePath(slotIndex));
    if (!f.open(QIODevice::ReadOnly)) {
        emit toast(QStringLiteral("Слот пуст"));
        return false;
    }
    const auto doc = QJsonDocument::fromJson(f.readAll());
    if (!doc.isObject()) {
        emit toast(QStringLiteral("Файл сохранения повреждён"));
        return false;
    }
    restoreCareer(doc.object().toVariantMap());
    emit toast(QStringLiteral("Загружено: ") + m_teamName);
    return true;
}

bool GameController::saveToSlot(int slotIndex)
{
    QDir().mkpath(saveDir());
    QFile f(slotFilePath(slotIndex));
    if (!f.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        emit toast(QStringLiteral("Не удалось записать слот"));
        return false;
    }
    const auto snapshot = snapshotCareer();
    f.write(QJsonDocument(QJsonObject::fromVariantMap(snapshot)).toJson(QJsonDocument::Indented));
    // Must flush + close the file BEFORE rescanSlots() re-reads it, otherwise
    // the QFile destructor is what flushes, and rescan races with the write —
    // causing the slot to be reported empty until the next rescan.
    f.flush();
    f.close();
    rescanSlots();
    emit toast(QStringLiteral("Сохранено в слот ") + QString::number(slotIndex + 1));
    return true;
}

bool GameController::deleteSlot(int slotIndex)
{
    QFile f(slotFilePath(slotIndex));
    if (!f.exists()) return false;
    if (!f.remove()) {
        emit toast(QStringLiteral("Не удалось удалить слот"));
        return false;
    }
    rescanSlots();
    emit toast(QStringLiteral("Слот ") + QString::number(slotIndex + 1) + QStringLiteral(" очищен"));
    return true;
}

void GameController::resetToMainMenu()
{
    // Clear in-memory career state but keep settings and slot files intact.
    setManagerName(QString());
    setTeamName(QString());
    setTeamTag(QString());
    setTeamLogo(QStringLiteral("qrc:/cs2/logos/default_wolves.svg"));
    setIsCustomTeam(false);
    setBudget(1000000);
    setReputation(50);
    m_matchesPlayed = m_wins = m_losses = m_trophies = 0;
    m_currentWeek = 1;
    m_currentDay = 1;
    m_currentMonth = 1;
    m_currentYear = 2026;
    emit matchesPlayedChanged();
    emit winsChanged();
    emit lossesChanged();
    emit trophiesChanged();
    emit currentWeekChanged();
    emit currentDateChanged();
    m_rosterModel->clear();
    // Clear the manager profile so the Select Manager page presents a fresh
    // canvas when the user starts another new game.
    m_managerNick.clear();
    m_managerFirstName.clear();
    m_managerLastName.clear();
    m_managerGender = QStringLiteral("M");
    m_managerCountry.clear();
    m_managerBirthDay = 1;
    m_managerBirthMonth = 1;
    m_managerBirthYear = 1995;
    m_managerAvatar.clear();
    for (int &v : m_managerSkills) v = 0;
    emit managerProfileChanged();
}

void GameController::applyManagerProfile(const QString &nick,
                                         const QString &firstName,
                                         const QString &lastName,
                                         const QString &gender,
                                         const QString &country,
                                         int birthDay,
                                         int birthMonth,
                                         int birthYear,
                                         const QString &avatar,
                                         const QVariantList &skills)
{
    m_managerNick = nick.trimmed();
    m_managerFirstName = firstName.trimmed();
    m_managerLastName = lastName.trimmed();
    m_managerGender = (gender == QStringLiteral("F")) ? QStringLiteral("F")
                                                      : QStringLiteral("M");
    m_managerCountry = country;
    // QDate validates day/month/year together — fall back to the existing
    // value if the caller hands us something nonsensical.
    if (QDate(birthYear, birthMonth, birthDay).isValid()) {
        m_managerBirthDay = birthDay;
        m_managerBirthMonth = birthMonth;
        m_managerBirthYear = birthYear;
    }
    m_managerAvatar = avatar;
    for (int i = 0; i < 6; ++i) {
        int v = (i < skills.size()) ? skills.at(i).toInt() : 0;
        m_managerSkills[i] = qBound(-kSkillMax, v, kSkillMax);
    }
    // Keep the legacy `managerName` in sync so existing HUDs (top bar of
    // the in-game hub, save slot cards) continue to show a sensible value.
    const QString fullName = (m_managerFirstName + QStringLiteral(" ") + m_managerLastName).trimmed();
    if (!fullName.isEmpty()) {
        setManagerName(fullName);
    } else if (!m_managerNick.isEmpty()) {
        setManagerName(m_managerNick);
    }
    emit managerProfileChanged();
}

bool GameController::signPlayer(int freeAgentIndex)
{
    QVariantMap player = m_freeAgentsModel->playerAt(freeAgentIndex);
    if (player.isEmpty()) {
        emit toast(QStringLiteral("Игрок не найден"));
        return false;
    }
    const int cost = player.value(QStringLiteral("price")).toInt();
    if (cost > m_budget) {
        emit toast(QStringLiteral("Не хватает бюджета: нужно $") + QString::number(cost));
        return false;
    }
    if (m_rosterModel->rowCount() >= 7) {
        emit toast(QStringLiteral("Ростер заполнен (макс. 7 игроков)"));
        return false;
    }
    setBudget(m_budget - cost);
    m_freeAgentsModel->removePlayerAt(freeAgentIndex);
    m_rosterModel->addPlayer(player);
    emit toast(QStringLiteral("Подписан: ") + player.value(QStringLiteral("nickname")).toString());
    return true;
}

bool GameController::releasePlayer(int rosterIndex)
{
    QVariantMap player = m_rosterModel->playerAt(rosterIndex);
    if (player.isEmpty()) return false;
    // Selling refunds half of the original buyout — keeps the economy honest.
    const int refund = player.value(QStringLiteral("price")).toInt() / 2;
    setBudget(m_budget + refund);
    m_rosterModel->removePlayerAt(rosterIndex);
    m_freeAgentsModel->addPlayer(player);
    emit toast(QStringLiteral("Освобождён: ") + player.value(QStringLiteral("nickname")).toString()
               + QStringLiteral(" (+$") + QString::number(refund) + QStringLiteral(")"));
    return true;
}

void GameController::advanceDay()
{
    // Roll the calendar forward by exactly one day. Use QDate::addDays so
    // month- and year-end rollover (including leap years) is handled by Qt.
    QDate d(m_currentYear, m_currentMonth, m_currentDay);
    if (!d.isValid()) {
        // Defensive: if persistence ever lands us on an invalid date, snap
        // back to the season epoch so the UI keeps moving.
        d = QDate(2026, 1, 1);
    }
    d = d.addDays(1);
    m_currentDay   = d.day();
    m_currentMonth = d.month();
    m_currentYear  = d.year();
    emit currentDateChanged();

    // Bump m_currentWeek when we land on Monday so the existing НЕДЕЛЯ HUD
    // stat keeps pace with the calendar. We deliberately do NOT touch
    // matchesPlayed/wins/losses here — advanceDay is just a fast-forward.
    if (d.dayOfWeek() == 1) {
        m_currentWeek++;
        emit currentWeekChanged();
    }
}

void GameController::simulateMatch()
{
    if (m_rosterModel->rowCount() < 5) {
        emit toast(QStringLiteral("Нужно минимум 5 игроков, чтобы выйти на матч"));
        return;
    }
    // Win probability scales with average roster rating and reputation.
    const double avg = m_rosterModel->averageRating();
    const double prob = qBound(0.15, (avg - 65) / 30.0 + (m_reputation - 50) / 100.0 + 0.5, 0.9);
    const bool win = QRandomGenerator::global()->generateDouble() < prob;
    m_matchesPlayed++;
    if (win) {
        m_wins++;
        setReputation(qMin(100, m_reputation + 2));
        setBudget(m_budget + 50000);
        emit toast(QStringLiteral("Победа! +$50000, +2 репутация"));
    } else {
        m_losses++;
        setReputation(qMax(0, m_reputation - 1));
        setBudget(m_budget + 15000);
        emit toast(QStringLiteral("Поражение. +$15000"));
    }
    m_currentWeek++;
    // Every 8 weeks award a trophy if win rate > 60%.
    if (m_currentWeek % 8 == 0 && m_matchesPlayed > 0 && 100 * m_wins / m_matchesPlayed > 60) {
        m_trophies++;
        emit trophiesChanged();
        emit toast(QStringLiteral("Турнир выигран! Трофеев: ") + QString::number(m_trophies));
    }
    emit matchesPlayedChanged();
    emit winsChanged();
    emit lossesChanged();
    emit currentWeekChanged();
}
