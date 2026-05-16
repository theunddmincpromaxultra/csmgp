// Boot splash shown the moment the .exe starts.
//
// Two cinematic phases before the user sees the main menu:
//   1) Publisher mark — Volchay Games crest fades in over the dark backdrop,
//      holds for a beat, then fades out.
//   2) Game title — "COUNTER-STRIKE MANAGER" wordmark with a tactical subline
//      fades in, holds, then fades out.
// Once both phases finish, the page calls `nav.replace("home")` so the
// StackView atomically swaps the splash for the main menu (the user cannot
// hit "back" and land on the boot screen again).
//
// Visuals are deliberately minimal — a deep gradient backdrop, a slow scanline
// overlay, and a subtle pulsing accent ring around the active mark. The goal
// is the same "real game intro" feel as the in-game LoadingPage but framed as
// a publisher-then-title reveal rather than a career bootstrap.
//
// Pressing any key or clicking anywhere skips straight to the main menu so
// the splash never blocks impatient players.

import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    // Phase durations (ms). Tuned so the whole intro lands around ~5s:
    //   publisher: 600 fade-in + 1100 hold + 500 fade-out  = 2200
    //   title    : 600 fade-in + 1300 hold + 500 fade-out  = 2400
    //   handoff  : main menu fades in over its own 320 ms push transition.
    readonly property int publisherInMs:  600
    readonly property int publisherHoldMs: 1100
    readonly property int publisherOutMs: 500
    readonly property int titleInMs:      600
    readonly property int titleHoldMs:    1300
    readonly property int titleOutMs:     500

    // Deep, almost-black backdrop. Intentionally NOT the EpicBackground used
    // elsewhere — the publisher mark should land on a clean canvas, like a
    // film studio bumper.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "#04070d" }
            GradientStop { position: 1.0; color: "#01030a" }
        }
    }

    // Subtle CRT-style scanlines for atmosphere, kept very low so they don't
    // fight the logo.
    ScanlineOverlay {
        anchors.fill: parent
        opacity: 0.05
    }

    // ----- Phase 1: Volchay Games publisher mark -----------------------------
    //
    // Centered crest + soft pulsing halo. Sits at opacity 0 until the boot
    // sequence reaches it, then fades through full opacity and back out.
    Item {
        id: publisher
        anchors.centerIn: parent
        width: Math.min(parent.width * 0.55, 520)
        height: width * 0.6
        opacity: 0

        // Pulsing halo behind the crest so the still image still feels alive
        // during the hold phase.
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.78
            height: width
            radius: width / 2
            color: "transparent"
            border.color: "#3fdcff"
            border.width: 1
            opacity: 0.18
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { from: 0.96; to: 1.06; duration: 1100; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.06; to: 0.96; duration: 1100; easing.type: Easing.InOutSine }
            }
        }

        Image {
            id: publisherMark
            anchors.centerIn: parent
            width: parent.width
            height: parent.height
            source: "qrc:/cs2/logos/volchay_games.svg"
            fillMode: Image.PreserveAspectFit
            smooth: true
            // Higher sourceSize keeps the SVG sharp on larger windows.
            sourceSize.width: 1200
            sourceSize.height: 560
        }

        // Small "PRESENTS" tagline under the crest. Drops in slightly after
        // the crest itself so the eye reads the logo first.
        Text {
            id: presentsText
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.bottom
            anchors.topMargin: 4
            text: "PRESENTS"
            color: "#7aa8c8"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 13
            font.weight: Font.Bold
            font.letterSpacing: 12
            opacity: 0
            Behavior on opacity { NumberAnimation { duration: 320 } }
        }
    }

    // ----- Phase 2: game title wordmark --------------------------------------
    //
    // Two-line wordmark with a thin cyan rule between them. Kept in its own
    // container so we can fade the whole block as a unit.
    Column {
        id: titleBlock
        anchors.centerIn: parent
        spacing: 14
        opacity: 0

        // Tiny "A VOLCHAY GAMES PRODUCTION" credit so the publisher carries
        // through the title reveal.
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "A VOLCHAY GAMES PRODUCTION"
            color: "#7aa8c8"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 6
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "COUNTER-STRIKE"
            color: "#f1fbff"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 56
            font.weight: Font.Black
            font.letterSpacing: 6
        }

        // Cyan divider so the eye separates the franchise name from the genre
        // tag underneath. Width animates in subtly while the title is on.
        Rectangle {
            id: divider
            anchors.horizontalCenter: parent.horizontalCenter
            height: 2
            radius: 1
            color: "#3fdcff"
            width: 0
            NumberAnimation on width {
                id: dividerAnim
                from: 0
                to: 280
                duration: 700
                easing.type: Easing.OutCubic
                running: false
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "MANAGER"
            color: "#3fdcff"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 42
            font.weight: Font.Black
            font.letterSpacing: 18
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "TACTICAL ESPORTS CAREER"
            color: "#9fc6e8"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 13
            font.italic: true
            font.weight: Font.Medium
            font.letterSpacing: 4
        }
    }

    // ----- Boot sequence orchestration ---------------------------------------
    //
    // SequentialAnimation drives the whole intro. Splitting it into
    // PropertyAnimations on the two opacity values + a couple of PauseAnimations
    // makes the timing easy to tweak from the property block above.
    SequentialAnimation {
        id: bootSequence
        running: true

        // Phase 1: Volchay Games crest in -> hold -> out.
        NumberAnimation {
            target: publisher
            property: "opacity"
            from: 0; to: 1
            duration: page.publisherInMs
            easing.type: Easing.OutCubic
        }
        // Drop the "PRESENTS" tagline in once the crest is fully visible so
        // the reveal feels staged rather than flat.
        ScriptAction { script: presentsText.opacity = 1 }
        PauseAnimation { duration: page.publisherHoldMs }
        ScriptAction { script: presentsText.opacity = 0 }
        NumberAnimation {
            target: publisher
            property: "opacity"
            from: 1; to: 0
            duration: page.publisherOutMs
            easing.type: Easing.InCubic
        }

        // Tiny breather between phases so the cuts don't feel back-to-back.
        PauseAnimation { duration: 220 }

        // Phase 2: title block in -> hold -> out. Kick the divider animation
        // exactly when the title starts fading in so they land together.
        ScriptAction { script: dividerAnim.start() }
        NumberAnimation {
            target: titleBlock
            property: "opacity"
            from: 0; to: 1
            duration: page.titleInMs
            easing.type: Easing.OutCubic
        }
        PauseAnimation { duration: page.titleHoldMs }
        NumberAnimation {
            target: titleBlock
            property: "opacity"
            from: 1; to: 0
            duration: page.titleOutMs
            easing.type: Easing.InCubic
        }

        // Hand off to the main menu. Replace rather than push so the splash
        // can't be revisited via the back stack.
        ScriptAction {
            script: {
                if (page.nav) {
                    page.nav.replace("home")
                }
            }
        }
    }

    // Skip handling — any click or key press jumps straight to the main menu.
    // Useful for repeated launches where the player has already seen the bumper.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: page.skip()
    }
    focus: true
    Keys.onPressed: function(event) {
        page.skip()
        event.accepted = true
    }

    function skip() {
        if (!bootSequence.running && titleBlock.opacity === 0 && publisher.opacity === 0)
            return
        bootSequence.stop()
        if (page.nav) {
            page.nav.replace("home")
        }
    }
}
