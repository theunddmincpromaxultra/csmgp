// Header strip shown at the top of every non-menu page: back button on the
// left, big page title in the middle, optional accessory on the right.

import QtQuick
import QtQuick.Layouts

Item {
    id: root
    property string title: ""
    property string subtitle: ""
    property bool showBack: true
    signal backClicked()
    default property alias rightItem: rightSlot.data

    implicitHeight: 64

    RowLayout {
        anchors.fill: parent
        spacing: 14

        Item {
            visible: root.showBack
            Layout.preferredWidth: visible ? 48 : 0
            Layout.preferredHeight: 48
            Rectangle {
                anchors.fill: parent
                radius: 10
                color: backHover.containsMouse ? Qt.rgba(0.25, 0.7, 0.95, 0.18) : Qt.rgba(0.05, 0.1, 0.18, 0.65)
                border.color: "#2bb8e0"
                border.width: 1
                Behavior on color { ColorAnimation { duration: 160 } }
            }
            Text {
                anchors.centerIn: parent
                text: "←"
                color: "#e8f4ff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 22
                font.weight: Font.Bold
            }
            MouseArea { id: backHover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.backClicked() }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Text {
                text: root.title
                color: "#f5fbff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 26
                font.weight: Font.Black
                font.letterSpacing: 0.6
            }
            Text {
                text: root.subtitle
                color: "#7aa8c8"
                visible: root.subtitle.length > 0
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 13
                font.weight: Font.Medium
                font.letterSpacing: 0.4
            }
        }

        Item { id: rightSlot; Layout.preferredWidth: childrenRect.width; Layout.preferredHeight: implicitHeight }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Qt.rgba(0.25, 0.55, 0.85, 0.35)
    }
}
