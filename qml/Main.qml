// Root QML scene of CS2 Manager.
//
// Responsibilities:
//   * Open a 1280x780 ApplicationWindow with a frosted, animated CS2 backdrop
//   * Drive the page-to-page navigation via a StackView
//   * Run a looping epic theme using QtMultimedia. Volume and on/off are
//     bound to GameController properties so the Settings screen controls
//     them live.
//
// Pages know nothing about each other — they push/pop the next page through
// the `nav` API exposed by this file (`nav.go("settings")`). This keeps each
// page self-contained.

import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtMultimedia
import "components"
import "pages"

ApplicationWindow {
    id: root
    width: 1280
    height: 780
    minimumWidth: 1024
    minimumHeight: 640
    visible: true
    title: "CS2 Manager"
    color: "#04060a"

    // Animated CS2-themed backdrop. Source is bound to `game.background` so the
    // Settings page can hot-swap between maps.
    EpicBackground {
        id: bg
        anchors.fill: parent
        backgroundName: game.background
    }

    // Optional CRT-style scanline overlay for extra atmosphere.
    ScanlineOverlay {
        anchors.fill: parent
        opacity: 0.08
    }

    // -- Music ----------------------------------------------------------------
    //
    // QtMultimedia MediaPlayer with AudioOutput. WAV tracks live next to the
    // .exe (in an `audio/` directory) rather than inside the qrc, because
    // multi-MB WAVs blow up the MSVC C++ compiler (fatal error C1060) when
    // generating qrc_cs2.cpp. game.musicSource returns a file:// URL.
    MediaPlayer {
        id: music
        source: game.musicSource
        loops: MediaPlayer.Infinite
        audioOutput: AudioOutput {
            id: audio
            volume: game.musicEnabled ? game.musicVolume : 0
        }
        Component.onCompleted: if (game.musicEnabled) music.play()
        // When the user picks a different track in Settings the `source`
        // binding refreshes and Qt 6's MediaPlayer auto-stops. Kick it
        // back into PlayingState so swapping tracks doesn't silence the game.
        onSourceChanged: if (game.musicEnabled) music.play()
        // Belt-and-braces: once the new media finishes loading make sure
        // we are actually playing. Covers the case where play() was called
        // before LoadedMedia and got dropped.
        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.LoadedMedia
                && game.musicEnabled
                && playbackState !== MediaPlayer.PlayingState) {
                music.play()
            }
        }
    }

    // React to live changes from the Settings screen (volume slider / mute /
    // track pick).
    Connections {
        target: game
        function onMusicEnabledChanged() {
            if (game.musicEnabled) {
                if (music.playbackState !== MediaPlayer.PlayingState) music.play()
            } else {
                music.pause()
            }
        }
        // Switching tracks emits musicSourceChanged on the controller; the
        // MediaPlayer's `source` binding already updates, but explicitly
        // restarting playback here guarantees we're back in PlayingState
        // even if the new file took an extra frame to load.
        function onMusicSourceChanged() {
            if (game.musicEnabled) music.play()
        }
    }

    // -- Navigation API exposed to pages via `nav` context property -----------
    //
    // We use a StackView with explicit slide+fade transitions for a modern
    // animated feel. Pages call `nav.go("settings")` etc.
    QtObject {
        id: nav
        // `extraProps` is merged into the QML push so callers can configure
        // the destination page (e.g. NewGameChoicePage tells the Select Manager
        // page where to go after «Выбрать менеджера» by setting
        // { nextTarget: "create" } here).
        function go(target, extraProps) { _push(target, extraProps) }
        function back() { if (stack.depth > 1) stack.pop() }
        function home() { while (stack.depth > 1) stack.pop() }
        // Atomically swap the top of the stack with another page. Used by
        // LoadingPage so the user cannot press "back" inside the HQ and land
        // on a stale loading screen.
        function replace(target) { stack.replace(stack.currentItem, _urlFor(target), { nav: nav }) }

        function _urlFor(target) {
            if      (target === "settings")   return "qrc:/qml/pages/SettingsPage.qml"
            else if (target === "load")       return "qrc:/qml/pages/LoadGamePage.qml"
            else if (target === "newgame")    return "qrc:/qml/pages/NewGameChoicePage.qml"
            else if (target === "manager")    return "qrc:/qml/pages/ManagerSetupPage.qml"
            else if (target === "create")     return "qrc:/qml/pages/CreateTeamPage.qml"
            else if (target === "choose")     return "qrc:/qml/pages/ChooseTeamPage.qml"
            else if (target === "loading")    return "qrc:/qml/pages/LoadingPage.qml"
            else if (target === "boot")       return "qrc:/qml/pages/BootSplashPage.qml"
            else if (target === "ingame")     return "qrc:/qml/pages/GameMainPage.qml"
            else if (target === "transfers")  return "qrc:/qml/pages/TransfersPage.qml"
            else if (target === "mail")       return "qrc:/qml/pages/MailPage.qml"
            else if (target === "chat")       return "qrc:/qml/pages/ChatPage.qml"
            else if (target === "staff")      return "qrc:/qml/pages/StaffPage.qml"
            else                              return "qrc:/qml/pages/MainMenuPage.qml"
        }

        function _push(target, extraProps) {
            var props = { nav: nav }
            if (extraProps) {
                for (var k in extraProps) props[k] = extraProps[k]
            }
            stack.push(_urlFor(target), props)
        }
    }

    StackView {
        id: stack
        anchors.fill: parent
        anchors.margins: 24
        // Boot the game with the Volchay Games -> Counter-Strike Manager
        // cinematic splash. The splash itself calls nav.replace("home")
        // once the intro finishes, dropping the player on the main menu.
        initialItem: "qrc:/qml/pages/BootSplashPage.qml"
        // Pass nav as a property on initial item too.
        Component.onCompleted: if (currentItem) currentItem.nav = nav

        pushEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 320; easing.type: Easing.OutCubic }
                NumberAnimation { property: "y"; from: 24; to: 0; duration: 320; easing.type: Easing.OutCubic }
            }
        }
        pushExit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 200 }
        }
        popEnter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 280 }
                NumberAnimation { property: "y"; from: -24; to: 0; duration: 280 }
            }
        }
        popExit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 200 }
        }
    }

    // Toast: small notification at the bottom that listens to game.toast(msg).
    Rectangle {
        id: toast
        property string text: ""
        radius: 10
        color: "#0f1822"
        border.color: "#3aa0ff"
        border.width: 1
        opacity: 0
        height: toastLabel.implicitHeight + 24
        width: Math.min(parent.width - 64, toastLabel.implicitWidth + 64)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        anchors.horizontalCenter: parent.horizontalCenter
        z: 1000

        Text {
            id: toastLabel
            anchors.centerIn: parent
            text: toast.text
            color: "#e8f4ff"
            font.family: "Inter, Segoe UI, sans-serif"
            font.pixelSize: 14
            font.weight: Font.Medium
        }

        Behavior on opacity { NumberAnimation { duration: 220 } }

        Timer {
            id: toastTimer
            interval: 2400
            onTriggered: toast.opacity = 0
        }
    }

    Connections {
        target: game
        function onToast(message) {
            toast.text = message
            toast.opacity = 1
            toastTimer.restart()
        }
    }
}
