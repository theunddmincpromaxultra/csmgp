// TeamModel — list of the real CS2 teams shipped with the app.
//
// The data is loaded once at construction time from the embedded
// `:/cs2/data/cs2_teams.json` resource. Each team carries a current
// 5-player roster (so picking an existing team gives the user a working
// lineup straight away, exactly as the user asked).
//
// Roles exposed to QML:
//   * name, tag, country, logo (string)
//   * reputation, budget (int)
//   * roster (variant-list of player maps)
//   * topPlayer (precomputed for the team card preview)

#pragma once

#include <QAbstractListModel>
#include <QVariantList>
#include <QVariantMap>

class TeamModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Role {
        NameRole = Qt::UserRole + 1,
        TagRole,
        CountryRole,
        LogoRole,
        ReputationRole,
        BudgetRole,
        RosterRole,
        TopPlayerRole,
        WorldRankRole,
        FoundedRole
    };

    explicit TeamModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    Q_INVOKABLE QVariantMap teamAt(int index) const;

private:
    void load();
    QVariantList m_teams;
};
