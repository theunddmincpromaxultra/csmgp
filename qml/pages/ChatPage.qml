// Разговор — внутренний мессенджер менеджера.
//
// В CS2 Manager «Разговор» — это место, где менеджер 1:1 общается с
// игроками основного состава, тренерским штабом и руководством клуба:
//   * игроки запрашивают изменения контракта, обсуждают форму, моральный
//     настрой, конфликты в команде;
//   * штаб (главный тренер, аналитик, психолог) рапортует о готовности к
//     ближайшему матчу;
//   * руководство ставит KPI на сезон и реагирует на репутацию.
//
// Технически — двухпанельный мессенджер: слева список диалогов с превью
// последнего сообщения и счётчиком непрочитанных, справа — лента
// сообщений выбранного собеседника. Данные локальные (ListModel), без
// бэкенда; реальная переписка появится, когда движок событий карьеры
// сможет генерировать сюжетные сообщения.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    // Индекс выбранного собеседника в списке диалогов.
    property int selectedIndex: 0
    // Бамп-счётчик, чтобы binding-и на ListModel.setProperty/count
    // принудительно перевычислялись (QML сам этого не делает).
    property int _refresh: 0
    readonly property var currentConv: (page._refresh,
        (selectedIndex >= 0 && selectedIndex < conversations.count)
            ? conversations.get(selectedIndex)
            : null)
    readonly property int unreadConvCount: {
        page._refresh
        var n = 0
        for (var i = 0; i < conversations.count; ++i) {
            if (conversations.get(i).unread > 0) n++
        }
        return n
    }

    // -- Источник данных --------------------------------------------------
    //
    // Список диалогов. Каждый диалог имеет:
    //   * name / role / accent — кто и какого «цеха» собеседник;
    //   * preview / lastDate — что показывать в списке;
    //   * unread — сколько непрочитанных сообщений висит;
    //   * messages — лента (ListModel из ListElement).
    //
    // ListElement не умеет хранить вложенные ListModel напрямую, поэтому
    // сообщения держим как массив объектов и подключаем к Repeater’у
    // справа.
    ListModel {
        id: conversations

        ListElement {
            name: "donk"
            role: "ИГРОК · RIFLER"
            accent: "#3fdcff"
            preview: "Хочу пересмотреть контракт, давай поговорим."
            lastDate: "Нед. 2 · понедельник"
            unread: 2
            messages: [
                ListElement {
                    fromMe: false
                    author: "donk"
                    text: "Привет, тренер! Есть минута?"
                    time: "Нед. 1 · ПТ 19:42"
                },
                ListElement {
                    fromMe: true
                    author: "Менеджер"
                    text: "Привет, конечно. Что хотел?"
                    time: "Нед. 1 · ПТ 19:43"
                },
                ListElement {
                    fromMe: false
                    author: "donk"
                    text: "Хочу пересмотреть контракт. Стабильно держу рейтинг 1.25+, пора апдейтить условия."
                    time: "Нед. 2 · ПН 11:08"
                },
                ListElement {
                    fromMe: false
                    author: "donk"
                    text: "Накину тебе план в Почте, как договоримся."
                    time: "Нед. 2 · ПН 11:09"
                }
            ]
        }

        ListElement {
            name: "B1ad3"
            role: "ГЛАВНЫЙ ТРЕНЕР"
            accent: "#ffb84a"
            preview: "Готовы к BLAST. Поправил тактику против NaVi."
            lastDate: "Нед. 1 · воскресенье"
            unread: 1
            messages: [
                ListElement {
                    fromMe: false
                    author: "B1ad3"
                    text: "Состав готов, синки прогнали по 6 раз. На Анубисе слабее всего против Tier-1, надо перекатывать."
                    time: "Нед. 1 · СБ 21:10"
                },
                ListElement {
                    fromMe: true
                    author: "Менеджер"
                    text: "Понял. Делаем фокус на других картах в первой группе."
                    time: "Нед. 1 · СБ 21:18"
                },
                ListElement {
                    fromMe: false
                    author: "B1ad3"
                    text: "Готовы к BLAST. Поправил тактику против NaVi — кидаю в общую папку перед игрой."
                    time: "Нед. 1 · ВС 09:30"
                }
            ]
        }

        ListElement {
            name: "stax"
            role: "АНАЛИТИК"
            accent: "#a071ff"
            preview: "Прислал отчёт по противнику. Слабые точки на B-плантах."
            lastDate: "Нед. 1 · пятница"
            unread: 0
            messages: [
                ListElement {
                    fromMe: false
                    author: "stax"
                    text: "Скинул разбор последних 10 матчей G2 на твоё устройство. По их раундам за CT на Мираже видна одна и та же раскатка через мид."
                    time: "Нед. 1 · ПТ 14:00"
                },
                ListElement {
                    fromMe: true
                    author: "Менеджер"
                    text: "Спасибо. Прокрутим с командой в утренней сессии."
                    time: "Нед. 1 · ПТ 14:11"
                }
            ]
        }

        ListElement {
            name: "Dr. Кравцов"
            role: "ПСИХОЛОГ"
            accent: "#73f59a"
            preview: "Поговорил с magixx, психологическая нагрузка в норме."
            lastDate: "Нед. 1 · четверг"
            unread: 0
            messages: [
                ListElement {
                    fromMe: false
                    author: "Dr. Кравцов"
                    text: "Поговорил с magixx после последнего проигрыша. Без выгорания, но советую один выходной день перед BLAST."
                    time: "Нед. 1 · ЧТ 17:45"
                },
                ListElement {
                    fromMe: true
                    author: "Менеджер"
                    text: "Принято. Ставлю в график выходной."
                    time: "Нед. 1 · ЧТ 17:51"
                }
            ]
        }

        ListElement {
            name: "Совет директоров"
            role: "РУКОВОДСТВО"
            accent: "#ff6da0"
            preview: "Цели на сезон: топ-8 на Major + чистая операционная прибыль."
            lastDate: "Нед. 1 · понедельник"
            unread: 0
            messages: [
                ListElement {
                    fromMe: false
                    author: "Совет"
                    text: "Доброе утро. Подтверждаем KPI на сезон 2026:\n  • Топ-8 на любом Major;\n  • Положительный операционный баланс;\n  • Минимум 1 финал в IEM/BLAST."
                    time: "Нед. 1 · ПН 10:00"
                },
                ListElement {
                    fromMe: true
                    author: "Менеджер"
                    text: "Принято. Подробный план по бюджету пришлю до конца недели."
                    time: "Нед. 1 · ПН 10:14"
                }
            ]
        }
    }

    // -- Хелперы ----------------------------------------------------------

    function markRead(idx) {
        if (idx < 0 || idx >= conversations.count) return
        if (conversations.get(idx).unread > 0) {
            conversations.setProperty(idx, "unread", 0)
            page._refresh++
        }
    }

    // Текст черновика и функция отправки. Сообщение сразу добавляется в
    // ленту выбранного диалога и помечается как «от меня».
    property string draft: ""
    function sendDraft() {
        if (page.draft.trim().length === 0) return
        if (page.currentConv === null) return
        // ListElement.messages — это вложенный ListModel; append работает
        // напрямую.
        page.currentConv.messages.append({
            fromMe: true,
            author: "Менеджер",
            text: page.draft.trim(),
            time: "Нед. " + (game.currentWeek || 1) + " · сейчас"
        })
        conversations.setProperty(page.selectedIndex, "preview", page.draft.trim())
        conversations.setProperty(page.selectedIndex, "lastDate", "Нед. " + (game.currentWeek || 1) + " · сейчас")
        page.draft = ""
        page._refresh++
    }

    // -- UI ---------------------------------------------------------------

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        // ===== Список диалогов =====
        ColumnLayout {
            Layout.preferredWidth: 320
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                spacing: 10
                Text {
                    text: "ДИАЛОГИ"
                    color: "#7aa8c8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }
                Text {
                    text: page.unreadConvCount + " новых"
                    color: "#3fdcff"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: (page._refresh, conversations.count) + " всего"
                    color: "#5d8aa8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }

            ListView {
                id: convList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: conversations
                spacing: 6
                currentIndex: page.selectedIndex

                delegate: HudCard {
                    width: convList.width
                    height: 78
                    interactive: true
                    border.color: ListView.isCurrentItem ? "#3fdcff" : Qt.rgba(0.18, 0.34, 0.5, 0.55)
                    color: ListView.isCurrentItem ? Qt.rgba(0.25, 0.7, 0.95, 0.16)
                                                  : Qt.rgba(0.04, 0.07, 0.11, 0.78)

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        // Аватар-плашка с инициалом.
                        Rectangle {
                            Layout.preferredWidth: 38
                            Layout.preferredHeight: 38
                            radius: 19
                            color: Qt.rgba(0.04, 0.07, 0.11, 0.8)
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
                                    font.weight: model.unread > 0 ? Font.Black : Font.Bold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                // Счётчик непрочитанных.
                                Rectangle {
                                    visible: model.unread > 0
                                    Layout.preferredHeight: 16
                                    Layout.preferredWidth: unreadText.implicitWidth + 12
                                    radius: 8
                                    color: model.accent
                                    Text {
                                        id: unreadText
                                        anchors.centerIn: parent
                                        text: model.unread
                                        color: "#0a1828"
                                        font.pixelSize: 10
                                        font.weight: Font.Black
                                    }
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
                                text: model.preview
                                color: model.unread > 0 ? "#cfe5f5" : "#a5c8e0"
                                font.pixelSize: 11
                                font.weight: model.unread > 0 ? Font.Bold : Font.Medium
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            page.selectedIndex = index
                            page.markRead(index)
                        }
                    }
                }

                // Пустое состояние.
                Text {
                    visible: (page._refresh, conversations.count) === 0
                    anchors.centerIn: parent
                    text: "Нет активных диалогов."
                    color: "#5d8aa8"
                    font.pixelSize: 13
                }
            }
        }

        // Вертикальный разделитель.
        Rectangle {
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            color: Qt.rgba(0.3, 0.55, 0.8, 0.25)
        }

        // ===== Лента сообщений + ввод =====
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            visible: page.currentConv !== null

            // Шапка диалога: имя + роль + последняя активность.
            RowLayout {
                spacing: 12
                Layout.fillWidth: true

                Rectangle {
                    Layout.preferredWidth: 46
                    Layout.preferredHeight: 46
                    radius: 23
                    color: Qt.rgba(0.04, 0.07, 0.11, 0.8)
                    border.color: page.currentConv ? page.currentConv.accent : "#3fdcff"
                    border.width: 1.5
                    Text {
                        anchors.centerIn: parent
                        text: page.currentConv ? (page.currentConv.name || "?").charAt(0) : ""
                        color: page.currentConv ? page.currentConv.accent : "#3fdcff"
                        font.pixelSize: 20
                        font.weight: Font.Black
                    }
                }

                ColumnLayout {
                    spacing: 1
                    Layout.fillWidth: true
                    Text {
                        text: page.currentConv ? page.currentConv.name : ""
                        color: "#f5fbff"
                        font.pixelSize: 18
                        font.weight: Font.Black
                    }
                    Text {
                        text: page.currentConv ? page.currentConv.role : ""
                        color: page.currentConv ? page.currentConv.accent : "#5d8aa8"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        font.letterSpacing: 1.6
                    }
                }

                Text {
                    text: page.currentConv ? page.currentConv.lastDate : ""
                    color: "#5d8aa8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(0.3, 0.55, 0.8, 0.25) }

            // Лента сообщений: скроллируемый Flickable + ColumnLayout
            // с Repeater по вложенному ListModel диалога.
            Flickable {
                id: thread
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: threadColumn.implicitHeight + 16
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: threadColumn
                    width: thread.width
                    spacing: 10

                    Repeater {
                        model: page.currentConv ? page.currentConv.messages : null
                        delegate: RowLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            // Сообщения «от меня» прижимаем к правому краю,
                            // от собеседника — к левому, как в нормальных
                            // мессенджерах.
                            Item {
                                Layout.fillWidth: true
                                visible: model.fromMe
                            }
                            HudCard {
                                Layout.preferredWidth: Math.min(thread.width * 0.7, bubbleText.implicitWidth + 28)
                                Layout.preferredHeight: bubbleCol.implicitHeight + 16
                                color: model.fromMe ? Qt.rgba(0.25, 0.7, 0.95, 0.18)
                                                    : Qt.rgba(0.04, 0.07, 0.11, 0.78)
                                border.color: model.fromMe ? "#3fdcff"
                                                           : Qt.rgba(0.18, 0.34, 0.5, 0.55)

                                ColumnLayout {
                                    id: bubbleCol
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 4
                                    Text {
                                        text: model.author
                                        color: model.fromMe ? "#3fdcff" : "#a071ff"
                                        font.pixelSize: 10
                                        font.weight: Font.Black
                                        font.letterSpacing: 1.4
                                    }
                                    Text {
                                        id: bubbleText
                                        text: model.text
                                        color: "#e8f4ff"
                                        font.pixelSize: 13
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: model.time
                                        color: "#5d8aa8"
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }
                            }
                            Item {
                                Layout.fillWidth: true
                                visible: !model.fromMe
                            }
                        }
                    }
                }
            }

            // ----- Поле ввода и кнопка отправки -----
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    radius: 8
                    color: Qt.rgba(0.04, 0.07, 0.11, 0.78)
                    border.color: replyInput.activeFocus ? "#3fdcff"
                                                         : Qt.rgba(0.18, 0.34, 0.5, 0.55)
                    border.width: 1

                    TextInput {
                        id: replyInput
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        verticalAlignment: TextInput.AlignVCenter
                        color: "#f5fbff"
                        font.pixelSize: 13
                        clip: true
                        text: page.draft
                        onTextChanged: page.draft = text
                        Keys.onReturnPressed: page.sendDraft()
                        Keys.onEnterPressed: page.sendDraft()

                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Напиши сообщение…"
                            color: "#5d8aa8"
                            font.pixelSize: 13
                            visible: replyInput.text.length === 0 && !replyInput.activeFocus
                        }
                    }
                }

                NeonButton {
                    text: "ОТПРАВИТЬ"
                    Layout.preferredHeight: 44
                    onClicked: page.sendDraft()
                }
            }
        }

        // Пустое состояние, когда в списке нет ни одного диалога.
        ColumnLayout {
            visible: page.currentConv === null
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            Item { Layout.fillHeight: true }
            Text {
                text: "Выбери диалог в списке слева."
                color: "#5d8aa8"
                font.pixelSize: 14
                Layout.alignment: Qt.AlignHCenter
            }
            Item { Layout.fillHeight: true }
        }
    }
}
