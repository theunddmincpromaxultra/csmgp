// Signed dual-axis slider used by the Select Manager page. Value goes
// from -maxValue to +maxValue with a "rest" point at the middle, exactly
// matching the reference mockup (tick row: 20 15 10 5 0 | 0 5 10 15 20).
//
// The slider does NOT mutate its own value: instead it emits
// `valueChangeRequested(int)` so the parent can enforce a shared points
// budget across multiple sliders before accepting the new value.

import QtQuick

Item {
    id: slider
    property int maxValue: 20
    property int value: 0
    signal valueChangeRequested(int proposedValue)

    implicitHeight: 42

    readonly property real centre: width / 2
    readonly property real reach: Math.max(1, centre - 10)
    readonly property real handleX: centre + (value / Math.max(1, maxValue)) * reach

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: 8
        height: 6
        radius: 3
        color: Qt.rgba(0.18, 0.30, 0.42, 0.55)
        border.color: Qt.rgba(0, 0, 0, 0.3)
        border.width: 1

        // The "fill" extends from the centre toward whichever side the
        // handle has been pulled. We re-anchor based on the sign of value
        // so the cyan bar always sits between the centre and the handle.
        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            x: slider.value >= 0 ? slider.centre
                                 : slider.handleX
            width: Math.abs(slider.value) / Math.max(1, slider.maxValue) * slider.reach
            radius: parent.radius
            color: "#3fdcff"
            opacity: 0.85
        }

        // Centre tick — visual cue for "no points spent on this trait".
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: slider.centre - 1
            width: 2; height: 14
            color: Qt.rgba(0.25, 0.45, 0.65, 0.7)
        }
    }

    Rectangle {
        id: handle
        width: 18; height: 18; radius: 9
        x: slider.handleX - width / 2
        y: track.y + track.height / 2 - height / 2
        color: "#f5fbff"
        border.color: "#3fdcff"
        border.width: 2
    }

    // Click + drag anywhere on the slider strip to set value.
    MouseArea {
        anchors.fill: slider
        cursorShape: Qt.SizeHorCursor
        preventStealing: true
        onPressed: function(mouse) { commit(mouse.x) }
        onPositionChanged: function(mouse) { if (pressed) commit(mouse.x) }

        function commit(x) {
            var raw = (x - slider.centre) / slider.reach * slider.maxValue
            slider.valueChangeRequested(Math.round(raw))
        }
    }

    // Tick row underneath (20 15 10 5 0 | 0 5 10 15 20).
    Row {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: track.bottom
        anchors.topMargin: 6
        Repeater {
            model: [20, 15, 10, 5, 0, 0, 5, 10, 15, 20]
            Item {
                width: slider.width / 10
                height: 14
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData
                    color: "#5d8aa8"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }
        }
    }
}
