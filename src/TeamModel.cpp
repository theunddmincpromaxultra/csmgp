// Implementation of TeamModel. Reads the bundled JSON once at startup.
#include "TeamModel.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>

TeamModel::TeamModel(QObject *parent)
    : QAbstractListModel(parent)
{
    load();
}

void TeamModel::load()
{
    QFile f(QStringLiteral(":/cs2/data/cs2_teams.json"));
    if (!f.open(QIODevice::ReadOnly)) {
        qWarning("TeamModel: bundled cs2_teams.json missing — UI will be empty");
        return;
    }
    const auto doc = QJsonDocument::fromJson(f.readAll());
    if (!doc.isArray()) {
        qWarning("TeamModel: cs2_teams.json is not a JSON array");
        return;
    }
    beginResetModel();
    m_teams = doc.array().toVariantList();
    endResetModel();
}

int TeamModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_teams.size();
}

QHash<int, QByteArray> TeamModel::roleNames() const
{
    return {
        { NameRole, "name" },
        { TagRole, "tag" },
        { CountryRole, "country" },
        { LogoRole, "logo" },
        { ReputationRole, "reputation" },
        { BudgetRole, "budget" },
        { RosterRole, "roster" },
        { TopPlayerRole, "topPlayer" },
        { WorldRankRole, "worldRank" },
        { FoundedRole, "founded" }
    };
}

QVariant TeamModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_teams.size()) {
        return {};
    }
    const auto t = m_teams.at(index.row()).toMap();
    switch (role) {
    case NameRole: return t.value(QStringLiteral("name"));
    case TagRole: return t.value(QStringLiteral("tag"));
    case CountryRole: return t.value(QStringLiteral("country"));
    case LogoRole: return t.value(QStringLiteral("logo"));
    case ReputationRole: return t.value(QStringLiteral("reputation"));
    case BudgetRole: return t.value(QStringLiteral("budget"));
    case RosterRole: return t.value(QStringLiteral("roster"));
    case WorldRankRole: return t.value(QStringLiteral("worldRank"));
    case FoundedRole: return t.value(QStringLiteral("founded"));
    case TopPlayerRole: {
        const auto roster = t.value(QStringLiteral("roster")).toList();
        if (roster.isEmpty()) return QString();
        // Show the player with the highest rating as a teaser on the card.
        QVariantMap best = roster.first().toMap();
        for (const auto &p : roster) {
            const auto m = p.toMap();
            if (m.value(QStringLiteral("rating")).toDouble() >
                best.value(QStringLiteral("rating")).toDouble()) {
                best = m;
            }
        }
        return best.value(QStringLiteral("nickname")).toString()
               + QStringLiteral(" (")
               + QString::number(best.value(QStringLiteral("rating")).toDouble(), 'f', 2)
               + QStringLiteral(")");
    }
    }
    return {};
}

QVariantMap TeamModel::teamAt(int index) const
{
    if (index < 0 || index >= m_teams.size()) return {};
    return m_teams.at(index).toMap();
}
