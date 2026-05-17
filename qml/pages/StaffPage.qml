// Штат — тренерский и операционный персонал клуба.
//
// «Штат» — это всё, что не игроки основного состава: главный тренер,
// ассистент, аналитик, психолог, физтерапевт, скаут, бухгалтер. Каждый
// сотрудник имеет роль, зарплату, специализацию и набор атрибутов
// (например, у тренера — тактика/мотивация/наблюдательность, у
// аналитика — обработка демок/распознавание паттернов).
//
// На этой странице менеджер видит:
//   * слева — список текущего штата с цветной плашкой роли и зарплатой;
//   * справа — карточку выбранного сотрудника со всеми атрибутами и
//     кнопками действий (продлить контракт, уволить).
//
// Найм новых сотрудников ведётся через отдельный «рынок» (плейсхолдер).
// Данные локальные (ListModel), без бэкенда — это база, поверх которой
// будет натянут реальный движок штата.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    property int selectedIndex: 0
    property int _refresh: 0

    readonly property var currentStaff: (page._refresh,
        (selectedIndex >= 0 && selectedIndex < staffRoster.count)
            ? staffRoster.get(selectedIndex)
            : null)
    readonly property int totalSalary: {
        page._refresh
        var s = 0
        for (var i = 0; i < staffRoster.count; ++i) {
            s += staffRoster.get(i).salary
        }
        return s
    }

    // -- Источник данных --------------------------------------------------
    //
    // Каждый сотрудник: имя, роль, цветовой акцент роли, зарплата,
    // длительность контракта, био, плюс 4 атрибута (stat1..stat4).
    // Названия атрибутов лежат на сотруднике (statLbl1..statLbl4), чтобы
    // у каждой роли были свои специфичные метрики.
    ListModel {
        id: staffRoster

        ListElement {
            name: "B1ad3"
            fullName: "Андрей Городенский"
            role: "ГЛАВНЫЙ ТРЕНЕР"
            accent: "#ffb84a"
            salary: 18000
            contract: "до конца сезона 2026"
            bio: "Опытный наставник Tier-1 уровня. Известен жёсткой работой над тактикой и контролем игровой дисциплины."
            statLbl1: "ТАКТИКА"
            stat1: 92
            statLbl2: "МОТИВАЦИЯ"
            stat2: 88
            statLbl3: "НАБЛЮД."
            stat3: 84
            statLbl4: "АВТОРИТЕТ"
            stat4: 90
        }
        ListElement {
            name: "starix"
            fullName: "Сергей Ищук"
            role: "АССИСТЕНТ"
            accent: "#ffb84a"
            salary: 9500
            contract: "1 сезон"
            bio: "Бывший про-игрок, теперь работает с молодыми ауперами и помогает с разбором CT-сторон карт."
            statLbl1: "ИГР. КОНТЕКСТ"
            stat1: 86
            statLbl2: "AWP-РАБОТА"
            stat2: 91
            statLbl3: "ВОСПИТАНИЕ"
            stat3: 78
            statLbl4: "ИНДИВ."
            stat4: 82
        }
        ListElement {
            name: "stax"
            fullName: "Алексей Дмитриев"
            role: "АНАЛИТИК"
            accent: "#a071ff"
            salary: 7800
            contract: "1 сезон"
            bio: "Готовит брифы по соперникам, проводит постматчевые разборы, ведёт базу демок и тепловых карт."
            statLbl1: "РАЗБОР ДЕМОК"
            stat1: 93
            statLbl2: "ПАТТЕРНЫ"
            stat2: 89
            statLbl3: "ОТЧЁТЫ"
            stat3: 84
            statLbl4: "СТАТИСТИКА"
            stat4: 95
        }
        ListElement {
            name: "Dr. Кравцов"
            fullName: "Олег Кравцов"
            role: "ПСИХОЛОГ"
            accent: "#73f59a"
            salary: 6500
            contract: "1 сезон"
            bio: "Лицензированный спортивный психолог. Работает с моральным состоянием игроков и тильтом."
            statLbl1: "СНИЖЕНИЕ ТИЛТА"
            stat1: 88
            statLbl2: "МОТИВАЦИЯ"
            stat2: 84
            statLbl3: "СПЛОЧЁННОСТЬ"
            stat3: 82
            statLbl4: "ВЫГОРАНИЕ"
            stat4: 86
        }
        ListElement {
            name: "Елена Т."
            fullName: "Елена Терехова"
            role: "ФИЗТЕРАПЕВТ"
            accent: "#3fdcff"
            salary: 5800
            contract: "1 сезон"
            bio: "Контролирует осанку игроков, режим тренировок, восстановление после длинных буткемпов."
            statLbl1: "ВОССТАНОВЛ."
            stat1: 90
            statLbl2: "ПРОФИЛАКТИКА"
            stat2: 87
            statLbl3: "СОН"
            stat3: 84
            statLbl4: "ПИТАНИЕ"
            stat4: 79
        }
        ListElement {
            name: "Артём К."
            fullName: "Артём Кузнецов"
            role: "СКАУТ"
            accent: "#ff6da0"
            salary: 5200
            contract: "1 сезон"
            bio: "Отвечает за поиск молодых игроков в СНГ и Восточной Европе, ведёт базу талантов."
            statLbl1: "СНГ-ТАЛАНТЫ"
            stat1: 92
            statLbl2: "ЕВРОПА"
            stat2: 78
            statLbl3: "СЕТЕВКА"
            stat3: 85
            statLbl4: "ОЦЕНКА"
            stat4: 81
        }
        ListElement {
            name: "Анна С."
            fullName: "Анна Соловьёва"
            role: "ФИНДИРЕКТОР"
            accent: "#f1d05b"
            salary: 9000
            contract: "до конца сезона 2026"
            bio: "Управляет бюджетом клуба, согласует контракты, ведёт переговоры со спонсорами и налоговой."
            statLbl1: "БЮДЖЕТ"
            stat1: 93
            statLbl2: "СПОНСОРЫ"
            stat2: 88
            statLbl3: "ПЕРЕГОВОРЫ"
            stat3: 85
            statLbl4: "ОТЧЁТНОСТЬ"
            stat4: 95
        }
    }

    // -- Хелперы ----------------------------------------------------------

    function dismiss(idx) {
        if (idx < 0 || idx >= staffRoster.count) return
        const name = staffRoster.get(idx).name
        const refund = Math.floor(staffRoster.get(idx).salary * 0.5)
        staffRoster.remove(idx)
        if (page.selectedIndex >= staffRoster.count) {
            page.selectedIndex = staffRoster.count - 1
        }
        page._refresh++
        toast.show("Уволен: " + name + " (компенсация $" + refund.toLocaleString(Qt.locale("en_US"), "f", 0) + ")")
    }

    function extend(idx) {
        if (idx < 0 || idx >= staffRoster.count) return
        const cost = staffRoster.get(idx).salary * 4
        staffRoster.setProperty(idx, "contract", "продлён на 1 сезон")
        page._refresh++
        toast.show("Контракт продлён · аванс $" + cost.toLocaleString(Qt.locale("en_US"), "f", 0))
    }

    // Лёгкий тост-уведомитель, чтобы действия имели обратную связь, не
    // дёргая глобальный game.toast (он сейчас завязан на матч-движок).
    Rectangle {
        id: toast
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        radius: 8
        color: Qt.rgba(0.04, 0.07, 0.11, 0.92)
        border.color: "#3fdcff"
        border.width: 1
        opacity: 0
        height: toastText.implicitHeight + 16
        width: toastText.implicitWidth + 32
        property string textVal: ""
        function show(t) {
            toast.textVal = t
            toast.opacity = 1
            hideTimer.restart()
        }
        Text {
            id: toastText
            anchors.centerIn: parent
            text: toast.textVal
            color: "#e8f4ff"
            font.pixelSize: 13
        }
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Timer {
            id: hideTimer
            interval: 2400
            onTriggered: toast.opacity = 0
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        // ===== Список сотрудников =====
        ColumnLayout {
            Layout.preferredWidth: 320
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                spacing: 10
                Text {
                    text: "ШТАТ"
                    color: "#7aa8c8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }
                Text {
                    text: "$" + page.totalSalary.toLocaleString(Qt.locale("en_US"), "f", 0) + " / нед."
                    color: "#ffb84a"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: (page._refresh, staffRoster.count) + " чел."
                    color: "#5d8aa8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }

            ListView {
                id: staffList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: staffRoster
                spacing: 6
                currentIndex: page.selectedIndex

                delegate: HudCard {
                    width: staffList.width
                    height: 78
                    interactive: true
                    border.color: ListView.isCurrentItem ? "#3fdcff" : Qt.rgba(0.18, 0.34, 0.5, 0.55)
                    color: ListView.isCurrentItem ? Qt.rgba(0.25, 0.7, 0.95, 0.16)
                                                  : Qt.rgba(0.04, 0.07, 0.11, 0.78)

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 38
                            Layout.preferredHeight: 38
                            radius: 8
                            color: Qt.rgba(0.04, 0.07, 0.11, 0.85)
                            border.color: model.accent
                            border.width: 1.5
                            Text {
                                anchors.centerIn: parent
                                text: (model.name || "?").charAt(0)
                                color: model.accent
                                font.pixelSize: 16
                                font.weight: Font.Black
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            RowLayout {
                                spacing: 6
                                Layout.fillWidth: true
                                Text {
                                    text: model.name
                                    color: "#f5fbff"
                                    font.pixelSize: 13
                                    font.weight: Font.Black
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: "$" + model.salary.toLocaleString(Qt.locale("en_US"), "f", 0)
                                    color: "#ffb84a"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                }
                            }
                            Text {
                                text: model.role
                                color: model.accent
                                font.pixelSize: 9
                                font.weight: Font.Bold
                                font.letterSpacing: 1.4
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: model.contract
                                color: "#a5c8e0"
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: page.selectedIndex = index
                    }
                }

                Text {
                    visible: (page._refresh, staffRoster.count) === 0
                    anchors.centerIn: parent
                    text: "Штаб пуст. Найми кого-нибудь!"
                    color: "#5d8aa8"
                    font.pixelSize: 13
                }
            }

            // Плейсхолдер «Нанять» — пока заглушка с тостом, чтобы UI
            // не выглядел незавершённым.
            NeonButton {
                text: "+ НАНЯТЬ"
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                ghost: true
                onClicked: toast.show("Рынок персонала появится в следующем апдейте")
            }
        }

        // Вертикальный разделитель.
        Rectangle {
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            color: Qt.rgba(0.3, 0.55, 0.8, 0.25)
        }

        // ===== Карточка сотрудника =====
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14
            visible: page.currentStaff !== null

            // Шапка: роль (плашка) + имя + контракт.
            RowLayout {
                spacing: 14
                Layout.fillWidth: true

                Rectangle {
                    Layout.preferredWidth: 62
                    Layout.preferredHeight: 62
                    radius: 12
                    color: Qt.rgba(0.04, 0.07, 0.11, 0.85)
                    border.color: page.currentStaff ? page.currentStaff.accent : "#3fdcff"
                    border.width: 1.5
                    Text {
                        anchors.centerIn: parent
                        text: page.currentStaff ? (page.currentStaff.name || "?").charAt(0) : ""
                        color: page.currentStaff ? page.currentStaff.accent : "#3fdcff"
                        font.pixelSize: 28
                        font.weight: Font.Black
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Rectangle {
                        Layout.preferredHeight: 18
                        Layout.preferredWidth: roleTag.implicitWidth + 14
                        radius: 4
                        color: Qt.rgba(0.04, 0.07, 0.11, 0.6)
                        border.color: page.currentStaff ? page.currentStaff.accent : "#3fdcff"
                        border.width: 1
                        Text {
                            id: roleTag
                            anchors.centerIn: parent
                            text: page.currentStaff ? page.currentStaff.role : ""
                            color: page.currentStaff ? page.currentStaff.accent : "#3fdcff"
                            font.pixelSize: 9
                            font.weight: Font.Bold
                            font.letterSpacing: 1.4
                        }
                    }
                    Text {
                        text: page.currentStaff ? page.currentStaff.fullName : ""
                        color: "#f5fbff"
                        font.pixelSize: 22
                        font.weight: Font.Black
                    }
                    Text {
                        text: page.currentStaff
                              ? ("Контракт: " + page.currentStaff.contract
                                 + "   ·   Зарплата: $"
                                 + page.currentStaff.salary.toLocaleString(Qt.locale("en_US"), "f", 0)
                                 + " / нед.")
                              : ""
                        color: "#a5c8e0"
                        font.pixelSize: 12
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(0.3, 0.55, 0.8, 0.25) }

            Text {
                text: page.currentStaff ? page.currentStaff.bio : ""
                color: "#cfe5f5"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Text {
                text: "АТРИБУТЫ"
                color: "#7aa8c8"
                font.pixelSize: 10
                font.weight: Font.Bold
                font.letterSpacing: 2.4
            }

            // Грид атрибутов: 4 значения с прогресс-баром каждого.
            GridLayout {
                columns: 2
                columnSpacing: 18
                rowSpacing: 12
                Layout.fillWidth: true
                Repeater {
                    model: page.currentStaff ? [
                        { label: page.currentStaff.statLbl1, value: page.currentStaff.stat1 },
                        { label: page.currentStaff.statLbl2, value: page.currentStaff.stat2 },
                        { label: page.currentStaff.statLbl3, value: page.currentStaff.stat3 },
                        { label: page.currentStaff.statLbl4, value: page.currentStaff.stat4 }
                    ] : []
                    ColumnLayout {
                        spacing: 4
                        Layout.fillWidth: true
                        RowLayout {
                            spacing: 8
                            Layout.fillWidth: true
                            Text {
                                text: modelData.label
                                color: "#a5c8e0"
                                font.pixelSize: 11
                                font.weight: Font.Bold
                                font.letterSpacing: 1.2
                                Layout.fillWidth: true
                            }
                            Text {
                                text: modelData.value
                                color: modelData.value >= 85 ? "#73f59a"
                                     : modelData.value >= 70 ? "#3fdcff"
                                     : modelData.value >= 55 ? "#ffb84a"
                                                             : "#ff6da0"
                                font.pixelSize: 13
                                font.weight: Font.Black
                            }
                        }
                        // Прогресс-бар.
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 6
                            radius: 3
                            color: Qt.rgba(0.18, 0.34, 0.5, 0.35)
                            Rectangle {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: parent.width * Math.max(0, Math.min(100, modelData.value)) / 100
                                radius: 3
                                color: modelData.value >= 85 ? "#73f59a"
                                     : modelData.value >= 70 ? "#3fdcff"
                                     : modelData.value >= 55 ? "#ffb84a"
                                                             : "#ff6da0"
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            // Контекстные действия по сотруднику.
            RowLayout {
                spacing: 8
                Layout.fillWidth: true
                NeonButton {
                    text: "ПРОДЛИТЬ КОНТРАКТ"
                    ghost: true
                    onClicked: page.extend(page.selectedIndex)
                }
                NeonButton {
                    text: "УВОЛИТЬ"
                    danger: true
                    onClicked: page.dismiss(page.selectedIndex)
                }
                Item { Layout.fillWidth: true }
            }
        }

        // Пустое состояние.
        ColumnLayout {
            visible: page.currentStaff === null
            Layout.fillWidth: true
            Layout.fillHeight: true
            Item { Layout.fillHeight: true }
            Text {
                text: "Выбери сотрудника в списке слева."
                color: "#5d8aa8"
                font.pixelSize: 14
                Layout.alignment: Qt.AlignHCenter
            }
            Item { Layout.fillHeight: true }
        }
    }
}
