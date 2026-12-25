// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Checks the keys, the places of the parts and the red dots of the overview.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QJSValue>
#include <QQmlContext>
#include <QQuickStyle>

class TestOverview : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    // The arrow keys go through the windows, and at the edge they go to the next workspace.
    void theArrowKeysGoThroughTheWindows()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces"));
        scene.item(QStringLiteral("windows"))->forceActiveFocus(Qt::TabFocusReason);
        QCOMPARE(scene.root()->property("selected").toInt(), 0);
        scene.key(Qt::Key_Right);
        const int beside = scene.root()->property("selected").toInt();
        QVERIFY(beside != 0);
        QCOMPARE(scene.root()->property("current").toInt(), 0);
        scene.key(Qt::Key_Down);
        QVERIFY(scene.root()->property("selected").toInt() != beside);
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.root()->property("opened").toInt(), scene.root()->property("selected").toInt());
        scene.key(Qt::Key_Right);
        QCOMPARE(scene.root()->property("current").toInt(), 1);
        scene.key(Qt::Key_PageUp);
        QCOMPARE(scene.root()->property("current").toInt(), 0);
        scene.key(Qt::Key_Escape);
        QVERIFY(scene.root()->property("closed").toBool());
    }

    void allWorkspacesFitOrTheColumnScrolls_data()
    {
        QTest::addColumn<int>("width");
        QTest::addColumn<int>("height");
        QTest::addColumn<int>("count");
        QTest::addColumn<bool>("scrolls");
        QTest::newRow("one") << 1280 << 720 << 1 << false;
        QTest::newRow("four") << 1280 << 720 << 4 << false;
        QTest::newRow("ten") << 1280 << 720 << 10 << true;
        QTest::newRow("four, wide") << 3440 << 1440 << 4 << false;
        QTest::newRow("four, upright") << 720 << 1280 << 4 << false;
        QTest::newRow("ten, upright") << 720 << 1280 << 10 << true;
        QTest::newRow("four, 4:3") << 1024 << 768 << 4 << false;
    }

    void allWorkspacesFitOrTheColumnScrolls()
    {
        QFETCH(int, width);
        QFETCH(int, height);
        QFETCH(int, count);
        QFETCH(bool, scrolls);
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.sample(" + QByteArray::number(count) + ")", width, height));
        QCOMPARE(scene.item(QStringLiteral("column"))->property("interactive").toBool(), scrolls);
        const QRectF screen(0, 0, width, height);
        for (const char* const name : {"large", "column", "placement"}) {
            QVERIFY2(screen.contains(place(scene, name)), name);
        }
        QVERIFY(!place(scene, "large").intersects(place(scene, "column")));
        QVERIFY(place(scene, "large").width() > width * 0.6);
    }

    // The column has all workspaces in their order. The selected one is there too, and none changes its place.
    void theColumnKeepsItsOrder()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces"));
        const auto places = [&scene] {
            QList<QPointF> all;
            const auto items = QmlScene::withProperty(scene.item(QStringLiteral("column")), "isCurrent");
            for (const QQuickItem* const item : items) {
                all.append(item->mapToScene(QPointF()));
            }
            return all;
        };
        const QList<QPointF> before = places();
        QCOMPARE(before.size(), 4);
        for (int next = 1; next < 4; ++next) {
            QVERIFY(before.at(next).y() > before.at(next - 1).y());
            scene.root()->setProperty("current", next);
            scene.settle();
            QCOMPARE(places(), before);
        }
    }

    // The selected workspace stays in view. A workspace out of view has its dot on the bar of the column.
    void theBarTellsAWorkspaceOutOfView()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     "workspaces: { const all = SamplePlacement.sample(10); all[8] = Object.assign({}, all[8], "
                     "{ \"windows\": all[8].windows.map(w => Object.assign({}, w, { \"urgent\": true })) }); "
                     "return all; }"));
        const auto marks = [&scene] {
            int shown = 0;
            const auto all = QmlScene::withProperty(scene.item(QStringLiteral("columnBar")), "before");
            for (const QQuickItem* const mark : all) {
                shown += mark->isVisible() ? 1 : 0;
            }
            return shown;
        };
        QCOMPARE(marks(), 1);
        scene.root()->setProperty("current", 9);
        scene.settle();
        QCOMPARE(marks(), 0);
        const QRectF column = place(scene, "column");
        const auto items = QmlScene::withProperty(scene.item(QStringLiteral("column")), "isCurrent");
        QCOMPARE(items.size(), 10);
        QVERIFY(column.contains(items.last()->mapRectToScene(items.last()->boundingRect())));
    }

    // The large workspace, the column and the modes have one place in each mode, also with the message and with cards.
    void nothingMoves_data()
    {
        QTest::addColumn<int>("width");
        QTest::addColumn<int>("height");
        QTest::newRow("small") << 1280 << 720;
        QTest::newRow("wide") << 3440 << 1440;
        QTest::newRow("upright") << 720 << 1280;
        QTest::newRow("4:3") << 1024 << 768;
    }

    void nothingMoves()
    {
        QFETCH(int, width);
        QFETCH(int, height);
        QmlScene scene;
        QVERIFY(load(scene,
                     "mode: overviewWindow.mode; refusal: overviewWindow.refusal; workspaces: overviewWindow.cards ? "
                     "[{ name: \"\", zones: [[0, 0, 1, 1]], windows: [{ icon: \"edit\", title: \"A\", zone: 0 }, "
                     "{ icon: \"chat\", title: \"B\" }] }].concat(SamplePlacement.workspaces.slice(1)) "
                     ": SamplePlacement.workspaces",
                     width, height));
        const auto places = [&scene] {
            return QList<QRectF>{place(scene, "large"), place(scene, "column"), place(scene, "placement")};
        };
        const QList<QRectF> before = places();
        for (const char* const mode : {"snapping", "tiling", "scrolling", "off"}) {
            for (const bool cards : {false, true}) {
                for (const char* const refusal : {"", "Tiling is off for this screen",
                                                  "Tiling is off for this screen, and this text needs two lines"}) {
                    scene.root()->setProperty("mode", QString::fromLatin1(mode));
                    scene.root()->setProperty("cards", cards);
                    scene.root()->setProperty("refusal", QString::fromLatin1(refusal));
                    scene.settle();
                    QCOMPARE(places(), before);
                    QCOMPARE(scene.item(QStringLiteral("cardRow"))->isVisible(),
                             cards && qstrcmp(mode, "snapping") == 0);
                    const QQuickItem* const message = scene.item(QStringLiteral("refusal"));
                    QCOMPARE(message->isVisible(), *refusal != '\0');
                    for (const QRectF& other : before) {
                        QVERIFY(!place(scene, "refusal").intersects(other));
                    }
                    QVERIFY(!place(scene, "refusal").intersects(place(scene, "cardRow")));
                }
            }
        }
    }

    // A press on a part does what the part does. Only a press beside the parts closes the overview.
    void aPressOnAPartKeepsTheOverview()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces"));
        const auto items = QmlScene::withProperty(scene.item(QStringLiteral("windows")), "titleHeight");
        QCOMPARE(items.size(), 3);
        scene.click(items.at(1));
        QCOMPARE(scene.root()->property("opened").toInt(), 1);
        const QRectF modes = place(scene, "placement");
        press(scene, QPointF(modes.x() + 0.7 * modes.width(), modes.center().y()));
        QCOMPARE(scene.item(QStringLiteral("placement"))->property("value").toString(), QStringLiteral("scrolling"));
        const QRectF large = place(scene, "large");
        press(scene, large.topLeft() + QPointF(large.width() / 2, 3));
        QVERIFY(!scene.root()->property("closed").toBool());
        press(scene, QPointF(3, 700));
        QVERIFY(scene.root()->property("closed").toBool());
    }

    // F2 opens the name field, which has all keys. Escape keeps the old name, and Return stores the new one.
    void theNameFieldHasTheKeys()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces"));
        QQuickItem* const windows = scene.item(QStringLiteral("windows"));
        const auto name = [&scene] {
            return overview(scene)
                ->property("workspaces")
                .value<QJSValue>()
                .property(0)
                .property(QStringLiteral("name"))
                .toString();
        };
        const auto renamed = [&scene] {
            return overview(scene)->property("renamingWorkspace").toInt();
        };
        windows->forceActiveFocus(Qt::TabFocusReason);
        scene.key(Qt::Key_F2);
        QCOMPARE(renamed(), 0);
        for (const Qt::Key key : {Qt::Key_Right, Qt::Key_Right, Qt::Key_Right, Qt::Key_Up, Qt::Key_PageDown}) {
            scene.key(key);
        }
        QCOMPARE(scene.root()->property("selected").toInt(), 0);
        QCOMPARE(scene.root()->property("current").toInt(), 0);
        scene.key(Qt::Key_X);
        scene.key(Qt::Key_Escape);
        QCOMPARE(renamed(), -1);
        QCOMPARE(name(), QStringLiteral("Develop"));
        QVERIFY(!scene.root()->property("closed").toBool());
        QVERIFY(windows->hasActiveFocus());
        scene.key(Qt::Key_F2);
        scene.key(Qt::Key_End);
        scene.key(Qt::Key_X);
        scene.key(Qt::Key_Return);
        QCOMPARE(name(), QStringLiteral("Developx"));
        QCOMPARE(scene.root()->property("opened").toInt(), -1);
        // Tab leaves the field and closes it.
        scene.key(Qt::Key_F2);
        scene.key(Qt::Key_Tab);
        QCOMPARE(renamed(), -1);
    }

    // The keyboard focus goes to a card with the arrow keys and with Tab, and Return opens the window of that card.
    void theKeysOpenACard()
    {
        QmlScene scene;
        QVERIFY(load(scene, "mode: \"snapping\"; workspaces: " + withCards(6)));
        scene.item(QStringLiteral("windows"))->forceActiveFocus(Qt::TabFocusReason);
        scene.key(Qt::Key_Down);
        const int first = scene.root()->property("selected").toInt();
        QVERIFY(first > 0);
        QVERIFY(!scene.item(QStringLiteral("windows"))->hasActiveFocus());
        scene.key(Qt::Key_Right);
        QCOMPARE(scene.root()->property("selected").toInt(), first + 1);
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.root()->property("opened").toInt(), first + 1);
        scene.key(Qt::Key_Tab);
        QCOMPARE(scene.root()->property("selected").toInt(), first + 2);
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.root()->property("opened").toInt(), first + 2);
        scene.key(Qt::Key_Up);
        QCOMPARE(scene.root()->property("selected").toInt(), 0);
        QVERIFY(scene.item(QStringLiteral("windows"))->hasActiveFocus());
    }

    // The menu gives the focus back, and its entries move the window.
    void theMenuMovesAWindow()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces"));
        QQuickItem* const windows = scene.item(QStringLiteral("windows"));
        const auto count = [&scene](int workspace) {
            return overview(scene)
                ->property("workspaces")
                .value<QJSValue>()
                .property(workspace)
                .property(QStringLiteral("windows"))
                .property(QStringLiteral("length"))
                .toInt();
        };
        windows->forceActiveFocus(Qt::TabFocusReason);
        scene.key(Qt::Key_Menu);
        QVERIFY(!windows->hasActiveFocus());
        scene.key(Qt::Key_Escape);
        QVERIFY(windows->hasActiveFocus());
        QVERIFY(!scene.root()->property("closed").toBool());
        QVERIFY(QMetaObject::invokeMethod(overview(scene), "_moveTo", Q_ARG(int, 3)));
        scene.settle();
        QCOMPARE(count(0), 2);
        QCOMPARE(count(3), 1);
        QCOMPARE(count(4), 0);
    }

    // Return on a control is not for the selected window. An action that goes away gives its focus to the modes.
    void theControlsHaveTheirKeys()
    {
        QmlScene scene;
        QVERIFY(load(scene, "mode: overviewWindow.mode; workspaces: SamplePlacement.workspaces"));
        QQuickItem* const placement = scene.item(QStringLiteral("placement"));
        placement->forceActiveFocus(Qt::TabFocusReason);
        scene.key(Qt::Key_Return);
        scene.key(Qt::Key_Tab);
        QVERIFY(!placement->hasActiveFocus());
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.root()->property("opened").toInt(), -1);
        scene.root()->setProperty("mode", QStringLiteral("off"));
        scene.settle();
        QVERIFY(placement->hasActiveFocus());
    }

    // "Dismiss" gives the focus back to the modes.
    void dismissGivesTheFocusBack()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces; refusal: \"A rule sets the mode\""));
        QQuickItem* const message = scene.item(QStringLiteral("refusal"));
        QVERIFY(message->isVisible());
        const auto buttons = QmlScene::withProperty(message, "iconName");
        QCOMPARE(buttons.size(), 1);
        scene.click(buttons.first());
        scene.settle();
        QVERIFY(!message->isVisible());
        QVERIFY(scene.item(QStringLiteral("placement"))->hasActiveFocus());
    }

