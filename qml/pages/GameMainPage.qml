// In-game hub.
//
// Top bar = team identity + key stats + Save / Main Menu / Play Match.
// Side rail = tabs: Overview, Transfers (active), Schedule (placeholder),
// Save Slots, Settings — only Transfers is fully implemented for now.
//
// The user explicitly asked to be able to "sign roster in the Transfers
// section of the in-game menu", so the Transfers tab is the focus here.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav
    property string activeTab: "overview"

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        // -- Top bar -----------------------------------------------------------
        HudCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 96

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 18

                Rectangle {
                    Layout.preferredWidth: 64; Layout.preferredHeight: 64
                    radius: 12
                    color: "#0a1828"
                    border.color: "#3fdcff"
                    border.width: 1.5
                    Image {
                        anchors.fill: parent
                        anchors.margins: 6
                        source: game.teamLogo
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: false
                    Layout.preferredWidth: 280
                    spacing: 0
                    Text {
                        text: game.teamName || "Без названия"
                        color: "#f5fbff"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 22
                        font.weight: Font.Black
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Text {
                        text: "[" + (game.teamTag || "—") + "]  ·  " + (game.isCustomTeam ? "Кастомная" : "Существующая")
                        color: "#7aa8c8"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        font.letterSpacing: 1
                    }
                    Text {
                        text: "Менеджер: " + (game.managerName || "—")
                        color: "#cfe5f5"
                        font.pixelSize: 12
                    }
                }

                // Key stats
                GridLayout {
                    columns: 4
                    rowSpacing: 0
                    columnSpacing: 24
                    Layout.fillWidth: true

                    Repeater {
                        model: [
                            { label: "БЮДЖЕТ",     value: "$" + (game.budget || 0).toLocaleString(Qt.locale("en_US"), "f", 0), color: "#3fdcff" },
                            { label: "РЕПУТАЦИЯ",  value: game.reputation + " / 100", color: "#ffb84a" },
                            { label: "НЕДЕЛЯ",     value: "" + game.currentWeek, color: "#f5fbff" },
                            { label: "ТРОФЕИ",     value: "" + game.trophies, color: "#f1d05b" }
                        ]
                        Column {
                            spacing: 2
                            Text {
                                text: modelData.label
                                color: "#5d8aa8"
                                font.family: "Inter, Segoe UI, sans-serif"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.letterSpacing: 1.6
                            }
                            Text {
                                text: modelData.value
                                color: modelData.color
                                font.family: "Inter, Segoe UI, sans-serif"
                                font.pixelSize: 16
                                font.weight: Font.Black
                            }
                        }
                    }
                }

                // Calendar block: date label + advance-day button. Sits between
                // the key-stats grid and the action buttons so the player
                // can glance at the current date without losing the action
                // CTAs on the far right.
                ColumnLayout {
                    Layout.preferredWidth: 220
                    spacing: 2
                    Text {
                        text: "ДАТА"
                        color: "#5d8aa8"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        font.letterSpacing: 1.6
                    }
                    Text {
                        text: game.currentDateLabel
                        color: "#f1d05b"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 14
                        font.weight: Font.Black
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    NeonButton {
                        text: "СЛЕДУЮЩИЙ ДЕНЬ"
                        ghost: true
                        Layout.preferredHeight: 32
                        onClicked: game.advanceDay()
                    }
                }

                RowLayout {
                    spacing: 6
                    NeonButton {
                        text: "СЫГРАТЬ МАТЧ"
                        onClicked: game.simulateMatch()
                    }
                    NeonButton {
                        text: "СОХРАНИТЬ"
                        ghost: true
                        onClicked: saveDialog.open()
                    }
                    NeonButton {
                        text: "В МЕНЮ"
                        ghost: true
                        // Route the exit through LoadingPage so leaving the
                        // career mirrors the cinematic entry. The career
                        // state stays alive during the load so the screen
                        // can keep showing the team identity; LoadingPage
                        // wipes it via `resetOnFinish` right before popping
                        // back to the main menu.
                        onClicked: {
                            nav.go("loading", {
                                nextTarget: "home",
                                resetOnFinish: true,
                                headline: "ВОЗВРАЩАЕМСЯ В ГЛАВНОЕ МЕНЮ",
                                displayTeamName: game.teamName,
                                displayTeamTag: game.teamTag,
                                displayManagerName: game.managerName,
                                displayTeamLogo: game.teamLogo,
                                loreLinesOverride: [
                                    "Архивируем матчевые отчёты...",
                                    "Прощаемся с тренерским штабом...",
                                    "Снимаем баннеры со стадиона...",
                                    "Сворачиваем кампусный лагерь...",
                                    "Отключаем серверы аналитики...",
                                    "Передаём ключи от штаб-квартиры..."
                                ]
                            })
                        }
                    }
                }
            }
        }

        // -- Tab bar + tab content --------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14

            HudCard {
                Layout.preferredWidth: 200
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 4

                    Repeater {
                        model: [
                            { id: "overview",  label: "ОБЗОР",            glyph: "01" },
                            { id: "transfers", label: "ТРАНСФЕРЫ",        glyph: "02" },
                            { id: "schedule",  label: "РАСПИСАНИЕ",       glyph: "03" },
                            { id: "mail",      label: "ПОЧТА",            glyph: "04" },
                            { id: "chat",      label: "РАЗГОВОР",         glyph: "05" },
                            { id: "staff",     label: "ШТАТ",             glyph: "06" },
                            { id: "slots",     label: "СЛОТЫ СОХРАНЕНИЯ",  glyph: "07" }
                        ]
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 44
                            radius: 8
                            color: page.activeTab === modelData.id ? Qt.rgba(0.25, 0.7, 0.95, 0.18)
                                                                   : (tabHover.containsMouse ? Qt.rgba(0.25, 0.7, 0.95, 0.08) : "transparent")
                            border.color: page.activeTab === modelData.id ? "#3fdcff" : "transparent"
                            border.width: 1
                            Behavior on color { ColorAnimation { duration: 140 } }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                spacing: 10
                                Text { text: modelData.glyph; color: "#3fdcff"; font.pixelSize: 16; font.weight: Font.Bold }
                                Text {
                                    text: modelData.label
                                    color: page.activeTab === modelData.id ? "#f1fbff" : "#a5c8e0"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    font.letterSpacing: 1.2
                                }
                            }
                            MouseArea {
                                id: tabHover
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.activeTab = modelData.id
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // -- Tab content area
            HudCard {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Loader {
                    id: tabLoader
                    anchors.fill: parent
                    anchors.margins: 0
                    sourceComponent: page.activeTab === "transfers" ? transfersInline
                                  : page.activeTab === "schedule"  ? schedulePlaceholder
                                  : page.activeTab === "mail"      ? mailInline
                                  : page.activeTab === "chat"      ? chatInline
                                  : page.activeTab === "staff"     ? staffInline
                                  : page.activeTab === "slots"     ? slotsPlaceholder
                                                                   : overviewTab
                }

                // ---- Overview tab --------------------------------------------------
                Component {
                    id: overviewTab
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 22
                        spacing: 14

                        Text { text: "ОБЗОР"; color: "#7aa8c8"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 3 }

                        Text {
                            text: "Сезон " + game.currentWeek + " · " + (game.isCustomTeam ? "Кастомная команда" : "Существующая команда")
                            color: "#f5fbff"
                            font.pixelSize: 20
                            font.weight: Font.Bold
                        }

                        GridLayout {
                            columns: 3
                            columnSpacing: 24
                            rowSpacing: 18
                            Layout.fillWidth: true
                            Repeater {
                                model: [
                                    { label: "МАТЧИ",  value: "" + game.matchesPlayed },
                                    { label: "ПОБЕДЫ", value: "" + game.wins },
                                    { label: "ПОРАЖ.", value: "" + game.losses },
                                    { label: "WIN %",  value: (game.matchesPlayed > 0 ? Math.round(100 * game.wins / game.matchesPlayed) : 0) + "%" },
                                    { label: "СОСТАВ", value: roster.count + " чел." },
                                    { label: "ТРОФЕИ", value: "" + game.trophies }
                                ]
                                Column {
                                    spacing: 2
                                    Text { text: modelData.label; color: "#5d8aa8"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.6 }
                                    Text { text: modelData.value; color: "#e8f4ff"; font.pixelSize: 22; font.weight: Font.Black }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(0.3, 0.55, 0.8, 0.25) }

                        Text {
                            text: "Перейди во вкладку «ТРАНСФЕРЫ», чтобы подписать или освободить игроков."
                            color: "#cfe5f5"
                            wrapMode: Text.WordWrap
                            font.pixelSize: 13
                            Layout.fillWidth: true
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                // ---- Transfers tab is inline so it has direct access to roster/freeAgents ----
                Component {
                    id: transfersInline
                    TransfersPage {
                        nav: page.nav
                    }
                }

                // ---- Mail / Chat / Staff: each lives in its own QML file under
                // qml/pages/ and is loaded inline so the surrounding hub
                // chrome (top bar, sidebar) keeps its place.
                Component {
                    id: mailInline
                    MailPage {
                        nav: page.nav
                    }
                }
                Component {
                    id: chatInline
                    ChatPage {
                        nav: page.nav
                    }
                }
                Component {
                    id: staffInline
                    StaffPage {
                        nav: page.nav
                    }
                }

                Component {
                    id: schedulePlaceholder
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 22
                        spacing: 8
                        Text { text: "РАСПИСАНИЕ"; color: "#7aa8c8"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 3 }
                        Text {
                            text: "Здесь появятся турниры, недельные матчи и матчдни лиги.\nПока что используй кнопку «СЫГРАТЬ МАТЧ» в шапке, чтобы сыграть."
                            color: "#cfe5f5"
                            wrapMode: Text.WordWrap
                            font.pixelSize: 14
                            Layout.fillWidth: true
                        }
                        Item { Layout.fillHeight: true }
                    }
                }

                Component {
                    id: slotsPlaceholder
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 22
                        spacing: 12
                        Text { text: "СЛОТЫ СОХРАНЕНИЯ"; color: "#7aa8c8"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 3 }
                        Flow {
                            Layout.fillWidth: true
                            spacing: 10
                            Repeater {
                                model: 6
                                NeonButton {
                                    width: 200; height: 44
                                    text: "СОХРАНИТЬ В СЛОТ " + (index + 1)
                                    onClicked: game.saveToSlot(index)
                                }
                            }
                        }
                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }
    }

    // Dialog asking which slot to save into.
    Dialog {
        id: saveDialog
        title: "Сохранить игру"
        modal: true
        anchors.centerIn: parent
        standardButtons: Dialog.Cancel

        ColumnLayout {
            spacing: 10
            Text { text: "Выбери слот:"; color: "#e8f4ff" }
            GridLayout {
                columns: 3
                columnSpacing: 8
                rowSpacing: 8
                Repeater {
                    model: 6
                    NeonButton {
                        width: 150; height: 40
                        text: "СЛОТ " + (index + 1)
                        onClicked: {
                            game.saveToSlot(index)
                            saveDialog.accept()
                        }
                    }
                }
            }
        }
    }
}
