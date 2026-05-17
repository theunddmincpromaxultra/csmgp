// Почта — входящая корреспонденция менеджера.
//
// В контексте CS2 Manager это «почтовый ящик» команды: сюда падают письма
// от спонсоров (предложения о контрактах), от организаторов турниров
// (приглашения на BLAST/IEM/ESL/Major-квалы), агентов с предложениями по
// игрокам, федерации, бухгалтерии и системные уведомления (итоги недели,
// бюджет, репутация).
//
// Реализовано как обычный двухпанельный почтовый клиент:
//   * слева — список писем (отправитель, тема, дата, метка «непрочитано»);
//   * справа — тело выбранного письма + кнопки «Принять / Отклонить /
//     В архив», когда у письма есть смысловое действие.
//
// Данные — локальный ListModel: ничего не уходит на бэкенд, но письма
// сохраняют состояние «прочитано» в рамках сессии. Это удобный
// плейсхолдер до перехода на полноценный движок событий в карьере.

import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../components"

Item {
    id: page
    property var nav

    // Индекс выбранного письма в списке (-1 = ничего не выбрано).
    property int selectedIndex: 0
    // _refresh — бамп-счётчик, который перезапускает биндинги, зависящие от
    // содержимого ListModel (count + setProperty), так как QML не делает это
    // автоматически.
    property int _refresh: 0
    readonly property var currentLetter: (page._refresh, (selectedIndex >= 0 && selectedIndex < inbox.count) ? inbox.get(selectedIndex) : null)
    readonly property int unreadCount: {
        page._refresh
        var n = 0
        for (var i = 0; i < inbox.count; ++i) {
            if (inbox.get(i).unread) n++
        }
        return n
    }

    ListModel {
        id: inbox

        ListElement {
            sender: "Predator Gaming"
            senderTag: "СПОНСОР"
            accent: "#3fdcff"
            subject: "Контракт на брендирование джерси"
            preview: "Готовы выложить $250,000 за сезонное размещение логотипа на основной форме команды..."
            body: "Здравствуйте!\n\nКомпания Predator Gaming заинтересована в долгосрочном сотрудничестве с вашей организацией. Мы готовы предложить:\n\n• $250,000 за основное размещение логотипа на джерси (сезон 2026)\n• Поставку игровой периферии для всего основного состава\n• Совместные стримы и контент с игроками (минимум 4 в месяц)\n\nКонтракт стандартный, без эксклюзивных требований. Ждём вашего ответа в течение 7 дней.\n\nС уважением,\nЯн Бовка, BD Director, Predator Gaming"
            date: "Нед. 1 · понедельник"
            unread: true
            kind: "offer"
        }
        ListElement {
            sender: "BLAST Premier"
            senderTag: "ТУРНИР"
            accent: "#ffb84a"
            subject: "Приглашение на Spring Groups 2026"
            preview: "Ваша команда квалифицировалась в групповую стадию BLAST Premier Spring 2026..."
            body: "Команда вашего менеджера соответствует требованиям BLAST Premier Spring Groups 2026. Мы рады пригласить вас в группу A.\n\nДаты: 12–17 марта 2026, Копенгаген.\nПризовой фонд: $425,000.\nФормат: BO3 double-elimination.\n\nПодтвердите участие до конца игровой недели — иначе слот уйдёт в резерв.\n\nДжек Куйперс\nBLAST Tournament Ops"
            date: "Нед. 1 · вторник"
            unread: true
            kind: "tournament"
        }
        ListElement {
            sender: "Агент m1ks"
            senderTag: "АГЕНТ"
            accent: "#a071ff"
            subject: "Игрок свободен для подписания"
            preview: "Мой клиент готов рассмотреть ваше предложение. Текущая цена — $180,000..."
            body: "Привет!\n\nМой клиент m1ks (RUS, 21, AWPer, рейтинг 1.18) только что вышел из контракта с прошлой организацией. У него есть интерес именно к вашему проекту — нравится стиль менеджмента и стратегия команды.\n\nЦена подписания: $180,000.\nЗарплата: $12,000 / нед.\n\nПредложение действует 3 игровые недели. После — открываем рынок для всех.\n\n— Аркадий, Esports Agency"
            date: "Нед. 1 · среда"
            unread: true
            kind: "agent"
        }
        ListElement {
            sender: "Финансовый отдел"
            senderTag: "СИСТЕМА"
            accent: "#73f59a"
            subject: "Итоги недели · ведомость зарплат"
            preview: "Зарплатная ведомость за неделю сформирована. Общий фонд: $48,500..."
            body: "Сводка по финансам команды за прошедшую неделю:\n\n• Зарплатный фонд игроков:   $32,500\n• Зарплатный фонд штаба:    $11,000\n• Аренда базы команды:       $5,000\n\nИтого расходы:                $48,500\nПризовые за прошлые матчи:    $0\nСпонсорские поступления:      $0\n\nЧистый отток:                 −$48,500\n\nЕжемесячный отчёт будет подготовлен по завершении 4-й недели сезона."
            date: "Нед. 1 · пятница"
            unread: false
            kind: "system"
        }
        ListElement {
            sender: "Counter-Strike Federation"
            senderTag: "ФЕДЕРАЦИЯ"
            accent: "#ff6da0"
            subject: "Регистрация на сезон 2026 подтверждена"
            preview: "Ваша команда внесена в реестр CSF на сезон 2026/27. Спортивный лицензионный номер..."
            body: "Уважаемый менеджер!\n\nCounter-Strike Federation подтверждает регистрацию вашей команды на сезон 2026/27.\n\nЛицензионный номер: CSF-2026-0712\nСтатус:               Активный\nКатегория:            Tier 2 (с правом квалификации в Tier 1)\n\nВ течение сезона команда обязана:\n  1. Раскрывать состав не позднее, чем за 14 дней до турнира.\n  2. Проходить медицинские осмотры игроков каждые 3 месяца.\n  3. Соблюдать антидопинговый регламент CSF.\n\nУспехов в сезоне!"
            date: "Нед. 1 · суббота"
            unread: false
            kind: "info"
        }
        ListElement {
            sender: "donk"
            senderTag: "ИГРОК"
            accent: "#3fdcff"
            subject: "Запрос на разговор по контракту"
            preview: "Хочу обсудить условия контракта — последние пару месяцев показатели сильно выросли..."
            body: "Привет, тренер!\n\nХотел бы обсудить мой текущий контракт. За последние месяцы я стабильно держу рейтинг 1.25+, и думаю, что условия пора пересмотреть. Не хочу торговаться публично — давай решим внутри команды.\n\nПредложение от меня:\n  • Зарплата: +$3,000 / нед.\n  • Длительность: ещё 1 сезон сверху.\n  • Бонус за топ-4 на Major: $15,000.\n\nЖду тебя в разделе «РАЗГОВОР».\n\n— donk"
            date: "Нед. 2 · понедельник"
            unread: true
            kind: "player"
        }
    }

    function markRead(idx) {
        if (idx < 0 || idx >= inbox.count) return
        if (inbox.get(idx).unread) {
            inbox.setProperty(idx, "unread", false)
            page._refresh++
        }
    }

    function archive(idx) {
        if (idx < 0 || idx >= inbox.count) return
        inbox.remove(idx)
        if (page.selectedIndex >= inbox.count) {
            page.selectedIndex = inbox.count - 1
        }
        page._refresh++
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 18

        // -- Список писем -----------------------------------------------------
        ColumnLayout {
            Layout.preferredWidth: 320
            Layout.fillHeight: true
            spacing: 10

            RowLayout {
                spacing: 10
                Text {
                    text: "ВХОДЯЩИЕ"
                    color: "#7aa8c8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                }
                Text {
                    text: page.unreadCount + " новых"
                    color: "#3fdcff"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: (page._refresh, inbox.count) + " всего"
                    color: "#5d8aa8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }

            ListView {
                id: mailList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: inbox
                spacing: 6
                currentIndex: page.selectedIndex

                delegate: HudCard {
                    width: mailList.width
                    height: 78
                    interactive: true
                    border.color: ListView.isCurrentItem ? "#3fdcff" : Qt.rgba(0.18, 0.34, 0.5, 0.55)
                    color: ListView.isCurrentItem ? Qt.rgba(0.25, 0.7, 0.95, 0.16)
                                                  : Qt.rgba(0.04, 0.07, 0.11, 0.78)

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 10

                        // Точка непрочитанного.
                        Rectangle {
                            Layout.preferredWidth: 8
                            Layout.preferredHeight: 8
                            radius: 4
                            color: model.unread ? model.accent : "transparent"
                            border.color: model.unread ? model.accent : Qt.rgba(0.4, 0.5, 0.6, 0.4)
                            border.width: 1
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            RowLayout {
                                spacing: 6
                                Layout.fillWidth: true
                                Text {
                                    text: model.sender
                                    color: "#f5fbff"
                                    font.pixelSize: 13
                                    font.weight: model.unread ? Font.Black : Font.Bold
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    Layout.preferredHeight: 16
                                    Layout.preferredWidth: tagText.implicitWidth + 10
                                    radius: 3
                                    color: Qt.rgba(0.04, 0.07, 0.11, 0.6)
                                    border.color: model.accent
                                    border.width: 1
                                    Text {
                                        id: tagText
                                        anchors.centerIn: parent
                                        text: model.senderTag
                                        color: model.accent
                                        font.pixelSize: 8
                                        font.weight: Font.Bold
                                        font.letterSpacing: 1.2
                                    }
                                }
                            }
                            Text {
                                text: model.subject
                                color: model.unread ? "#cfe5f5" : "#a5c8e0"
                                font.pixelSize: 12
                                font.weight: model.unread ? Font.Bold : Font.Medium
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: model.date
                                color: "#5d8aa8"
                                font.pixelSize: 10
                                font.weight: Font.Bold
                                font.letterSpacing: 0.6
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
                    visible: (page._refresh, inbox.count) === 0
                    anchors.centerIn: parent
                    text: "Почтовый ящик пуст."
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

        // -- Тело письма ------------------------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            visible: page.currentLetter !== null

            RowLayout {
                spacing: 10
                Layout.fillWidth: true
                Text {
                    text: page.currentLetter ? page.currentLetter.senderTag : ""
                    color: page.currentLetter ? page.currentLetter.accent : "#5d8aa8"
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 2.4
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: page.currentLetter ? page.currentLetter.date : ""
                    color: "#5d8aa8"
                    font.pixelSize: 11
                    font.weight: Font.Bold
                }
            }

            Text {
                text: page.currentLetter ? page.currentLetter.subject : ""
                color: "#f5fbff"
                font.pixelSize: 22
                font.weight: Font.Black
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Text {
                text: page.currentLetter ? ("От: " + page.currentLetter.sender) : ""
                color: "#a5c8e0"
                font.pixelSize: 12
                font.weight: Font.Bold
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Qt.rgba(0.3, 0.55, 0.8, 0.25) }

            // Тело письма в скролле, чтобы длинные письма не ломали лэйаут.
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: bodyText.implicitHeight + 8

                Text {
                    id: bodyText
                    width: parent.width
                    text: page.currentLetter ? page.currentLetter.body : ""
                    color: "#e8f4ff"
                    font.family: "Inter, Segoe UI, sans-serif"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                    lineHeight: 1.35
                }
            }

            // Кнопки действий зависят от типа письма.
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                NeonButton {
                    visible: page.currentLetter
                             && (page.currentLetter.kind === "offer"
                                 || page.currentLetter.kind === "tournament"
                                 || page.currentLetter.kind === "agent")
                    text: page.currentLetter && page.currentLetter.kind === "tournament"
                          ? "ПРИНЯТЬ УЧАСТИЕ"
                          : page.currentLetter && page.currentLetter.kind === "agent"
                            ? "СВЯЗАТЬСЯ"
                            : "ПРИНЯТЬ"
                    onClicked: {
                        if (!page.currentLetter) return
                        var k = page.currentLetter.kind
                        var msg = "Письмо обработано"
                        if (k === "offer")           msg = "Контракт со спонсором подписан"
                        else if (k === "tournament") msg = "Слот на турнире подтверждён"
                        else if (k === "agent")      msg = "Запрос отправлен агенту"
                        if (typeof game !== "undefined" && game.toast) game.toast(msg)
                    }
                }
                NeonButton {
                    visible: page.currentLetter
                             && (page.currentLetter.kind === "offer"
                                 || page.currentLetter.kind === "tournament"
                                 || page.currentLetter.kind === "agent"
                                 || page.currentLetter.kind === "player")
                    text: "ОТКЛОНИТЬ"
                    ghost: true
                    onClicked: {
                        if (typeof game !== "undefined" && game.toast) game.toast("Письмо отклонено")
                    }
                }
                NeonButton {
                    visible: page.currentLetter && page.currentLetter.kind === "player"
                    text: "ОТВЕТИТЬ В ЧАТЕ"
                    onClicked: {
                        if (typeof game !== "undefined" && game.toast) game.toast("Открой раздел «РАЗГОВОР»")
                    }
                }
                Item { Layout.fillWidth: true }
                NeonButton {
                    text: "В АРХИВ"
                    ghost: true
                    onClicked: page.archive(page.selectedIndex)
                }
            }
        }

        // Сообщение, когда инбокс пуст (после архивации всего).
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: page.currentLetter === null
            Item { Layout.fillHeight: true }
            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                text: "Почтовый ящик пуст. Новые письма появятся по ходу сезона."
                color: "#5d8aa8"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
            Item { Layout.fillHeight: true }
        }
    }
}
