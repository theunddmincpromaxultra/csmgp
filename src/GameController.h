// GameController — the single source of truth for the CS2 Manager runtime.
//
// Responsibilities:
//   * Hold the player's identity (manager name, team name, team logo)
//   * Own the four list models (teams, save slots, roster, free agents)
//   * Expose user settings (background pick, music volume, music on/off)
//   * Provide save / load / delete-slot operations
//
// All long-lived state is persisted via QSettings + JSON files in
// QStandardPaths::AppDataLocation. The class is intentionally a single
// QObject so QML can bind to it directly as the `game` context property.

#pragma once

#include <QObject>
#include <QString>
#include <QStringList>
#include <QDateTime>
#include <QVariantMap>
#include <QVariantList>

class TeamModel;
class SaveSlotModel;
class RosterModel;
class FreeAgentsModel;

class GameController : public QObject
{
    Q_OBJECT

    // Identity of the current career.
    Q_PROPERTY(QString managerName READ managerName WRITE setManagerName NOTIFY managerNameChanged)
    Q_PROPERTY(QString teamName READ teamName WRITE setTeamName NOTIFY teamNameChanged)
    Q_PROPERTY(QString teamLogo READ teamLogo WRITE setTeamLogo NOTIFY teamLogoChanged)
    Q_PROPERTY(QString teamTag READ teamTag WRITE setTeamTag NOTIFY teamTagChanged)
    Q_PROPERTY(bool isCustomTeam READ isCustomTeam WRITE setIsCustomTeam NOTIFY isCustomTeamChanged)

    // Detailed manager profile — set by the dedicated "Select Manager" page.
    // managerName above is kept for backwards compat with old save slots /
    // existing HUDs; it's automatically derived from first + last name.
    Q_PROPERTY(QString managerNick READ managerNick NOTIFY managerProfileChanged)
    Q_PROPERTY(QString managerFirstName READ managerFirstName NOTIFY managerProfileChanged)
    Q_PROPERTY(QString managerLastName READ managerLastName NOTIFY managerProfileChanged)
    Q_PROPERTY(QString managerGender READ managerGender NOTIFY managerProfileChanged)
    Q_PROPERTY(QString managerCountry READ managerCountry NOTIFY managerProfileChanged)
    Q_PROPERTY(int managerBirthDay READ managerBirthDay NOTIFY managerProfileChanged)
    Q_PROPERTY(int managerBirthMonth READ managerBirthMonth NOTIFY managerProfileChanged)
    Q_PROPERTY(int managerBirthYear READ managerBirthYear NOTIFY managerProfileChanged)
    Q_PROPERTY(QString managerAvatar READ managerAvatar NOTIFY managerProfileChanged)
    // 6 signed slider values in the order defined by managerSkillLabels.
    // Each value is in [-skillMax, +skillMax]; negative biases the left
    // trait, positive biases the right trait.
    Q_PROPERTY(QVariantList managerSkills READ managerSkills NOTIFY managerProfileChanged)
    Q_PROPERTY(QVariantList managerSkillLabels READ managerSkillLabels CONSTANT)
    Q_PROPERTY(int skillBudget READ skillBudget CONSTANT)
    Q_PROPERTY(int skillMax READ skillMax CONSTANT)
    Q_PROPERTY(QStringList availableCountries READ availableCountries CONSTANT)
    Q_PROPERTY(QStringList availableManagerAvatars READ availableManagerAvatars CONSTANT)

    // Career stats accumulated as the user plays. Even at 0 these are shown
    // on the in-game HUD so the user can see what's tracked.
    Q_PROPERTY(int budget READ budget WRITE setBudget NOTIFY budgetChanged)
    Q_PROPERTY(int reputation READ reputation WRITE setReputation NOTIFY reputationChanged)
    Q_PROPERTY(int matchesPlayed READ matchesPlayed NOTIFY matchesPlayedChanged)
    Q_PROPERTY(int wins READ wins NOTIFY winsChanged)
    Q_PROPERTY(int losses READ losses NOTIFY lossesChanged)
    Q_PROPERTY(int trophies READ trophies NOTIFY trophiesChanged)
    Q_PROPERTY(int currentWeek READ currentWeek NOTIFY currentWeekChanged)

