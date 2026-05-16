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
    //
    // Negative anchors.margins extend the rectangle past the StackView's 24 px
    // margins (configured in Main.qml) so the dark canvas covers the entire
    // window instead of letting the EpicBackground leak through the edges.
    Rectangle {
        anchors.fill: parent
        anchors.margins: -32
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: "#04070d" }
            GradientStop { position: 1.0; color: "#01030a" }
        }
    }

    // Subtle CRT-style scanlines for atmosphere, kept very low so they don't
    // fight the logo. Matches the backdrop's negative margins so the scanlines
    // cover the same full-window area.
    ScanlineOverlay {
        anchors.fill: parent
        anchors.margins: -32
        opacity: 0.05
    }

    // ----- Phase 1: Volchay Games publisher mark -----------------------------
    //
    // Pure-typography publisher bumper — no graphic marks, no frame. A thin
    // cyan rule on each side of the wordmark gives a tactical "studio bumper"
    // feel without competing with the title that follows.
    Column {
        id: publisher
        anchors.centerIn: parent
        spacing: 14
        opacity: 0

        // Main wordmark: tracked-out caps in pure white. The huge letter
        // spacing is what makes it read as a publisher mark instead of a
        // generic header.
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 22

            // Animated cyan rule that grows from 0 in sync with the fade-in.
            // Sits to the left of the wordmark — its mirror sits on the right.
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 0
                height: 2
                radius: 1
                color: "#3fdcff"
                NumberAnimation on width {
                    id: pubRuleLeftAnim
                    from: 0; to: 80
                    duration: 700
                    easing.type: Easing.OutCubic
                    running: false
                }
            }

            Text {
                id: publisherWordmark
                anchors.verticalCenter: parent.verticalCenter
                text: "VOLCHAY GAMES"
                color: "#f1fbff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 48
                font.weight: Font.Black
                font.letterSpacing: 14
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 0
                height: 2
                radius: 1
                color: "#3fdcff"
                NumberAnimation on width {
                    id: pubRuleRightAnim
                    from: 0; to: 80
                    duration: 700
                    easing.type: Easing.OutCubic
                    running: false
                }
            }
        }

        // Small "PRESENTS" tagline under the wordmark. Drops in slightly
        // after the wordmark itself so the eye reads the studio first.
        Text {
            id: presentsText
            anchors.horizontalCenter: parent.horizontalCenter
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

        // Phase 1: Volchay Games wordmark in -> hold -> out. Kick the two
        // accent rules at the same moment the wordmark begins fading in so
        // they land in sync.
        ScriptAction { script: { pubRuleLeftAnim.start(); pubRuleRightAnim.start() } }
        NumberAnimation {
            target: publisher
            property: "opacity"
            from: 0; to: 1
            duration: page.publisherInMs
            easing.type: Easing.OutCubic
        }
        // Drop the "PRESENTS" tagline in once the wordmark is fully visible
        // so the reveal feels staged rather than flat.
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
