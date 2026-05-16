#include "SaveSlotModel.h"

SaveSlotModel::SaveSlotModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int SaveSlotModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_slots.size();
}

QHash<int, QByteArray> SaveSlotModel::roleNames() const
{
    return {
        { IndexRole, "index" },
        { EmptyRole, "empty" },
        { ManagerRole, "manager" },
        { TeamRole, "team" },
        { TagRole, "tag" },
        { LogoRole, "logo" },
        { BudgetRole, "budget" },
        { ReputationRole, "reputation" },
        { MatchesPlayedRole, "matchesPlayed" },
        { WinsRole, "wins" },
        { LossesRole, "losses" },
        { TrophiesRole, "trophies" },
        { WeekRole, "week" },
        { SavedAtRole, "savedAt" },
        { RosterSizeRole, "rosterSize" },
        { WinRateRole, "winRate" }
    };
}

QVariant SaveSlotModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_slots.size()) return {};
    const auto m = m_slots.at(index.row()).toMap();
    switch (role) {
    case IndexRole: return m.value(QStringLiteral("index"));
    case EmptyRole: return m.value(QStringLiteral("empty"));
    case ManagerRole: return m.value(QStringLiteral("manager"));
    case TeamRole: return m.value(QStringLiteral("team"));
    case TagRole: return m.value(QStringLiteral("tag"));
    case LogoRole: return m.value(QStringLiteral("logo"));
    case BudgetRole: return m.value(QStringLiteral("budget"));
    case ReputationRole: return m.value(QStringLiteral("reputation"));
    case MatchesPlayedRole: return m.value(QStringLiteral("matchesPlayed"));
    case WinsRole: return m.value(QStringLiteral("wins"));
    case LossesRole: return m.value(QStringLiteral("losses"));
    case TrophiesRole: return m.value(QStringLiteral("trophies"));
    case WeekRole: return m.value(QStringLiteral("week"));
    case SavedAtRole: return m.value(QStringLiteral("savedAt"));
    case RosterSizeRole: return m.value(QStringLiteral("rosterSize"));
    case WinRateRole: return m.value(QStringLiteral("winRate"));
    }
    return {};
}

void SaveSlotModel::setSlots(const QVariantList &newSlots)
{
    beginResetModel();
    m_slots = newSlots;
    endResetModel();
}
