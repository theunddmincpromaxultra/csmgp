// RosterModel — the player's current 5 (up to 7) man roster.
//
// Used on the in-game HUD's Transfers page. Roles mirror the player
// schema from the bundled JSON files:
//   * nickname, fullName, country, role, age (string/int)
//   * rating (HLTV-style float, formatted as e.g. 1.12)
//   * price (int — buyout cost in $)
//   * stats: kdr, headshots %, clutches, mapPool (csv string)

#pragma once

#include <QAbstractListModel>
#include <QVariantList>
#include <QVariantMap>

class RosterModel : public QAbstractListModel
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

    explicit RosterModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void clear();
    void addPlayer(const QVariantMap &player);
    void removePlayerAt(int index);
    Q_INVOKABLE QVariantMap playerAt(int index) const;

    QVariantList toVariantList() const { return m_players; }
    void setFromVariantList(const QVariantList &players);

    // Average HLTV-style rating across the current roster.
    double averageRating() const;

signals:
    void countChanged();

private:
    QVariantList m_players;
};
