// Create Custom Team page.
//   * Logo picker — six bundled "default" logos OR a file-dialog upload
//   * Team name + 3-letter tag input
//   * Manager name input
//   * Готово button — disabled until all required fields are filled

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import "../components"

Item {
    id: page
    property var nav
    property string selectedLogo: game.availableLogos[0]

    function valid() {
        return teamNameField.text.trim().length > 0
            && managerField.text.trim().length > 0
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        HudHeader {
            Layout.fillWidth: true
            title: "СОЗДАНИЕ КОМАНДЫ"
            subtitle: "Логотип · название · менеджер"
            onBackClicked: nav.back()
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 18

            // -- Left: logo picker -----------------------------------------------------
            HudCard {
                Layout.preferredWidth: 440
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 22
                    spacing: 14

                    Text {
                        text: "ЛОГОТИП"
                        color: "#7aa8c8"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 3
                    }

                    Rectangle {
                        Layout.preferredHeight: 180
                        Layout.preferredWidth: 180
                        Layout.alignment: Qt.AlignHCenter
                        radius: 12
                        color: "#0a1828"
                        border.color: "#3fdcff"
                        border.width: 1.5
                        Image {
                            anchors.fill: parent
                            anchors.margins: 12
                            source: page.selectedLogo
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }

                    Text {
                        text: "Выбери из набора:"
                        color: "#cfe5f5"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 12
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 8
                        Repeater {
                            model: game.availableLogos
                            Rectangle {
                                width: 54; height: 54; radius: 8
                                color: "#0a1828"
                                border.color: page.selectedLogo === modelData ? "#3fdcff"
                                                                              : Qt.rgba(0.25, 0.45, 0.65, 0.4)
                                border.width: page.selectedLogo === modelData ? 2 : 1
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    source: modelData
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: page.selectedLogo = modelData
                                }
                                Behavior on border.color { ColorAnimation { duration: 160 } }
                            }
                        }
                    }

                    Text {
                        text: "...или загрузи свой файл:"
                        color: "#cfe5f5"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 12
                    }
                    NeonButton {
                        Layout.fillWidth: true
                        ghost: true
                        text: "▴  ВЫБРАТЬ ФАЙЛ ЛОГОТИПА"
                        onClicked: logoDialog.open()
                    }

                    Item { Layout.fillHeight: true }
                }

                FileDialog {
                    id: logoDialog
                    title: "Выбрать логотип"
                    nameFilters: ["Images (*.png *.jpg *.jpeg *.svg *.webp *.bmp)"]
                    onAccepted: page.selectedLogo = selectedFile
                }
            }

            // -- Right: form -----------------------------------------------------------
            HudCard {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 22
                    spacing: 14

                    Text {
                        text: "ДЕТАЛИ КОМАНДЫ"
                        color: "#7aa8c8"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 3
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            text: "НАЗВАНИЕ КОМАНДЫ"
                            color: "#5d8aa8"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 2
                        }
                        TextField {
                            id: teamNameField
                            Layout.fillWidth: true
                            placeholderText: "Например: Steppe Wolves"
                            font.pixelSize: 16
                            background: Rectangle {
                                color: "#0a1828"
                                border.color: teamNameField.activeFocus ? "#3fdcff"
                                                                        : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                border.width: 1
                                radius: 8
                            }
                            color: "#f1fbff"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            text: "ТЭГ (3–4 СИМВ.)"
                            color: "#5d8aa8"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 2
                        }
                        TextField {
                            id: tagField
                            Layout.preferredWidth: 160
                            placeholderText: "STWV"
                            maximumLength: 5
                            font.pixelSize: 16
                            background: Rectangle {
                                color: "#0a1828"
                                border.color: tagField.activeFocus ? "#3fdcff" : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                border.width: 1
                                radius: 8
                            }
                            color: "#f1fbff"
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            text: "ИМЯ МЕНЕДЖЕРА"
                            color: "#5d8aa8"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 2
                        }
                        TextField {
                            id: managerField
                            Layout.fillWidth: true
                            placeholderText: "Твоё имя"
                            font.pixelSize: 16
                            background: Rectangle {
                                color: "#0a1828"
                                border.color: managerField.activeFocus ? "#3fdcff" : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                border.width: 1
                                radius: 8
                            }
                            color: "#f1fbff"
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Item { Layout.fillWidth: true }
                        NeonButton {
                            text: "ГОТОВО"
                            enabledLook: valid()
                            enabled: valid()
                            onClicked: {
                                game.startCustomCareer(
                                    teamNameField.text.trim(),
                                    tagField.text.trim().toUpperCase(),
                                    page.selectedLogo,
                                    managerField.text.trim()
                                )
                                // Cinematic transition into the HQ.
                                nav.go("loading")
                            }
                        }
                    }
                }
            }
        }
    }
}
