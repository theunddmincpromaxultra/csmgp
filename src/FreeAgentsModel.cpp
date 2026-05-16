#include "FreeAgentsModel.h"

#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>

FreeAgentsModel::FreeAgentsModel(QObject *parent)
    : QAbstractListModel(parent)
{
    load();
}

void FreeAgentsModel::load()
{
    QFile f(QStringLiteral(":/cs2/data/free_agents.json"));
    if (!f.open(QIODevice::ReadOnly)) {
        qWarning("FreeAgentsModel: bundled free_agents.json missing");
        return;
    }
    const auto doc = QJsonDocument::fromJson(f.readAll());
    if (!doc.isArray()) return;
    beginResetModel();
    m_players = doc.array().toVariantList();
    endResetModel();
    emit countChanged();
}

int FreeAgentsModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_players.size();
}

QHash<int, QByteArray> FreeAgentsModel::roleNames() const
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

QVariant FreeAgentsModel::data(const QModelIndex &index, int role) const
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

QVariantMap FreeAgentsModel::playerAt(int index) const
{
    if (index < 0 || index >= m_players.size()) return {};
    return m_players.at(index).toMap();
}

void FreeAgentsModel::addPlayer(const QVariantMap &player)
{
    beginInsertRows(QModelIndex(), m_players.size(), m_players.size());
    m_players.append(player);
    endInsertRows();
    emit countChanged();
}

void FreeAgentsModel::removePlayerAt(int index)
{
    if (index < 0 || index >= m_players.size()) return;
    beginRemoveRows(QModelIndex(), index, index);
    m_players.removeAt(index);
    endRemoveRows();
    emit countChanged();
}
