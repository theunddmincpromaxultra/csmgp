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

    // The manager profile is now configured on the dedicated Select Manager
    // page that runs *before* this one. If the user somehow gets here with
    // an empty profile (e.g. opens this URL directly while debugging) we
    // still accept the form so the flow doesn't dead-end.
    readonly property string profileDisplayName: {
        var full = (game.managerFirstName + " " + game.managerLastName).trim()
        if (full.length > 0) return full
        if (game.managerNick.length > 0) return game.managerNick
        return game.managerName
    }

    function valid() {
        return teamNameField.text.trim().length > 0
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

                    // -- Read-only summary of the manager profile selected on
                    // -- the previous page. Click "Изменить" to go back to
                    // -- the Select Manager page and adjust before finalising.
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            text: "МЕНЕДЖЕР"
                            color: "#5d8aa8"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            font.letterSpacing: 2
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 64
                            radius: 8
                            color: "#0a1828"
                            border.color: Qt.rgba(0.25, 0.45, 0.65, 0.5)
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 12

                                Rectangle {
                                    Layout.preferredWidth: 44
                                    Layout.preferredHeight: 44
                                    radius: 22
                                    color: "#04060a"
                                    border.color: "#3fdcff"
                                    border.width: 1.5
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
                                              : "Не выбран"
                                        color: "#f1fbff"
                                        font.family: "Inter, Segoe UI, sans-serif"
                                        font.pixelSize: 15
                                        font.weight: Font.Bold
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: (game.managerNick.length > 0
                                               ? "@" + game.managerNick + "  ·  "
                                               : "") + (game.managerCountry || "—")
                                        color: "#7aa8c8"
                                        font.family: "Inter, Segoe UI, sans-serif"
                                        font.pixelSize: 11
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
                                // The fourth argument is kept for backwards
                                // compatibility with the legacy signature —
                                // the controller will prefer firstName +
                                // lastName from the configured profile when
                                // it's available.
                                game.startCustomCareer(
                                    teamNameField.text.trim(),
                                    tagField.text.trim().toUpperCase(),
                                    page.selectedLogo,
                                    page.profileDisplayName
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
