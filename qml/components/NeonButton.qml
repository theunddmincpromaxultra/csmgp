// Tactical-glow primary button.
//
// Two variants:
//   * primary (default): cyan accent — main CTAs
//   * danger=true: red accent — destructive actions like Delete
//
// Hover/press states animate the glow strength and a subtle scale.
// Click is emitted via onClicked like a normal Button.

import QtQuick
import QtQuick.Controls.Basic

Item {
    id: root
    property string text: ""
    property bool primary: true
    property bool danger: false
    property bool ghost: false
    property bool enabledLook: enabled
    signal clicked()

    width: Math.max(160, label.implicitWidth + 60)
    height: 48

    readonly property color accent: danger ? "#ff5d5d"
                                    : ghost ? "#8aa3c0"
                                    : "#3fdcff"
    readonly property color accentSoft: danger ? "#3a0d12"
                                       : ghost ? "#0e151f"
                                       : "#0a2030"

    Rectangle {
        id: glow
        anchors.fill: parent
        anchors.margins: -8
        radius: 14
        color: "transparent"
        border.width: 6
        border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, hover.containsMouse ? 0.22 : 0.10)
        opacity: enabledLook ? 1 : 0.4
        Behavior on border.color { ColorAnimation { duration: 180 } }
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: 8
        color: hover.containsMouse ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.18)
                                   : root.accentSoft
        border.color: root.accent
        border.width: 1.5
        scale: press.pressed ? 0.97 : 1.0
        opacity: enabledLook ? 1 : 0.5
        Behavior on color { ColorAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: 100 } }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: enabledLook ? "#f1fbff" : "#5d6b78"
        font.family: "Inter, Segoe UI, sans-serif"
        font.pixelSize: 14
        font.weight: Font.Bold
        font.letterSpacing: 0.6
    }

    MouseArea {
        id: press
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: enabledLook ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (enabledLook) root.clicked()
    }
    HoverHandler { id: hover }
}
