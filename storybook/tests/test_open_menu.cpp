// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// The width of a menu that a story draws in its place. The storybook loads a story asynchronously, but a render
// loads it in one step, so render_stories.py cannot find a menu that does not see its rows.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QQuickStyle>

class TestOpenMenu : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    void theWidthFollowsRowsThatLoadLater()
    {
        QmlScene scene;
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Apps

            Window {
                property bool loads: false

                width: 700
                height: 300

                Component {
                    id: menu

                    OpenMenu {
                        iconSpace: false
                        minimumWidth: 0
                        entries: [
                            { text: "Undo", keys: ["Ctrl", "Z"] },
                            { line: true },
                            { text: "An entry that is longer", keys: ["Ctrl", "Shift", "Z"] }
                        ]
                    }
                }

                Loader {
                    objectName: "inOneStep"
                    sourceComponent: menu
                }
                Loader {
                    objectName: "later"
                    x: 350
                    active: loads
                    asynchronous: true
                    sourceComponent: menu
                }
            }
        )"));

        // Without a controller, an engine loads also an asynchronous item in one step.
        scene.engine().setIncubationController(scene.window()->incubationController());
        scene.root()->setProperty("loads", true);
        const QQuickItem* const inOneStep = scene.item(QStringLiteral("inOneStep"));
        const QQuickItem* const later = scene.item(QStringLiteral("later"));
        QVERIFY(inOneStep && later);
        QVERIFY2(later->property("item").isNull(), "the menu must not load in one step");
        QTRY_COMPARE(later->property("progress").toReal(), 1.0);
        QVERIFY(inOneStep->width() > 200);
        QTRY_COMPARE(later->width(), inOneStep->width());
    }
};

QTEST_MAIN(TestOpenMenu)
#include "test_open_menu.moc"
