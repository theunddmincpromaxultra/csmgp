// New Game step 1 — pick whether to take an existing CS2 team or to
// create your own from scratch.

import QtQuick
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
            title: "НОВАЯ ИГРА"
            subtitle: "Выбери путь: создать команду или взять одну из топ CS2"
            onBackClicked: nav.back()
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 24

            Repeater {
                model: [
                    {
                        title: "СОЗДАТЬ КОМАНДУ",
                        glyph: "+",
                        desc: "Свой логотип, своё название, ты подписываешь весь состав сам. " +
                              "Низкая начальная репутация, но полный контроль.",
                        target: "create",
                        accent: "#3fdcff"
                    },
                    {
                        title: "ВЫБРАТЬ КОМАНДУ",
                        glyph: "•",
                        desc: "Возьми одну из топ-команд CS2 с её актуальным составом и бюджетом. " +
                              "NAVI, Vitality, Spirit, FaZe, MOUZ, G2 и др.",
                        target: "choose",
                        accent: "#ffb84a"
                    }
                ]
                HudCard {
                    interactive: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 1
                        height: 4; radius: 2
                        color: modelData.accent
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 36
                        spacing: 18

                        Text {
                            text: modelData.glyph
                            color: modelData.accent
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 80
                            font.weight: Font.Black
                        }
                        Text {
                            text: modelData.title
                            color: "#f5fbff"
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 28
                            font.weight: Font.Black
                            font.letterSpacing: 2
                        }
                        Text {
                            text: modelData.desc
                            color: "#cfe5f5"
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Item { Layout.fillHeight: true }
                        NeonButton {
                            Layout.alignment: Qt.AlignRight
                            text: "ПЕРЕЙТИ  →"
                            // Both branches funnel through the Select Manager
                            // page first; the chosen branch is remembered as
                            // `nextTarget` so the manager CTA can continue
                            // into create-team or choose-team afterwards.
                            onClicked: nav.go("manager", { nextTarget: modelData.target })
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: nav.go("manager", { nextTarget: modelData.target })
                        z: -1
                    }
                }
            }
        }
    }
}
