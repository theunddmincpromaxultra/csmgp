// Cinematic loading screen shown between the New Game / Load Slot flows
// and the in-game HQ (GameMainPage).
//
// Why it exists:
//   * Sells the transition into the career — it feels like a real game,
//     not just a menu jump.
//   * Gives the GameController a beat to do its work (career bootstrapping,
//     save-slot deserialisation, free-agent roll etc.) without the user
//     seeing a half-built HQ.
//   * Cycles short CS2-themed lore lines so the wait is on-brand.
//
// Behaviour:
//   * EpicBackground reuses the user's chosen map so it visually continues
//     from the previous screen.
//   * A glowing team-logo halo pulses while a horizontal progress bar fills
//     from 0 to 100% over `loadDurationMs`.
//   * When the bar reaches 100% (and the progress animation finishes), we
//     call `nav.replace("ingame")` so the StackView swaps this screen out
//     instead of pushing — the user cannot accidentally hit "back" and
//     return to a loading bar from inside the HQ.

import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    // Total dwell time. Long enough to read a couple of lore lines without
    // feeling stale.
    property int loadDurationMs: 2600

    // Where to send the player when the bar fills. "ingame" replaces the
    // current page with the HQ (default, used by New Career / Load Slot).
    // "home" pops the stack back to the main menu — used when the player
    // hits "В МЕНЮ" inside the HQ so we get the same cinematic
    // transition leaving the career.
    property string nextTarget: "ingame"

    // When leaving the HQ for the main menu we need to clear the career
    // state, but only AFTER the cinematic finishes so the team logo / name
    // remain visible during the load bar.
    property bool resetOnFinish: false

    // Optional caller-controlled copy. When the HQ pushes this screen the
    // career state hasn't been wiped yet, so it can pass overrides; but
    // even if it didn't, we fall back to live `game` bindings below.
    property string headline: "ПОДГОТАВЛИВАЕМ ШТАБ"
    property string displayTeamName: ""
    property string displayTeamTag: ""
    property string displayManagerName: ""
    property string displayTeamLogo: ""
    property var loreLinesOverride: null

    // 0.0 → 1.0, driven by the progress NumberAnimation below. Bar width
    // and the % readout are bound to this so resizing the window mid-load
    // never produces a negative or stale value.
    property real progress: 0.0

    readonly property string _resolvedTeamName: displayTeamName.length > 0 ? displayTeamName : game.teamName
    readonly property string _resolvedTeamTag:  displayTeamTag.length  > 0 ? displayTeamTag  : game.teamTag
    readonly property string _resolvedManager:  displayManagerName.length > 0 ? displayManagerName : game.managerName
    readonly property string _resolvedLogo:     displayTeamLogo.length > 0 ? displayTeamLogo : game.teamLogo

    // CS2-flavoured loading lines. Cycled every ~650 ms so the user sees
    // 3–4 of them before the bar completes.
    readonly property var _defaultLoreLines: [
        "Подписываем контракты с игроками...",
        "Калибруем сенсу на буткемпе...",
        "Открываем кейсы для боевого настроя...",
        "Бронируем VIP-ложу на Major...",
        "Запасаемся энергетиками...",
        "Проверяем антивак на пиксели...",
        "Раздаём смок-лайнаты команде...",
        "Прогреваем зрителей в Twitch-чате...",
        "Считаем ADR за прошлый матч...",
        "Заряжаем мышки и наушники..."
    ]

    readonly property var loreLines:
        (loreLinesOverride && loreLinesOverride.length > 0) ? loreLinesOverride : _defaultLoreLines

    // Animated CS2 backdrop, same map the user is on.
    EpicBackground {
        anchors.fill: parent
        backgroundName: game.background
    }

    // Centred composition — logo halo + team identity + cycling status line.
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 26
        width: Math.min(parent.width * 0.6, 620)

        // Glowing team-logo halo.
        Item {
            Layout.alignment: Qt.AlignHCenter
            width: 220
            height: 220

            // Outer rotating ring — slow CW rotation gives the screen
            // perpetual motion.
            Rectangle {
                anchors.centerIn: parent
                width: 220
                height: 220
                radius: 110
                color: "transparent"
                border.color: "#3fdcff"
                border.width: 1.5
                opacity: 0.35
                RotationAnimator on rotation {
                    from: 0; to: 360; duration: 12000; loops: Animation.Infinite
                }
            }

            // Inner counter-rotating ring with a gap to feel "tactical".
            Rectangle {
                anchors.centerIn: parent
                width: 178
                height: 178
                radius: 89
                color: "transparent"
                border.color: "#3fdcff"
                border.width: 1
                opacity: 0.55
                RotationAnimator on rotation {
                    from: 360; to: 0; duration: 9000; loops: Animation.Infinite
                }
            }

            // Pulsing halo backdrop behind the logo.
            Rectangle {
                anchors.centerIn: parent
                width: 156
                height: 156
                radius: 78
                color: "#0a2030"
                border.color: "#3fdcff"
                border.width: 2
                SequentialAnimation on scale {
                    loops: Animation.Infinite
                    NumberAnimation { from: 1.0; to: 1.08; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.08; to: 1.0; duration: 900; easing.type: Easing.InOutSine }
                }
            }

            // Team logo (svg/png). Fall back to a "CS2" wordmark when the
            // current career has no logo yet (shouldn't normally happen
            // because we only reach this screen after startCustomCareer /
            // startExistingCareer / loadSlot).
            Image {
                id: logoImg
                anchors.centerIn: parent
                width: 120
                height: 120
                source: page._resolvedLogo
                fillMode: Image.PreserveAspectFit
                smooth: true
                visible: status === Image.Ready
            }
            Text {
                anchors.centerIn: parent
                visible: logoImg.status !== Image.Ready
                text: "CS2"
                color: "#3fdcff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 42
                font.weight: Font.Black
                font.letterSpacing: 4
            }
        }

        // Team identity block.
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 4

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: page.headline
                color: "#7aa8c8"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 12
                font.weight: Font.Bold
                font.letterSpacing: 5
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: page._resolvedTeamName.length > 0 ? page._resolvedTeamName.toUpperCase() : "CS2 MANAGER"
                color: "#f1fbff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 36
                font.weight: Font.Black
                font.letterSpacing: 3
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                visible: page._resolvedTeamTag.length > 0
                text: "[" + page._resolvedTeamTag + "] · " + (page._resolvedManager.length > 0 ? page._resolvedManager : "—")
                color: "#3fdcff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 14
                font.weight: Font.Bold
                font.letterSpacing: 2
            }
        }

        // Cycling lore status line.
        Text {
            id: statusText
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            text: page.loreLines[0]
            color: "#9fc6e8"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 14
            font.italic: true
            Behavior on opacity { NumberAnimation { duration: 260 } }
        }

        // Horizontal progress bar — fills from 0 to 1 over loadDurationMs.
        // The bar width is bound to `page.progress` instead of being driven
        // by an `on width` NumberAnimation, because the previous version
        // sampled `barTrack.width` before Layout had resolved it (giving
        // `to: -2` and a final readout of "-1%" — visible in the user's
        // bug report).
        Rectangle {
            id: barTrack
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 380
            Layout.preferredHeight: 8
            radius: 4
            color: "#050a10"
            border.color: "#1a2a3a"
            border.width: 1

            Rectangle {
                id: barFill
                height: parent.height - 2
                width: Math.max(0, (barTrack.width - 2) * page.progress)
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.verticalCenter: parent.verticalCenter
                radius: 3
                color: "#3fdcff"
            }
        }

        // Numeric percentage to the right of the bar.
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Math.round(page.progress * 100) + "%"
            color: "#7aa8c8"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 11
            font.weight: Font.Bold
            font.letterSpacing: 2
        }
    }

    // Drives the bar + percent readout, and dispatches navigation when done.
    NumberAnimation {
        id: fillAnim
        target: page
        property: "progress"
        from: 0.0
        to: 1.0
        duration: page.loadDurationMs
        easing.type: Easing.InOutCubic
        running: true
        onFinished: {
            if (page.resetOnFinish) {
                // Wipe the career state right before we leave — keeping it
                // intact until now meant the player saw their real team
                // identity during the cinematic exit.
                game.resetToMainMenu()
            }
            if (page.nav) {
                if (page.nextTarget === "home") {
                    // Pop everything above the main menu so "back" doesn't
                    // resurface the old career stack.
                    page.nav.home()
                } else {
                    page.nav.replace(page.nextTarget)
                }
            }
        }
    }

    // Status-line cycler. Fades the text in/out for a cinematic feel.
    Timer {
        id: lineCycler
        interval: 650
        running: true
        repeat: true
        property int idx: 0
        onTriggered: {
            idx = (idx + 1) % page.loreLines.length
            statusFade.start()
        }
    }

    SequentialAnimation {
        id: statusFade
        NumberAnimation { target: statusText; property: "opacity"; from: 1.0; to: 0.0; duration: 180 }
        ScriptAction   { script: statusText.text = page.loreLines[lineCycler.idx] }
        NumberAnimation { target: statusText; property: "opacity"; from: 0.0; to: 1.0; duration: 200 }
    }

    // Small top-corner brand mark so the screen still says "CS2 Manager".
    Row {
        spacing: 10
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: 10
        anchors.leftMargin: 14
        Rectangle {
            width: 26; height: 26; radius: 6
            color: "#0a2030"
            border.color: "#3fdcff"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: "CS"
                color: "#3fdcff"
                font.family: "Inter, Segoe UI, sans-serif"
                font.pixelSize: 12
                font.weight: Font.Black
            }
        }
        Text {
            text: "CS2 MANAGER"
            color: "#7aa8c8"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 3
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
