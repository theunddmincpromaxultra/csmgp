// Load Game page — 2×3 grid of save slots.
//
// Each slot card shows a detailed snapshot of the saved career: team logo,
// team name, manager name, current week, win/loss record, win rate %,
// budget, reputation, trophies, roster size, last-saved timestamp.
// Empty slots show a dashed outline + "Слот пуст" placeholder.

import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        HudHeader {
            Layout.fillWidth: true
            title: "ЗАГРУЗКА ИГРЫ"
            subtitle: "6 слотов · детальная статистика по каждой карьере"
            onBackClicked: nav.back()
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 3
            columnSpacing: 14
            rowSpacing: 14

            Repeater {
                model: saveSlots
                HudCard {
                    interactive: true
                    Layout.fillWidth: true
                    Layout.preferredHeight: 220

                    // -- Empty slot view -------------------------------------------------
                    Rectangle {
                        anchors.fill: parent
                        visible: model.empty === true
                        color: "transparent"
                        radius: 14
                        border.color: Qt.rgba(0.5, 0.7, 0.85, 0.25)
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "—"
                                color: Qt.rgba(0.55, 0.75, 0.9, 0.5)
                                font.family: "Inter, Segoe UI, sans-serif"
                                font.pixelSize: 48
                                font.weight: Font.Black
                            }
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "Слот " + (model.index + 1) + " · пуст"
                                color: "#7aa8c8"
                                font.family: "Inter, Segoe UI, sans-serif"
                                font.pixelSize: 12
                                font.weight: Font.Bold
                                font.letterSpacing: 2
                            }
                        }
                    }

                    // -- Populated slot view ---------------------------------------------
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 8
                        visible: model.empty === false

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Rectangle {
                                Layout.preferredWidth: 52; Layout.preferredHeight: 52
                                radius: 8
                                color: "#0a1828"
                                border.color: "#3fdcff"
                                border.width: 1
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    source: model.logo || ""
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                Text {
                                    text: model.team
                                    color: "#f5fbff"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 18
                                    font.weight: Font.Black
                                    font.letterSpacing: 1
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: "Менеджер: " + model.manager
                                    color: "#7aa8c8"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                            Rectangle {
                                Layout.preferredWidth: 56; Layout.preferredHeight: 26
                                radius: 6
                                color: "#0a2030"
                                border.color: "#3fdcff"
                                border.width: 1
                                Text {
                                    anchors.centerIn: parent
                                    text: "СЛОТ " + (model.index + 1)
                                    color: "#3fdcff"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                    font.letterSpacing: 1.4
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(0.3, 0.55, 0.8, 0.25) }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 3
                            columnSpacing: 8
                            rowSpacing: 4

                            Repeater {
                                model: [
                                    { label: "НЕДЕЛЯ", value: "" + slotData.week },
                                    { label: "МАТЧИ",  value: "" + slotData.matchesPlayed },
                                    { label: "ТРОФЕИ", value: "" + slotData.trophies },
                                    { label: "ПОБЕДЫ", value: slotData.wins + " / " + slotData.losses },
                                    { label: "WIN %",  value: slotData.winRate + "%" },
                                    { label: "СОСТАВ", value: slotData.rosterSize + " игр." }
                                ]
                                Column {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    Text {
                                        text: modelData.label
                                        color: "#5d8aa8"
                                        font.family: "Inter, Segoe UI, sans-serif"
                                        font.pixelSize: 9
                                        font.weight: Font.Bold
                                        font.letterSpacing: 1.4
                                    }
                                    Text {
                                        text: modelData.value
                                        color: "#e8f4ff"
                                        font.family: "Inter, Segoe UI, sans-serif"
                                        font.pixelSize: 16
                                        font.weight: Font.Bold
                                    }
                                }
                            }
                        }

                        // Bind a "slotData" alias so the Repeater above can reach model
                        // fields by name. This is the easiest pattern in QML.
                        property var slotData: ({
                            week: model.week,
                            matchesPlayed: model.matchesPlayed,
                            trophies: model.trophies,
                            wins: model.wins,
                            losses: model.losses,
                            winRate: model.winRate,
                            rosterSize: model.rosterSize
                        })

                        StatBar {
                            Layout.fillWidth: true
                            label: "БЮДЖЕТ"
                            value: model.budget
                            maxValue: 5000000
                            valueText: "$" + (model.budget || 0).toLocaleString(Qt.locale("en_US"), "f", 0)
                            fillColor: "#3fdcff"
                        }
                        StatBar {
                            Layout.fillWidth: true
                            label: "РЕПУТАЦИЯ"
                            value: model.reputation
                            maxValue: 100
                            fillColor: "#ffb84a"
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text {
                                text: model.savedAt
                                color: "#5d8aa8"
                                font.family: "Inter, Segoe UI, sans-serif"
                                font.pixelSize: 10
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                            NeonButton {
                                text: "ИГРАТЬ"
                                width: 100; height: 32
                                onClicked: {
                                    if (game.loadSlot(model.index)) {
                                        // Same cinematic loading screen the
                                        // New Game flow uses.
                                        nav.go("loading")
                                    }
                                }
                            }
                            NeonButton {
                                text: "УДАЛИТЬ"
                                danger: true
                                width: 90; height: 32
                                onClicked: game.deleteSlot(model.index)
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: model.empty === false ? Qt.PointingHandCursor : Qt.ArrowCursor
                        visible: false
                    }
                }
            }
        }
    }
}
