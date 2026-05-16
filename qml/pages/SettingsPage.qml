// Settings page:
//   * Background switcher (epic CS2-themed SVG backgrounds)
//   * Music on/off toggle
//   * Music volume slider
//
// Every control writes through to `game.<property>` immediately so the
// effect (background swap, volume change) is visible in real time.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    ColumnLayout {
        anchors.fill: parent
        spacing: 18

        HudHeader {
            Layout.fillWidth: true
            title: "НАСТРОЙКИ"
            subtitle: "Фон · Музыка · Громкость"
            onBackClicked: nav.back()
        }

        HudCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 220

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 14

                Text {
                    text: "ЭПИЧНЫЙ ФОН"
                    color: "#7aa8c8"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 14
                    Repeater {
                        model: game.availableBackgrounds
                        Rectangle {
                            width: 168; height: 110; radius: 10
                            color: "transparent"
                            border.color: game.background === modelData ? "#3fdcff"
                                                                        : Qt.rgba(0.25, 0.45, 0.65, 0.45)
                            border.width: game.background === modelData ? 2 : 1
                            clip: true
                            Image {
                                anchors.fill: parent
                                anchors.margins: 2
                                // Same painted PNG that the page uses, scaled down for the thumbnail.
                                source: "qrc:/cs2/images/bg_" + modelData + ".png"
                                sourceSize.width: 336
                                sourceSize.height: 220
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                            }
                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 26
                                color: Qt.rgba(0, 0, 0, 0.55)
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.toUpperCase().replace(/_/g, ' ')
                                    color: "#e8f4ff"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.letterSpacing: 2
                                }
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: game.background = modelData
                            }
                            Behavior on border.color { ColorAnimation { duration: 160 } }
                        }
                    }
                }
            }
        }

        HudCard {
            Layout.fillWidth: true
            Layout.preferredHeight: 200

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 22
                spacing: 18

                Text {
                    text: "МУЗЫКА"
                    color: "#7aa8c8"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12
                    Repeater {
                        model: game.availableMusicTracks
                        Rectangle {
                            Layout.preferredWidth: 120
                            Layout.preferredHeight: 40
                            radius: 8
                            color: game.musicTrack === modelData ? "#0a2030" : "#050a10"
                            border.color: game.musicTrack === modelData ? "#3fdcff" : "#1a2a3a"
                            border.width: 1.5
                            opacity: game.musicEnabled ? 1.0 : 0.4
                            enabled: game.musicEnabled

                            Text {
                                anchors.centerIn: parent
                                text: modelData === "theme_loop" ? "DEFAULT" : modelData.toUpperCase().replace("_", " ")
                                color: game.musicTrack === modelData ? "#3fdcff" : "#7aa8c8"
                                font.family: "Inter, Segoe UI, sans-serif"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: game.musicTrack = modelData
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 24

                    Rectangle {
                        Layout.preferredWidth: 100
                        Layout.preferredHeight: 36
                        radius: 8
                        color: game.musicEnabled ? "#0a2030" : "#1f0a0a"
                        border.color: game.musicEnabled ? "#3fdcff" : "#ff5d5d"
                        border.width: 1.5
                        Text {
                            anchors.centerIn: parent
                            text: game.musicEnabled ? "ВКЛ" : "ВЫКЛ"
                            color: game.musicEnabled ? "#3fdcff" : "#ff7a7a"
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: game.musicEnabled = !game.musicEnabled
                        }
                    }


                    Text {
                        text: "Громкость"
                        color: "#cfe5f5"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }

                    Slider {
                        id: volumeSlider
                        Layout.fillWidth: true
                        from: 0; to: 1
                        value: game.musicVolume
                        onMoved: game.musicVolume = value
                        enabled: game.musicEnabled
                    }

                    Text {
                        text: Math.round(game.musicVolume * 100) + "%"
                        color: "#3fdcff"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 13
                        font.weight: Font.Bold
                        Layout.preferredWidth: 48
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }
}
