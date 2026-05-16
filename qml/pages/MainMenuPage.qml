// Main menu: New Game / Load Game / Settings.
//
// Big animated CS2-style title block on the left, three primary actions on
// the right inside a frosted HUD card. Subtle pulsating accent stripe at
// the top of the card.

import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    RowLayout {
        anchors.fill: parent
        spacing: 40

        // -- Left column: brand block ------------------------------------------------
        ColumnLayout {
            Layout.alignment: Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.preferredWidth: parent.width * 0.55
            spacing: 12

            Row {
                spacing: 16
                Rectangle {
                    width: 56; height: 56; radius: 12
                    color: "#0a2030"
                    border.color: "#3fdcff"
                    border.width: 1.5
                    Text {
                        anchors.centerIn: parent
                        text: "CS"
                        color: "#3fdcff"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 26
                        font.weight: Font.Black
                    }
                }
                Column {
                    spacing: 0
                    Text {
                        text: "CS2 MANAGER"
                        color: "#f8feff"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 48
                        font.weight: Font.Black
                        font.letterSpacing: 4
                    }
                    Text {
                        text: "TACTICAL ESPORTS CAREER"
                        color: "#7aa8c8"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 14
                        font.weight: Font.Bold
                        font.letterSpacing: 6
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                Layout.maximumWidth: 540
                text: "Возьми команду CS2 или собери свою с нуля. Подписывай состав, выходи на турниры, поднимай репутацию, бери трофеи."
                color: "#cfe5f5"
                wrapMode: Text.WordWrap
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 15
                font.weight: Font.Medium
            }

            Row {
                spacing: 18
                Text { text: "▲ AIM"; color: "#3fdcff"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "▲ STRAT"; color: "#3fdcff"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "▲ ECON"; color: "#3fdcff"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 2 }
                Text { text: "▲ TEAMPLAY"; color: "#3fdcff"; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 2 }
            }
        }

        // -- Right column: menu card -------------------------------------------------
        HudCard {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: 380
            Layout.preferredHeight: 380

            // Animated cyan accent stripe at the top of the card.
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 3
                radius: 2
                color: "#3fdcff"
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.4; duration: 1400; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 28
                spacing: 16

                Text {
                    text: "ГЛАВНОЕ МЕНЮ"
                    color: "#7aa8c8"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 4
                }

                NeonButton {
                    Layout.fillWidth: true
                    text: "▶  НОВАЯ ИГРА"
                    onClicked: nav.go("newgame")
                }
                NeonButton {
                    Layout.fillWidth: true
                    text: "▤  ЗАГРУЗИТЬ ИГРУ"
                    onClicked: nav.go("load")
                }
                NeonButton {
                    Layout.fillWidth: true
                    ghost: true
                    text: "⚙  НАСТРОЙКИ"
                    onClicked: nav.go("settings")
                }

                Item { Layout.fillHeight: true }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "v0.1.0 · build • " + (game.background ? game.background.toUpperCase() : "")
                    color: "#3d5a72"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 11
                    font.weight: Font.Medium
                    font.letterSpacing: 1.2
                }
            }
        }
    }
}
