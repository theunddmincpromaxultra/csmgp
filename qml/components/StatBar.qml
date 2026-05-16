// Horizontal animated stat bar. Used for budget bar, reputation bar,
// roster ratings — anywhere a 0..max value should be visualised.

import QtQuick

Item {
    id: root
    property real value: 0          // 0..max
    property real maxValue: 100
    property color trackColor: Qt.rgba(0.18, 0.30, 0.42, 0.55)
    property color fillColor: "#3fdcff"
    property string label: ""
    property string valueText: ""   // optional override; falls back to value/max

    implicitHeight: 30

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 8
        radius: 4
        color: root.trackColor
        border.color: Qt.rgba(0, 0, 0, 0.3)
        border.width: 1

        Rectangle {
            id: fill
            height: parent.height
            anchors.left: parent.left
            radius: parent.radius
            width: Math.max(0, Math.min(parent.width, parent.width * (root.value / Math.max(0.0001, root.maxValue))))
            color: root.fillColor
            Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
        }
    }

    Row {
        anchors.bottom: track.top
        anchors.bottomMargin: 4
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 6

        Text {
            text: root.label
            color: "#8fc6e0"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 11
            font.weight: Font.Bold
            font.letterSpacing: 1
        }
        Item { width: 8; height: 1 }
        Text {
            text: root.valueText !== "" ? root.valueText
                                        : Math.round(root.value) + " / " + Math.round(root.maxValue)
            color: "#e8f4ff"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 11
            font.weight: Font.Medium
        }
    }
}
