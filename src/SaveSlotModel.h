// SaveSlotModel — the six save slots the player sees on the Load Game page.
//
// Each row is a snapshot summary that the GameController computes by
// scanning the saves directory. Empty slots are still shown (so the user
// can hit "Save to slot N") but with the `empty` role set to true.

#pragma once

#include <QAbstractListModel>
#include <QVariantList>

class SaveSlotModel : public QAbstractListModel
{
    Q_OBJECT
public:
    enum Role {
        IndexRole = Qt::UserRole + 1,
        EmptyRole,
        ManagerRole,
        TeamRole,
        TagRole,
        LogoRole,
        BudgetRole,
        ReputationRole,
        MatchesPlayedRole,
        WinsRole,
        LossesRole,
        TrophiesRole,
        WeekRole,
        SavedAtRole,
        RosterSizeRole,
        WinRateRole
    };

    explicit SaveSlotModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void setSlots(const QVariantList &newSlots);

private:
    QVariantList m_slots;
};