private:
    static QRectF place(const QmlScene& scene, const char* name)
    {
        const QQuickItem* const item = scene.item(QString::fromLatin1(name));
        return item ? item->mapRectToScene(item->boundingRect()) : QRectF();
    }

    static QQuickItem* overview(const QmlScene& scene)
    {
        return scene.item(QStringLiteral("windows"))->parentItem()->parentItem();
    }

    static void press(const QmlScene& scene, const QPointF& at)
    {
        QTest::mouseClick(scene.window(), Qt::LeftButton, {}, at.toPoint());
        scene.settle();
    }

    // A workspace with one window in a zone, and `count` windows in no zone.
    static QByteArray withCards(int count)
    {
        return "[{ name: \"\", zones: [[0, 0, 1, 1]], windows: [{ icon: \"edit\", title: \"A\", zone: 0 }].concat("
               "Array.from({ length: "
            + QByteArray::number(count) + " }, (unused, at) => ({ icon: \"chat\", title: \"C\" + at }))) }]";
    }

    static bool load(QmlScene& scene, const QByteArray& properties, int width = 1280, int height = 720)
    {
        // The storybook gives this object. A still picture has no animations.
        scene.engine().rootContext()->setContextProperty(QStringLiteral("Session"),
                                                         QVariantMap{{QStringLiteral("capture"), true}});
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        const bool loaded = scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                id: overviewWindow

                width: )" + QByteArray::number(width)
                                       + "; height: " + QByteArray::number(height) + R"(

                property int current: 0
                property int opened: -1
                property bool closed: false
                property string refusal
                property string mode: "tiling"
                property bool cards: false
                readonly property int selected: overview.selected

                OverviewScreen {
                    id: overview

                    anchors.fill: parent
                    current: overviewWindow.current
                    onPicked: index => overviewWindow.current = index
                    onOpened: index => overviewWindow.opened = index
                    onDismissed: overviewWindow.closed = true
                    )" + properties + R"(
                }
            }
        )");
        if (loaded) {
            scene.settle();
        }
        return loaded;
    }
};

QTEST_MAIN(TestOverview)
#include "test_overview.moc"
