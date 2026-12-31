// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// The width of a menu that a story draws in its place. The storybook loads a story asynchronously, but a render
// loads it in one step, so render_stories.py cannot find a menu that does not see its rows. Also the menu that a button
// of a settings page opens: a render presses no button.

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

    void theButtonOfAnAppRuleOpensTheApps_data()
    {
        QTest::addColumn<QString>("variant");
        QTest::newRow("rules") << QString();
        QTest::newRow("no rule") << QStringLiteral("empty");
    }
    void theButtonOfAnAppRuleOpensTheApps()
    {
        QFETCH(const QString, variant);
        QTest::failOnWarning();
        QmlScene scene;
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Apps

            Window {
                property alias variant: page.variant

                width: 800
                height: 900

                SettingsPage {
                    id: page

                    width: parent.width
                    page: "notifications"
                    tab: "Notifications"
                }
            }
        )"));
        scene.root()->setProperty("variant", variant);
        // The rows get their places with a frame.
        QVERIFY(!scene.window()->grabWindow().isNull());
        const auto find = [&scene](const auto& matches) {
            QList<QQuickItem*> items{scene.window()->contentItem()};
            for (qsizetype i = 0; i < items.size(); ++i) {
                if (items.at(i)->isVisible() && matches(items.at(i))) {
                    return items.at(i);
                }
                items += items.at(i)->childItems();
            }
            return static_cast<QQuickItem*>(nullptr);
        };
        QQuickItem* const add = find([](const QQuickItem* item) {
            return item->inherits("QQuickAbstractButton") && item->property("text") == QStringLiteral("Add");
        });
        QVERIFY(add);
        const qreal bottom = add->mapToScene(QPointF(0, add->height())).y();
        QTest::mouseClick(scene.window(), Qt::LeftButton, Qt::NoModifier,
                          add->mapToScene(QPointF(add->width() / 2, add->height() / 2)).toPoint());
        const auto isOpen = [](const QQuickItem* item) {
            return item->property("shown").toBool() && item->property("items").toList().size() == 7;
        };
        QTRY_VERIFY(find(isOpen));
        const QQuickItem* const menu = find(isOpen);
        QCOMPARE(menu->mapToScene(QPointF(0, menu->property("anchorY").toReal())).y(), bottom);
        // The section is as high as the menu.
        QTRY_VERIFY(menu->height() > menu->property("anchorY").toReal() + 200);
        QTest::keyClick(scene.window(), Qt::Key_Escape);
        QTRY_VERIFY(add->hasActiveFocus());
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
