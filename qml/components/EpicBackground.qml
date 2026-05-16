// Animated CS2-themed backdrop.
//
// Renders one of the bundled SVGs (`bg_<name>.svg`) under a slow parallax
// motion + a subtle Ken-Burns-style scale. Falls back to a neutral gradient
// if the SVG fails to load.

import QtQuick

Item {
    id: root
    property string backgroundName: "burning_city"

    // Underlying gradient — visible at the edges when the image is animated.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "#080d18" }
            GradientStop { position: 1.0; color: "#02040a" }
        }
    }

    Image {
        id: bgImage
        anchors.fill: parent
        // Generous oversize so the parallax / Ken Burns don't reveal the edges.
        sourceSize.width: root.width * 1.15
        sourceSize.height: root.height * 1.15
        fillMode: Image.PreserveAspectCrop
        source: "qrc:/cs2/images/bg_" + backgroundName + ".png"
        smooth: true
        opacity: 0.0

        Behavior on source { PropertyAnimation { duration: 0 } }
        Behavior on opacity { NumberAnimation { duration: 360 } }
        onStatusChanged: if (status === Image.Ready) opacity = 1.0

        // Subtle drift — caps at ±20 px so the image is always covering.
        SequentialAnimation on x {
            loops: Animation.Infinite
            NumberAnimation { from: 0; to: -18; duration: 18000; easing.type: Easing.InOutSine }
            NumberAnimation { from: -18; to: 0; duration: 18000; easing.type: Easing.InOutSine }
        }
        SequentialAnimation on y {
            loops: Animation.Infinite
            NumberAnimation { from: 0; to: -12; duration: 22000; easing.type: Easing.InOutSine }
            NumberAnimation { from: -12; to: 0; duration: 22000; easing.type: Easing.InOutSine }
        }

        SequentialAnimation on scale {
            loops: Animation.Infinite
            NumberAnimation { from: 1.04; to: 1.10; duration: 26000; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.10; to: 1.04; duration: 26000; easing.type: Easing.InOutSine }
        }
    }

    // Bottom-aligned vignette layer so HUD text stays legible.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.55; color: Qt.rgba(0, 0, 0, 0.25) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.78) }
        }
    }
}