    // In-game calendar — separate from currentWeek so the player can advance
    // single days without playing a match. m_current{Day,Month,Year} hold the
    // absolute date; helper string properties give QML pre-formatted Russian
    // labels for the HUD.
    Q_PROPERTY(int currentDay READ currentDay NOTIFY currentDateChanged)
    Q_PROPERTY(int currentMonth READ currentMonth NOTIFY currentDateChanged)
    Q_PROPERTY(int currentYear READ currentYear NOTIFY currentDateChanged)
    Q_PROPERTY(QString currentDateLabel READ currentDateLabel NOTIFY currentDateChanged)
    Q_PROPERTY(QString currentWeekdayLabel READ currentWeekdayLabel NOTIFY currentDateChanged)
    Q_PROPERTY(QString currentMonthLabel READ currentMonthLabel NOTIFY currentDateChanged)

    // Settings — persisted globally (not per slot).
    Q_PROPERTY(QString background READ background WRITE setBackground NOTIFY backgroundChanged)
    Q_PROPERTY(QString musicTrack READ musicTrack WRITE setMusicTrack NOTIFY musicTrackChanged)
    Q_PROPERTY(QStringList availableMusicTracks READ availableMusicTracks CONSTANT)
    Q_PROPERTY(QStringList availableBackgrounds READ availableBackgrounds CONSTANT)
    Q_PROPERTY(QStringList availableLogos READ availableLogos CONSTANT)
    Q_PROPERTY(double musicVolume READ musicVolume WRITE setMusicVolume NOTIFY musicVolumeChanged)
    Q_PROPERTY(bool musicEnabled READ musicEnabled WRITE setMusicEnabled NOTIFY musicEnabledChanged)
    Q_PROPERTY(QString musicSource READ musicSource NOTIFY musicSourceChanged)

public:
    explicit GameController(QObject *parent = nullptr);
    ~GameController() override;

    // Accessors used by main.cpp to register the models as context properties.
    TeamModel *teamModel() const { return m_teamModel; }
    SaveSlotModel *saveSlotModel() const { return m_saveSlotModel; }
    RosterModel *rosterModel() const { return m_rosterModel; }
    FreeAgentsModel *freeAgentsModel() const { return m_freeAgentsModel; }

    QString managerName() const { return m_managerName; }
    void setManagerName(const QString &v);
    QString teamName() const { return m_teamName; }
    void setTeamName(const QString &v);
    QString teamLogo() const { return m_teamLogo; }
    void setTeamLogo(const QString &v);
    QString teamTag() const { return m_teamTag; }
    void setTeamTag(const QString &v);
    bool isCustomTeam() const { return m_isCustomTeam; }
    void setIsCustomTeam(bool v);

    int budget() const { return m_budget; }
    void setBudget(int v);
    int reputation() const { return m_reputation; }
    void setReputation(int v);
    int matchesPlayed() const { return m_matchesPlayed; }
    int wins() const { return m_wins; }
    int losses() const { return m_losses; }
    int trophies() const { return m_trophies; }
    int currentWeek() const { return m_currentWeek; }
    int currentDay() const { return m_currentDay; }
    int currentMonth() const { return m_currentMonth; }
    int currentYear() const { return m_currentYear; }
    QString currentDateLabel() const;
    QString currentWeekdayLabel() const;
    QString currentMonthLabel() const;

    QString background() const { return m_background; }
    void setBackground(const QString &v);
    QString musicTrack() const { return m_musicTrack; }
    void setMusicTrack(const QString &v);
    QStringList availableBackgrounds() const;
    QStringList availableMusicTracks() const;
    QStringList availableLogos() const;
    double musicVolume() const { return m_musicVolume; }
    void setMusicVolume(double v);
    bool musicEnabled() const { return m_musicEnabled; }
    void setMusicEnabled(bool v);
    QString musicSource() const;

    // -- Manager profile (configured on the Select Manager page) ------------
    QString managerNick() const { return m_managerNick; }
    QString managerFirstName() const { return m_managerFirstName; }
    QString managerLastName() const { return m_managerLastName; }
    QString managerGender() const { return m_managerGender; }
    QString managerCountry() const { return m_managerCountry; }
    int managerBirthDay() const { return m_managerBirthDay; }
    int managerBirthMonth() const { return m_managerBirthMonth; }
    int managerBirthYear() const { return m_managerBirthYear; }
    QString managerAvatar() const { return m_managerAvatar; }
    QVariantList managerSkills() const;
    QVariantList managerSkillLabels() const;
    int skillBudget() const { return kSkillBudget; }
    int skillMax() const { return kSkillMax; }
    QStringList availableCountries() const;
    QStringList availableManagerAvatars() const;

public slots:
    // Career lifecycle — called from QML.
    void startCustomCareer(const QString &teamName, const QString &teamTag,
                           const QString &logo, const QString &managerName);
    void startExistingCareer(int teamIndex, const QString &managerName);
    bool loadSlot(int slotIndex);
    bool saveToSlot(int slotIndex);
    bool deleteSlot(int slotIndex);
    void resetToMainMenu();

