// Select Manager page — the flexible manager configurator referenced from
// the user's mockup. It has two side-by-side cards:
//
//   * Left:  six signed sliders (trait pairs) sharing a fixed point budget,
//            a "Случайно" button to randomise just the stats, and a running
//            "Осталось очков" counter so the user can see how many points
//            are left to spend.
//   * Right: identity block — nickname, first/last name, gender, country,
//            date of birth, plus the avatar with upload / cycle controls.
//
// At the bottom: a big "Рандомизировать всё" that re-rolls both halves and
// the primary CTA "Выбрать менеджера" which commits the profile into
// GameController and either continues into the chosen team-setup flow
// ("create" or "choose") or — if `nextTarget` is empty — falls back to
// the previous page.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import "../components"

Item {
    id: page
    property var nav
    // Filled in by NewGameChoicePage so the CTA knows where to go next.
    // Possible values: "create", "choose". Empty means "go back instead".
    property string nextTarget: ""

    // -- Local UI state — pre-filled from anything the controller already
    // -- has (so the user can come back and tweak), otherwise defaulted.
    property string nickValue: game.managerNick
    property string firstNameValue: game.managerFirstName
    property string lastNameValue: game.managerLastName
    property string genderValue: game.managerGender !== "" ? game.managerGender : "M"
    property string countryValue: game.managerCountry !== ""
                                  ? game.managerCountry
                                  : (game.availableCountries.length > 0
                                     ? game.availableCountries[0]
                                     : "")
    property int birthDayValue:   game.managerBirthDay   > 0    ? game.managerBirthDay   : 1
    property int birthMonthValue: game.managerBirthMonth > 0    ? game.managerBirthMonth : 1
    property int birthYearValue:  game.managerBirthYear  > 1900 ? game.managerBirthYear  : 1995
    property string avatarValue:  game.managerAvatar !== ""
                                  ? game.managerAvatar
                                  : (game.availableManagerAvatars.length > 0
                                     ? game.availableManagerAvatars[0]
                                     : "")
    // Six signed slider values, pre-loaded from the controller.
    property var skillValues: {
        var seed = game.managerSkills
        if (seed && seed.length === 6) {
            return [seed[0], seed[1], seed[2], seed[3], seed[4], seed[5]]
        }
        return [0, 0, 0, 0, 0, 0]
    }

    readonly property int skillMax: game.skillMax
    readonly property int skillBudget: game.skillBudget
    // Sum of |value| across all sliders.
    readonly property int skillSpent: {
        var s = 0
        for (var i = 0; i < skillValues.length; ++i) {
            s += Math.abs(skillValues[i])
        }
        return s
    }
    readonly property int skillRemaining: Math.max(0, skillBudget - skillSpent)

    // Russian month names used by the DOB pickers. Localised here rather
    // than relying on Qt.locale() because the rest of the app is RU.
    readonly property var monthNames: [
        "Январь", "Февраль", "Март", "Апрель", "Май", "Июнь",
        "Июль", "Август", "Сентябрь", "Октябрь", "Ноябрь", "Декабрь"
    ]

    // ---------------------------------------------------------------- helpers
    function valid() {
        return nickValue.trim().length > 0
            && firstNameValue.trim().length > 0
            && lastNameValue.trim().length > 0
            && countryValue.length > 0
    }

    // Clamp a new value against both the per-slider hard cap and the
    // total points budget. If the user is trying to push a slider further
    // out than the remaining budget allows, we trim the request rather
    // than rejecting it outright so the handle still tracks the cursor.
    function setSkill(idx, raw) {
        var clamped = Math.max(-skillMax, Math.min(skillMax, Math.round(raw)))
        var current = skillValues[idx]
        var deltaSpent = Math.abs(clamped) - Math.abs(current)
        if (deltaSpent > 0 && skillSpent + deltaSpent > skillBudget) {
            var room = skillBudget - (skillSpent - Math.abs(current))
            var sign = clamped < 0 ? -1 : 1
            clamped = sign * Math.max(0, Math.min(Math.abs(clamped), room))
        }
        var next = skillValues.slice()
        next[idx] = clamped
        skillValues = next
    }

    function randomizeSkills() {
        var next = [0, 0, 0, 0, 0, 0]
        var remaining = skillBudget
        // Spread the budget across the six sliders with random "weights"
        // that always sum to ~1.0, then snap to integers while keeping
        // the running total honest.
        var weights = []
        var totalWeight = 0
        for (var i = 0; i < 6; ++i) {
            var w = Math.random()
            weights.push(w)
            totalWeight += w
        }
        for (var j = 0; j < 6; ++j) {
            var alloc = Math.round(weights[j] / totalWeight * skillBudget)
            alloc = Math.min(alloc, skillMax)
            alloc = Math.min(alloc, remaining)
            remaining -= alloc
            var sign = Math.random() < 0.5 ? -1 : 1
            next[j] = sign * alloc
        }
        skillValues = next
    }

    function randomizeProfile() {
        var nicks = ["VoidCrusader_3ae", "AceStrike", "TheCommander", "NeonHaze",
                     "ClutchFactor", "SpectreOps", "CipherKing", "FrostlineX",
                     "EchoTac", "Vyrtl_AWP"]
        var firsts = ["Michelle", "Alex", "Pavel", "Yulia", "Daniel",
                      "Oksana", "Marcus", "Inara", "Sergey", "Linnea"]
        var lasts  = ["Clark", "Volkov", "Petrov", "Stone", "Liu",
                      "Marchetti", "Bauer", "Andersson", "Cruz", "Yamada"]
        nickValue = nicks[Math.floor(Math.random() * nicks.length)]
        firstNameValue = firsts[Math.floor(Math.random() * firsts.length)]
        lastNameValue = lasts[Math.floor(Math.random() * lasts.length)]
        genderValue = Math.random() < 0.5 ? "M" : "F"
        var countries = game.availableCountries
        countryValue = countries[Math.floor(Math.random() * countries.length)]
        birthDayValue = 1 + Math.floor(Math.random() * 28)
        birthMonthValue = 1 + Math.floor(Math.random() * 12)
        birthYearValue = 1975 + Math.floor(Math.random() * 25)
        var avatars = game.availableManagerAvatars
        avatarValue = avatars[Math.floor(Math.random() * avatars.length)]
    }

    function cycleAvatar() {
        var avatars = game.availableManagerAvatars
        if (!avatars.length) return
        var i = -1
        for (var k = 0; k < avatars.length; ++k) {
            if (avatars[k] === avatarValue) { i = k; break }
        }
        i = (i + 1) % avatars.length
        avatarValue = avatars[i]
    }

    function buildIntList(lo, hi) {
        var arr = []
        for (var i = lo; i <= hi; ++i) arr.push(i)
        return arr
    }

    function indexOfCountry(name) {
        var arr = game.availableCountries
        for (var i = 0; i < arr.length; ++i) {
            if (arr[i] === name) return i
        }
        return 0
    }

    // -------------------------------------------------------------- layout
    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        HudHeader {
            Layout.fillWidth: true
            title: "ВЫБОР МЕНЕДЖЕРА"
            subtitle: "Распредели очки навыков и заполни профиль менеджера"
            onBackClicked: nav.back()
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // ============================ LEFT — skill sliders ===============
            HudCard {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 8

                    Text {
                        text: "НАВЫКИ"
                        color: "#7aa8c8"
                        font.family: "Inter, Segoe UI, sans-serif"
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        font.letterSpacing: 3
                    }

                    Repeater {
                        model: game.managerSkillLabels
                        delegate: ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: modelData.left.toUpperCase()
                                    color: "#cfe5f5"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.letterSpacing: 1.4
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: modelData.right.toUpperCase()
                                    color: "#cfe5f5"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.letterSpacing: 1.4
                                    horizontalAlignment: Text.AlignRight
                                    Layout.fillWidth: true
                                }
                            }

                            TraitSlider {
                                Layout.fillWidth: true
                                maxValue: page.skillMax
                                value: page.skillValues[index]
                                onValueChangeRequested: function(proposedValue) {
                                    page.setSkill(index, proposedValue)
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        NeonButton {
                            text: "СЛУЧАЙНО"
                            ghost: true
                            onClicked: page.randomizeSkills()
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: "ОСТАЛОСЬ ОЧКОВ:"
                            color: "#7aa8c8"
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            font.letterSpacing: 1.6
                        }
                        Text {
                            text: page.skillRemaining
                            color: page.skillRemaining === 0 ? "#3fdcff" : "#ffb84a"
                            font.family: "Inter, Segoe UI, sans-serif"
                            font.pixelSize: 22
                            font.weight: Font.Black
                        }
                    }
                }
            }

            // ============================ RIGHT — profile ====================
            HudCard {
                Layout.fillWidth: true
                Layout.fillHeight: true

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 16

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 10

                        // -- Nick + First name in one row -----------------
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    text: "НИК *"
                                    color: "#5d8aa8"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.letterSpacing: 2
                                }
                                TextField {
                                    id: nickField
                                    Layout.fillWidth: true
                                    placeholderText: "VoidCrusader_3ae"
                                    text: page.nickValue
                                    font.pixelSize: 15
                                    color: "#f1fbff"
                                    background: Rectangle {
                                        color: "#0a1828"
                                        border.color: nickField.activeFocus ? "#3fdcff"
                                                                            : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                        border.width: 1
                                        radius: 8
                                    }
                                    onTextEdited: page.nickValue = text
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Text {
                                    text: "ИМЯ *"
                                    color: "#5d8aa8"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.letterSpacing: 2
                                }
                                TextField {
                                    id: firstNameField
                                    Layout.fillWidth: true
                                    placeholderText: "Michelle"
                                    text: page.firstNameValue
                                    font.pixelSize: 15
                                    color: "#f1fbff"
                                    background: Rectangle {
                                        color: "#0a1828"
                                        border.color: firstNameField.activeFocus ? "#3fdcff"
                                                                                  : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                        border.width: 1
                                        radius: 8
                                    }
                                    onTextEdited: page.firstNameValue = text
                                }
                            }
                        }

                        // -- Last name ------------------------------------
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: "ФАМИЛИЯ *"
                                color: "#5d8aa8"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.letterSpacing: 2
                            }
                            TextField {
                                id: lastNameField
                                Layout.fillWidth: true
                                placeholderText: "Clark"
                                text: page.lastNameValue
                                font.pixelSize: 15
                                color: "#f1fbff"
                                background: Rectangle {
                                    color: "#0a1828"
                                    border.color: lastNameField.activeFocus ? "#3fdcff"
                                                                            : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                    border.width: 1
                                    radius: 8
                                }
                                onTextEdited: page.lastNameValue = text
                            }
                        }

                        // -- Gender toggle --------------------------------
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: "ПОЛ *"
                                color: "#5d8aa8"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.letterSpacing: 2
                            }
                            RowLayout {
                                spacing: 12
                                Repeater {
                                    model: 2
                                    delegate: Rectangle {
                                        id: genderItem
                                        property string key:   index === 0 ? "M" : "F"
                                        property string label: index === 0 ? "M" : "F"
                                        property bool selected: page.genderValue === genderItem.key
                                        implicitWidth: 72
                                        implicitHeight: 36
                                        radius: 8
                                        color: genderItem.selected ? Qt.rgba(0.25, 0.7, 0.95, 0.20)
                                                                   : "#0a1828"
                                        border.color: genderItem.selected ? "#3fdcff"
                                                                          : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                        border.width: genderItem.selected ? 2 : 1

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 10
                                            spacing: 8
                                            Rectangle {
                                                Layout.preferredWidth: 18
                                                Layout.preferredHeight: 18
                                                radius: 4
                                                color: genderItem.selected ? "#3fdcff" : "transparent"
                                                border.color: "#3fdcff"
                                                border.width: 1.5
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: genderItem.selected ? "x" : ""
                                                    color: "#04060a"
                                                    font.pixelSize: 12
                                                    font.weight: Font.Black
                                                }
                                            }
                                            Text {
                                                text: genderItem.label
                                                color: "#f1fbff"
                                                font.family: "Inter, Segoe UI, sans-serif"
                                                font.pixelSize: 15
                                                font.weight: Font.Bold
                                                Layout.fillWidth: true
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: page.genderValue = genderItem.key
                                        }
                                        Behavior on border.color { ColorAnimation { duration: 140 } }
                                    }
                                }
                            }
                        }

                        // -- Country dropdown -----------------------------
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: "СТРАНА *"
                                color: "#5d8aa8"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.letterSpacing: 2
                            }
                            ComboBox {
                                id: countryCombo
                                Layout.fillWidth: true
                                model: game.availableCountries
                                currentIndex: page.indexOfCountry(page.countryValue)
                                onActivated: function(idx) {
                                    page.countryValue = game.availableCountries[idx]
                                }
                                background: Rectangle {
                                    color: "#0a1828"
                                    border.color: countryCombo.activeFocus ? "#3fdcff"
                                                                           : Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                    border.width: 1
                                    radius: 8
                                }
                                contentItem: Text {
                                    text: countryCombo.displayText
                                    color: "#f1fbff"
                                    font.family: "Inter, Segoe UI, sans-serif"
                                    font.pixelSize: 14
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 12
                                }
                            }
                        }

                        // -- DOB triple-spinner ---------------------------
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Text {
                                text: "ДАТА РОЖДЕНИЯ *"
                                color: "#5d8aa8"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.letterSpacing: 2
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                ComboBox {
                                    id: dayCombo
                                    Layout.preferredWidth: 90
                                    model: page.buildIntList(1, 31)
                                    currentIndex: page.birthDayValue - 1
                                    onActivated: function(idx) { page.birthDayValue = idx + 1 }
                                    background: Rectangle {
                                        color: "#0a1828"
                                        border.color: Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                        border.width: 1
                                        radius: 8
                                    }
                                    contentItem: Text {
                                        text: dayCombo.displayText
                                        color: "#f1fbff"
                                        font.pixelSize: 14
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 10
                                    }
                                }

                                ComboBox {
                                    id: monthCombo
                                    Layout.fillWidth: true
                                    model: page.monthNames
                                    currentIndex: page.birthMonthValue - 1
                                    onActivated: function(idx) { page.birthMonthValue = idx + 1 }
                                    background: Rectangle {
                                        color: "#0a1828"
                                        border.color: Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                        border.width: 1
                                        radius: 8
                                    }
                                    contentItem: Text {
                                        text: monthCombo.displayText
                                        color: "#f1fbff"
                                        font.pixelSize: 14
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 10
                                    }
                                }

                                ComboBox {
                                    id: yearCombo
                                    Layout.preferredWidth: 110
                                    model: page.buildIntList(1950, 2010)
                                    currentIndex: page.birthYearValue - 1950
                                    onActivated: function(idx) { page.birthYearValue = idx + 1950 }
                                    background: Rectangle {
                                        color: "#0a1828"
                                        border.color: Qt.rgba(0.25, 0.45, 0.65, 0.5)
                                        border.width: 1
                                        radius: 8
                                    }
                                    contentItem: Text {
                                        text: yearCombo.displayText
                                        color: "#f1fbff"
                                        font.pixelSize: 14
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 10
                                    }
                                }
                            }
                        }

                        Item { Layout.fillHeight: true }

                        // Per-card randomise sits at the bottom-right like in
                        // the mockup so symmetry with the stats card is kept.
                        RowLayout {
                            Layout.fillWidth: true
                            Item { Layout.fillWidth: true }
                            NeonButton {
                                text: "СЛУЧАЙНО"
                                ghost: true
                                onClicked: page.randomizeProfile()
                            }
                        }
                    }

                    // -------------------- right column: avatar -----------------
                    ColumnLayout {
                        Layout.preferredWidth: 200
                        Layout.fillHeight: true
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 200
                            Layout.preferredHeight: 200
                            Layout.alignment: Qt.AlignHCenter
                            radius: 12
                            color: "#0a1828"
                            border.color: "#3fdcff"
                            border.width: 1.5
                            Image {
                                anchors.fill: parent
                                anchors.margins: 6
                                source: page.avatarValue
                                fillMode: Image.PreserveAspectCrop
                                smooth: true
                            }
                        }

                        NeonButton {
                            Layout.fillWidth: true
                            text: "ЗАГРУЗИТЬ"
                            ghost: true
                            onClicked: avatarDialog.open()
                        }
                        NeonButton {
                            Layout.fillWidth: true
                            text: "ВЫБРАТЬ  →"
                            onClicked: page.cycleAvatar()
                        }

                        Item { Layout.fillHeight: true }
                    }
                }

                FileDialog {
                    id: avatarDialog
                    title: "Выбрать аватар"
                    nameFilters: ["Images (*.png *.jpg *.jpeg *.svg *.webp *.bmp)"]
                    onAccepted: page.avatarValue = selectedFile
                }
            }
        }

        // -- Bottom row: "randomise all" + primary CTA -------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 14
            Item { Layout.fillWidth: true }
            NeonButton {
                text: "РАНДОМИЗИРОВАТЬ ВСЁ"
                ghost: true
                onClicked: {
                    page.randomizeProfile()
                    page.randomizeSkills()
                }
            }
            NeonButton {
                text: "ВЫБРАТЬ МЕНЕДЖЕРА  →"
                enabledLook: page.valid()
                enabled: page.valid()
                onClicked: {
                    game.applyManagerProfile(
                        page.nickValue.trim(),
                        page.firstNameValue.trim(),
                        page.lastNameValue.trim(),
                        page.genderValue,
                        page.countryValue,
                        page.birthDayValue,
                        page.birthMonthValue,
                        page.birthYearValue,
                        page.avatarValue,
                        page.skillValues
                    )
                    if (page.nextTarget === "create" || page.nextTarget === "choose") {
                        nav.go(page.nextTarget)
                    } else {
                        nav.back()
                    }
                }
            }
            Item { Layout.fillWidth: true }
        }
    }
}
