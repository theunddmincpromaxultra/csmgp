// Frosted "tactical HUD" card — the standard surface for grouping content.
// Use a single property `interactive` to add a subtle hover lift for
// clickable cards (slots, teams, players).

import QtQuick

Rectangle {
    id: card
    property bool interactive: false
    radius: 14
    color: Qt.rgba(0.04, 0.07, 0.11, 0.78)
    border.color: hover.hovered ? "#2bb8e0" : Qt.rgba(0.18, 0.34, 0.5, 0.55)
    border.width: 1

    // Inner top highlight rim.
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        anchors.topMargin: 1
        height: 1
        color: Qt.rgba(1, 1, 1, 0.06)
    }

    transform: Translate { id: lift; y: interactive && hover.hovered ? -3 : 0
        Behavior on y { NumberAnimation { duration: 160 } }
    }

    Behavior on border.color { ColorAnimation { duration: 150 } }

    HoverHandler { id: hover; enabled: interactive }
}
