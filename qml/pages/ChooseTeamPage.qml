// Choose Existing Team page — pick one of the top CS2 teams (each carries
// its current roster and budget) and enter manager name.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav
    property int selectedTeamIndex: -1

    // Mirrors the helper on CreateTeamPage so both team-setup pages render
    // the same read-only manager summary card.
    readonly property string profileDisplayName: {
        var full = (game.managerFirstName + " " + game.managerLastName).trim()
        if (full.length > 0) return full
        if (game.managerNick.length > 0) return game.managerNick
        return game.managerName
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        HudHeader {
            Layout.fillWidth: true
            title: "ВЫБОР КОМАНДЫ CS2"
            subtitle: "Состав, бюджет, мировой ранг — всё актуальное"
            onBackClicked: nav.back()
        }

        // -- Selected-team summary + manager profile preview + CTA --------
        HudCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 80

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16

                Text {
                    text: page.selectedTeamIndex < 0 ? "Команда не выбрана"
                                                     : (teams.teamAt(page.selectedTeamIndex).name || "")
                    color: "#f5fbff"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 18
                    font.weight: Font.Bold
                    Layout.fillWidth: true
                }

                // -- Compact manager profile card with "Изменить" shortcut.
                Rectangle {
                    Layout.preferredHeight: 50
                    Layout.preferredWidth: 280
                    radius: 8
                    color: "#0a1828"
                    border.color: Qt.rgba(0.25, 0.45, 0.65, 0.5)
                    border.width: 1
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 10
                        Rectangle {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34
                            radius: 17
                            color: "#04060a"
                            border.color: "#3fdcff"
                            border.width: 1.2
                            Image {
                                anchors.fill: parent
                                anchors.margins: 3
                                source: game.managerAvatar
                                visible: source.toString().length > 0
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0
                            Text {
                                text: page.profileDisplayName.length > 0
                                      ? page.profileDisplayName
                                      : "Менеджер не выбран"
                                color: "#f1fbff"
                                font.pixelSize: 13
                                font.weight: Font.Bold
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: (game.managerNick.length > 0
                                       ? "@" + game.managerNick
                                       : "—")
                                color: "#7aa8c8"
                                font.pixelSize: 10
                                font.weight: Font.Medium
                            }
                        }
                        NeonButton {
                            text: "ИЗМЕНИТЬ"
                            ghost: true
                            onClicked: nav.back()
                        }
                    }
                }

                NeonButton {
                    text: "ГОТОВО"
                    enabled: page.selectedTeamIndex >= 0
                    enabledLook: enabled
                    onClicked: {
                        // Manager name is sourced from the configured
                        // profile that the previous page wrote into the
                        // controller. The fallback covers slots that load
                        // a legacy save without the profile block.
                        var name = page.profileDisplayName.length > 0
                                   ? page.profileDisplayName
                                   : "Manager"
                        game.startExistingCareer(page.selectedTeamIndex, name)
                        // Cinematic transition into the HQ.
                        nav.go("loading")
                    }
                }
            }
        }

        // -- Team grid ---------------------------------------------------------
        GridView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            cellWidth: width / Math.max(1, Math.floor(width / 280))
            cellHeight: 200
            clip: true
            model: teams

            delegate: Item {
                width: GridView.view.cellWidth
                height: GridView.view.cellHeight

                HudCard {
                    anchors.fill: parent
                    anchors.margins: 6
                    interactive: true
                    border.color: page.selectedTeamIndex === index ? "#3fdcff"
                                                                   : Qt.rgba(0.18, 0.34, 0.5, 0.55)
                    border.width: page.selectedTeamIndex === index ? 2 : 1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 14
                        spacing: 6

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
                                    source: model.logo
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                Text {
                                    text: model.name
                                    color: "#f5fbff"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 16
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: "[" + model.tag + "]  ·  " + model.country
                                    color: "#7aa8c8"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 11
                                    font.weight: Font.Medium
                                }
                            }
                            Rectangle {
                                Layout.preferredWidth: 44; Layout.preferredHeight: 26
                                radius: 6
                                color: "#0a2030"
                                border.color: "#3fdcff"
                                border.width: 1
                                Text {
                                    anchors.centerIn: parent
                                    text: "#" + model.worldRank
                                    color: "#3fdcff"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(0.3, 0.55, 0.8, 0.25) }

                        Text {
                            text: "ТОП: " + model.topPlayer
                            color: "#cfe5f5"
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "СОСТАВ: " + (model.roster ? model.roster.length : 0) + " игроков"
                            color: "#7aa8c8"
                            font.pixelSize: 11
                        }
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
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.selectedTeamIndex = index
                    }
                }
            }
        }
    }
}