    // Store the full manager profile selected on the Select Manager page.
    // `skills` must be a list of 6 ints (clamped to [-skillMax, +skillMax]).
    void applyManagerProfile(const QString &nick,
                             const QString &firstName,
                             const QString &lastName,
                             const QString &gender,
                             const QString &country,
                             int birthDay,
                             int birthMonth,
                             int birthYear,
                             const QString &avatar,
                             const QVariantList &skills);

    // Roster operations called from the Transfers page.
    bool signPlayer(int freeAgentIndex);
    bool releasePlayer(int rosterIndex);

    // Trigger a "play next match" simulation — updates stats.
    void simulateMatch();

    // Advance the in-game calendar by one day (rolls month/year over, bumps
    // currentWeek every Monday). Wired to the "Следующий день" button in the
    // GameMainPage top bar.
    void advanceDay();

signals:
    void managerNameChanged();
    void managerProfileChanged();
    void teamNameChanged();
    void teamLogoChanged();
    void teamTagChanged();
    void isCustomTeamChanged();
    void budgetChanged();
    void reputationChanged();
    void matchesPlayedChanged();
    void winsChanged();
    void lossesChanged();
    void trophiesChanged();
    void currentWeekChanged();
    void currentDateChanged();
    void backgroundChanged();
    void musicTrackChanged();
    void musicSourceChanged();
    void musicVolumeChanged();
    void musicEnabledChanged();
    void slotsChanged();
    void toast(const QString &message);

private:
    // Persistence helpers.
    QString saveDir() const;
    QString slotFilePath(int slotIndex) const;
    void loadSettings();
    void persistSettings();
    QVariantMap snapshotCareer() const;
    void restoreCareer(const QVariantMap &snapshot);
    void rescanSlots();

    // Owned child objects (parented to `this`, so destruction is automatic).
    TeamModel *m_teamModel = nullptr;
    SaveSlotModel *m_saveSlotModel = nullptr;
    RosterModel *m_rosterModel = nullptr;
    FreeAgentsModel *m_freeAgentsModel = nullptr;

    QString m_managerName;
    QString m_teamName;
    QString m_teamLogo = QStringLiteral("qrc:/cs2/logos/default_wolves.svg");
    QString m_teamTag;
    bool m_isCustomTeam = false;

    int m_budget = 1000000;     // starting budget ($1M)
    int m_reputation = 50;      // 0..100
    int m_matchesPlayed = 0;
    int m_wins = 0;
    int m_losses = 0;
    int m_trophies = 0;
    int m_currentWeek = 1;

    // In-game calendar — default is January 1, 2026 to align with the
    // "Сезон 2026" lore baked into the existing overview tab.
    int m_currentDay = 1;
    int m_currentMonth = 1;
    int m_currentYear = 2026;

    QString m_background = QStringLiteral("mirage_night");
    QString m_musicTrack = QStringLiteral("track_1");
    double m_musicVolume = 0.4;
    bool m_musicEnabled = true;

    // Manager profile defaults are deliberately "blank" so the Select
    // Manager page presents an empty canvas. Birth date defaults to a
    // sensible adult DOB so the spinner cells aren't blank either.
    QString m_managerNick;
    QString m_managerFirstName;
    QString m_managerLastName;
    QString m_managerGender = QStringLiteral("M");
    QString m_managerCountry;
    int m_managerBirthDay = 1;
    int m_managerBirthMonth = 1;
    int m_managerBirthYear = 1995;
    QString m_managerAvatar;
    // Six signed slider values. Order matches managerSkillLabels().
    int m_managerSkills[6] = {0, 0, 0, 0, 0, 0};

    static constexpr int kSkillBudget = 60;  // total absolute points across 6 sliders
    static constexpr int kSkillMax = 20;     // per-slider hard cap
};
