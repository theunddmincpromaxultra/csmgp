// FreeAgentsModel — pool of unsigned players the user can buy from in
// the Transfers screen. Same schema as RosterModel.
//
// Initial data is loaded from `:/cs2/data/free_agents.json` at construction.
// When the user signs a player they're removed; when they release one
// they're added back. The list is shared (not per-save-slot) to keep the
// initial implementation small.

#pragma once

#include <QAbstractListModel>
#include <QVariantList>
#include <QVariantMap>

class FreeAgentsModel : public QAbstractListModel
{
    Q_OBJECT
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)
public:
    enum Role {
        NicknameRole = Qt::UserRole + 1,
        FullNameRole,
        CountryRole,
        RoleRole,
        AgeRole,
        RatingRole,
        KdrRole,
        HeadshotsRole,
        ClutchesRole,
        MapPoolRole,
        PriceRole
    };

    explicit FreeAgentsModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE QVariantMap playerAt(int index) const;
    void addPlayer(const QVariantMap &player);
    void removePlayerAt(int index);

signals:
    void countChanged();

private:
    void load();
    QVariantList m_players;
};
