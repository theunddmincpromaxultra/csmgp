#include "RosterModel.h"

RosterModel::RosterModel(QObject *parent)
    : QAbstractListModel(parent)
{
}

int RosterModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_players.size();
}

QHash<int, QByteArray> RosterModel::roleNames() const
{
    return {
        { NicknameRole, "nickname" },
        { FullNameRole, "fullName" },
        { CountryRole, "country" },
        { RoleRole, "role" },
        { AgeRole, "age" },
        { RatingRole, "rating" },
        { KdrRole, "kdr" },
        { HeadshotsRole, "headshots" },
        { ClutchesRole, "clutches" },
        { MapPoolRole, "mapPool" },
        { PriceRole, "price" }
    };
}

QVariant RosterModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_players.size()) return {};
    const auto m = m_players.at(index.row()).toMap();
    switch (role) {
    case NicknameRole: return m.value(QStringLiteral("nickname"));
    case FullNameRole: return m.value(QStringLiteral("fullName"));
    case CountryRole: return m.value(QStringLiteral("country"));
    case RoleRole: return m.value(QStringLiteral("role"));
    case AgeRole: return m.value(QStringLiteral("age"));
    case RatingRole: return m.value(QStringLiteral("rating"));
    case KdrRole: return m.value(QStringLiteral("kdr"));
    case HeadshotsRole: return m.value(QStringLiteral("headshots"));
    case ClutchesRole: return m.value(QStringLiteral("clutches"));
    case MapPoolRole: return m.value(QStringLiteral("mapPool"));
    case PriceRole: return m.value(QStringLiteral("price"));
    }
    return {};
}

void RosterModel::clear()
{
    if (m_players.isEmpty()) return;
    beginResetModel();
    m_players.clear();
    endResetModel();
    emit countChanged();
}

void RosterModel::addPlayer(const QVariantMap &player)
{
    beginInsertRows(QModelIndex(), m_players.size(), m_players.size());
    m_players.append(player);
    endInsertRows();
    emit countChanged();
}

void RosterModel::removePlayerAt(int index)
{
    if (index < 0 || index >= m_players.size()) return;
    beginRemoveRows(QModelIndex(), index, index);
    m_players.removeAt(index);
    endRemoveRows();
    emit countChanged();
}

QVariantMap RosterModel::playerAt(int index) const
{
    if (index < 0 || index >= m_players.size()) return {};
    return m_players.at(index).toMap();
}

void RosterModel::setFromVariantList(const QVariantList &players)
{
    beginResetModel();
    m_players = players;
    endResetModel();
    emit countChanged();
}

double RosterModel::averageRating() const
{
    if (m_players.isEmpty()) return 0.0;
    double sum = 0.0;
    int n = 0;
    for (const auto &v : m_players) {
        const auto m = v.toMap();
        sum += m.value(QStringLiteral("rating")).toDouble();
        ++n;
    }
    return n > 0 ? sum / n : 0.0;
}
