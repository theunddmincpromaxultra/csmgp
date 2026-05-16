// Transfers — sign or release players to build your roster.
// Left = current roster (with release button), right = free-agent pool
// (with sign button + price + rating).
//
// All actions go through GameController so prices, budget and roster
// stay consistent.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        // -- Current roster ---------------------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                spacing: 10
                Text {
                    text: "ТЕКУЩИЙ СОСТАВ"
                    color: "#7aa8c8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }
                Text {
                    text: roster.count + " / 7"
                    color: "#3fdcff"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "БЮДЖЕТ: $" + (game.budget || 0).toLocaleString(Qt.locale("en_US"), "f", 0)
                    color: "#ffb84a"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                }
            }

            ListView {
                id: rosterList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: roster
                spacing: 8

                delegate: HudCard {
                    width: rosterList.width
                    height: 80

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        Rectangle {
                            Layout.preferredWidth: 46; Layout.preferredHeight: 46
                            radius: 23
                            color: "#0a1828"
                            border.color: "#3fdcff"
                            border.width: 1.5
                            Text {
                                anchors.centerIn: parent
                                text: (model.nickname || "?").substring(0, 1).toUpperCase()
                                color: "#3fdcff"
                                font.pixelSize: 20
                                font.weight: Font.Black
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            Text {
                                text: model.nickname + "   " +
                                      (model.country ? "(" + model.country + ")" : "")
                                color: "#f5fbff"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: model.fullName + "  ·  " + model.role + "  ·  " + model.age + " лет"
                                color: "#7aa8c8"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "K/D " + model.kdr + "  ·  HS " + model.headshots + "%  ·  Карты: " + model.mapPool
                                color: "#a5c8e0"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                        ColumnLayout {
                            spacing: 0
                            Layout.preferredWidth: 70
                            Text {
                                text: (typeof model.rating === "number" ? model.rating.toFixed(2) : model.rating)
                                color: "#3fdcff"
                                font.pixelSize: 22
                                font.weight: Font.Black
                                Layout.alignment: Qt.AlignRight
                            }
                            Text {
                                text: "RATING"
                                color: "#5d8aa8"
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.letterSpacing: 1.6
                                Layout.alignment: Qt.AlignRight
                            }
                        }
                        NeonButton {
                            text: "ОСВОБОД."
                            danger: true
                            width: 110; height: 36
                            onClicked: game.releasePlayer(index)
                        }
                    }
                }

                // Empty state
                Text {
                    visible: roster.count === 0
                    anchors.centerIn: parent
                    text: "Состав пуст. Подпиши игроков справа →"
                    color: "#5d8aa8"
                    font.pixelSize: 13
                }
            }
        }

        // -- Vertical divider -------------------------------------------------
        Rectangle {
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            color: Qt.rgba(0.3, 0.55, 0.8, 0.25)
        }

        // -- Free agents ------------------------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                spacing: 10
                Text {
                    text: "СВОБОДНЫЕ АГЕНТЫ"
                    color: "#7aa8c8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }
                Text {
                    text: freeAgents.count + " доступно"
                    color: "#3fdcff"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }

            ListView {
                id: agentsList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: freeAgents
                spacing: 8

                delegate: HudCard {
                    width: agentsList.width
                    height: 88

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        Rectangle {
                            Layout.preferredWidth: 46; Layout.preferredHeight: 46
                            radius: 23
                            color: "#1a1206"
                            border.color: "#ffb84a"
                            border.width: 1.5
                            Text {
                                anchors.centerIn: parent
                                text: (model.nickname || "?").substring(0, 1).toUpperCase()
                                color: "#ffb84a"
                                font.pixelSize: 20
                                font.weight: Font.Black
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            Text {
                                text: model.nickname + "   " + (model.country ? "(" + model.country + ")" : "")
                                color: "#f5fbff"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: model.fullName + "  ·  " + model.role + "  ·  " + model.age + " лет"
                                color: "#7aa8c8"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "K/D " + model.kdr + "  ·  HS " + model.headshots + "%  ·  Клатчи " + model.clutches + "%"
                                color: "#a5c8e0"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "Карты: " + model.mapPool
                                color: "#7aa8c8"
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                        ColumnLayout {
                            Layout.preferredWidth: 100
                            spacing: 2
                            Text {
                                text: (typeof model.rating === "number" ? model.rating.toFixed(2) : model.rating)
                                color: "#ffb84a"
                                font.pixelSize: 20
                                font.weight: Font.Black
                                Layout.alignment: Qt.AlignRight
                            }
                            Text {
                                text: "$" + (model.price || 0).toLocaleString(Qt.locale("en_US"), "f", 0)
                                color: "#cfe5f5"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                Layout.alignment: Qt.AlignRight
                            }
                            Text {
                                text: "RATING / ЦЕНА"
                                color: "#5d8aa8"
                                font.pixelSize: 8
                                font.weight: Font.Bold
                                font.letterSpacing: 1.4
                                Layout.alignment: Qt.AlignRight
                            }
                        }
                        NeonButton {
                            text: "ПОДПИС."
                            width: 110; height: 36
                            enabled: roster.count < 7 && game.budget >= (model.price || 0)
                            enabledLook: enabled
                            onClicked: game.signPlayer(index)
                        }
                    }
                }
            }
        }
    }
}
