// Entry point for CS2 Manager.
//
// Wires up:
//   * QGuiApplication for the Qt Quick event loop
//   * The QuickControls2 "Basic" style (consistent look across platforms)
//   * The C++-side controllers (GameController, models) exposed to QML as
//     context properties so the QML scene can call into them directly
//   * Loads the root QML scene from the qrc resource bundle
//
// We deliberately keep main.cpp tiny: every concrete piece of game state and
// logic lives in GameController and the model classes. This file is purely
// glue.
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QIcon>
#include <QFont>

#include "GameController.h"
#include "TeamModel.h"
#include "SaveSlotModel.h"
#include "RosterModel.h"
#include "FreeAgentsModel.h"

int main(int argc, char *argv[])
{
    // Identification used by QSettings (so save files live in a predictable
    // per-user location) and the window title.
    QGuiApplication::setOrganizationName("Quensid");
    QGuiApplication::setApplicationName("CS2Manager");
    QGuiApplication::setApplicationDisplayName("CS2 Manager");
    QGuiApplication::setApplicationVersion("0.2.0");

    QGuiApplication app(argc, argv);

    // Use the bundled CS2 Manager crest as the runtime icon. On Windows the
    // .exe icon is supplied by app.rc + app_icon.ico, but at runtime Qt also
    // needs an explicit QIcon for the window / taskbar / Alt-Tab list, so we
    // load the bundled PNG here. Falls back silently if not present.
    QIcon appIcon(QStringLiteral(":/cs2/icons/app_icon.png"));
    if (!appIcon.isNull()) {
        app.setWindowIcon(appIcon);
    }

    // Use the cross-platform "Basic" style — we do all the visual styling
    // ourselves in QML so we want a neutral baseline.
    QQuickStyle::setStyle("Basic");

    QFont base = app.font();
    base.setHintingPreference(QFont::PreferFullHinting);
    base.setStyleStrategy(QFont::PreferAntialias);
    app.setFont(base);

    // The single source of truth for game state. Owns all models internally.
    GameController controller;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("game", &controller);
    engine.rootContext()->setContextProperty("teams", controller.teamModel());
    engine.rootContext()->setContextProperty("saveSlots", controller.saveSlotModel());
    engine.rootContext()->setContextProperty("roster", controller.rosterModel());
    engine.rootContext()->setContextProperty("freeAgents", controller.freeAgentsModel());

    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));
    if (engine.rootObjects().isEmpty()) {
        return -1;
    }
    return app.exec();
}
