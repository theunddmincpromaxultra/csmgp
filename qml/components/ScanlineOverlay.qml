// Decorative CRT-style horizontal scanlines drawn at the top z-order.
// Pure visual flair — does not block input.

import QtQuick

Item {
    id: root

    Canvas {
        anchors.fill: parent
        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = "rgba(255,255,255,0.16)"
            ctx.lineWidth = 1
            for (let y = 0; y < height; y += 3) {
                ctx.beginPath()
                ctx.moveTo(0, y)
                ctx.lineTo(width, y)
                ctx.stroke()
            }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    // Soft pulsing tint to keep the overlay alive without being distracting.
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        opacity: 0.4
        SequentialAnimation on opacity {
            loops: Animation.Infinite
            NumberAnimation { to: 0.6; duration: 4000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.4; duration: 4000; easing.type: Easing.InOutSine }
        }
    }
}
