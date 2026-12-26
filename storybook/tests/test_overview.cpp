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

    // A workspace that comes or goes does not change the size of the others.
    void theColumnHasOneWidth()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.sample(4)"));
        const QSizeF size = tile(scene);
        QVERIFY(size.width() >= 132);
        for (const int count : {1, 3, 5, 10}) {
            QmlScene other;
            QVERIFY(load(other, "workspaces: SamplePlacement.sample(" + QByteArray::number(count) + ")"));
            QCOMPARE(tile(other), size);
        }
    }

    void windowsInNoZoneShowTheirIcons_data()
    {
        QTest::addColumn<int>("width");
        QTest::addColumn<int>("height");
        QTest::addColumn<int>("inZone");
        QTest::addColumn<int>("loose");
        QTest::addColumn<int>("icons");
        QTest::addColumn<QString>("more");
        QTest::newRow("no window") << 1280 << 720 << 0 << 0 << 0 << QString();
        QTest::newRow("all in a row") << 1280 << 720 << 0 << 6 << 6 << QString();
        QTest::newRow("closer together") << 1280 << 720 << 0 << 7 << 7 << QString();
        QTest::newRow("too many") << 1280 << 720 << 0 << 9 << 6 << QStringLiteral("+3");
        QTest::newRow("one in a zone") << 1280 << 720 << 1 << 5 << 0 << QString();
        QTest::newRow("too many, upright") << 720 << 1280 << 0 << 6 << 3 << QStringLiteral("+3");
    }

    // A small workspace shows the icons of its windows in no zone only when no window has a frame.
    void windowsInNoZoneShowTheirIcons()
    {
        QFETCH(int, width);
        QFETCH(int, height);
        QFETCH(int, inZone);
        QFETCH(int, loose);
        QFETCH(int, icons);
        QFETCH(QString, more);
        QByteArray windows;
        for (int i = 0; i < inZone + loose; ++i) {
            windows += i < inZone ? "{icon: 'edit', title: 'a', zone: 0}," : "{icon: 'globe', title: 'b'},";
        }
        QmlScene scene;
        QVERIFY(load(scene,
                     "mode: 'snapping'; workspaces: [{name: '', zones: [[0, 0, 1, 1]], windows: [" + windows + "]}]",
                     width, height));
        const QQuickItem* const row = scene.item(QStringLiteral("looseIcons"));
        QCOMPARE(row->isVisible(), loose > 0 && inZone == 0);
        QCOMPARE(row->property("shown").toInt(), icons);
        const QQuickItem* const number = scene.item(QStringLiteral("moreIcons"));
        QCOMPARE(number->isVisible() ? number->property("text").toString() : QString(), more);
        if (row->isVisible()) {
            QVERIFY(place(scene, "workspace").contains(place(scene, "looseIcons")));
        }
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

    // The story with more cards than fit. The selected card is in view from the start, so the row does not move, and
    // the arrow after the cards has the dot of the last card.
    void theArrowHasTheDotOfACardOutOfView()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     "mode: \"snapping\"; selected: 2; workspaces: [{ name: \"\", zones: [[0, 0, 1, 1]], windows: "
                     "[{ icon: \"edit\", title: \"A\", zone: 0 }].concat([1, 2, 3, 4, 5].map(at => "
                     "({ icon: \"chat\", title: \"C\" + at, urgent: at === 5 }))) }]"));
        QQuickItem* const cards = scene.item(QStringLiteral("cards"));
        QQuickItem* const next = scene.item(QStringLiteral("nextCards"));
        QQuickItem* const previous = scene.item(QStringLiteral("previousCards"));
        const auto start = [cards] {
            return cards->property("start").toReal();
        };
        QCOMPARE(start(), 0.0);
        QVERIFY(!previous->isVisible());
        QVERIFY(next->isVisible());
        const auto dot = next->findChild<QQuickItem*>(QStringLiteral("stepDot"));
        QVERIFY(dot && dot->isVisible());
        QVERIFY(next->mapRectToScene(next->boundingRect()).left()
                >= cards->mapRectToScene(cards->boundingRect()).right() - 2);
        // Another card in view does not move the row. The last card moves it, and the dot is then on the card.
        QQuickItem* const screen = overview(scene);
        screen->setProperty("selected", 4);
        scene.settle();
        QCOMPARE(start(), 0.0);
        screen->setProperty("selected", 5);
        scene.settle();
        QVERIFY(start() > 0);
        QVERIFY(!next->isVisible());
        QVERIFY(previous->isVisible());
        // A new name does not move the row.
        const qreal end = start();
        screen->setProperty("selected", 4);
        QVERIFY(QMetaObject::invokeMethod(screen, "_rename", Q_ARG(int, 0), Q_ARG(QString, QStringLiteral("New"))));
        scene.settle();
        QCOMPARE(start(), end);
        // A new width shows the row from its start again, if the selected card is there.
        screen->setProperty("selected", 2);
        scene.item(QStringLiteral("cardRow"))->setWidth(700);
        scene.settle();
        QCOMPARE(start(), 0.0);
        QVERIFY(dot->isVisible());
    }

    // The story itself. All its screens are in one window, and the menu of one of them is open.
    void theStoryShowsItsStates()
    {
        QmlScene scene;
        prepare(scene);
        QVERIFY(
            scene.load("import QtQuick\nWindow { width: 1400; height: 900; Loader { width: 1400; source: "
                       "\"file://" STORYBOOK_SOURCE_DIR "/storybook/stories/03-Shell/10-Overview.qml\" } }"));
        scene.settle();
        int rows = 0;
        const auto all = QmlScene::withProperty(scene.window()->contentItem(), "shownCards");
        for (const QQuickItem* const cards : all) {
            if (!cards->property("overflows").toBool()) {
                continue;
            }
            ++rows;
            QCOMPARE(cards->property("start").toReal(), 0.0);
            QVERIFY(cards->property("hasAfter").toBool());
            int shown = 0;
            const auto arrows = QmlScene::withProperty(cards->parentItem(), "iconName");
            for (const QQuickItem* const arrow : arrows) {
                const auto dot = arrow->findChild<QQuickItem*>(QStringLiteral("stepDot"));
                shown += dot && dot->isVisible() ? 1 : 0;
            }
            QCOMPARE(shown, 1);
        }
        QCOMPARE(rows, 1);
        int renames = 0;
        const auto screens = QmlScene::withProperty(scene.window()->contentItem(), "renamingWorkspace");
        for (const QQuickItem* const screen : screens) {
            renames +=
                screen->property("renamingWorkspace").toInt() == 0 && screen->property("barSpace").isValid() ? 1 : 0;
        }
        QCOMPARE(renames, 1);
    }

    // The desktop is behind the overview, and it closes its panels at a press. It gets no press on the overview.
    void theDesktopGetsNoPress()
    {
        QmlScene scene;
        prepare(scene);
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                property alias panel: desktop.panel

                width: 1280
                height: 720

                DesktopScene {
                    id: desktop

                    anchors.fill: parent
                    panel: "overview"
                }
            }
        )"));
        scene.settle();
        const QRectF modes = place(scene, "placement");
        press(scene, QPointF(modes.x() + 0.7 * modes.width(), modes.center().y()));
        QCOMPARE(scene.item(QStringLiteral("placement"))->property("value").toString(), QStringLiteral("scrolling"));
        QCOMPARE(scene.root()->property("panel").toString(), QStringLiteral("overview"));
        press(scene, place(scene, "large").topLeft() + QPointF(200, 3));
        QCOMPARE(scene.root()->property("panel").toString(), QStringLiteral("overview"));
        // A workspace of the column gets large, and the overview stays.
        const auto items = QmlScene::withProperty(scene.item(QStringLiteral("column")), "isCurrent");
        scene.click(items.at(1));
        QCOMPARE(scene.root()->property("panel").toString(), QStringLiteral("overview"));
        QVERIFY(items.at(1)->property("isCurrent").toBool());
        press(scene, QPointF(3, 700));
        QCOMPARE(scene.root()->property("panel").toString(), QString());
    }

    // The control shows the mode of the selected workspace, also after a press on it.
    void theControlFollowsTheMode()
    {
        QmlScene scene;
        QVERIFY(load(scene, "mode: overviewWindow.mode; workspaces: SamplePlacement.workspaces"));
        QQuickItem* const placement = scene.item(QStringLiteral("placement"));
        const QRectF modes = place(scene, "placement");
        press(scene, QPointF(modes.right() - 12, modes.center().y()));
        QCOMPARE(placement->property("value").toString(), QStringLiteral("off"));
        for (const auto& mode : {QStringLiteral("tiling"), QStringLiteral("snapping")}) {
            overview(scene)->setProperty("mode", mode);
            scene.settle();
            QCOMPARE(placement->property("value").toString(), mode);
        }
    }

    // The story has many screens in one window. A menu that opens on another one does not end the rename.
    void theRenameStaysWhenTheFocusGoesToAnotherView()
    {
        QmlScene scene;
        QVERIFY(load(scene, "renamingWorkspace: 0; workspaces: SamplePlacement.workspaces"));
        QVERIFY(overview(scene)->property("activeFocus").toBool());
        QQuickItem other(scene.window()->contentItem());
        other.forceActiveFocus();
        scene.settle();
        QVERIFY(!overview(scene)->property("activeFocus").toBool());
        QCOMPARE(overview(scene)->property("renamingWorkspace").toInt(), 0);
        // Another part of the same overview ends it, and the keys work.
        scene.item(QStringLiteral("windows"))->forceActiveFocus();
        scene.settle();
        QCOMPARE(overview(scene)->property("renamingWorkspace").toInt(), -1);
        scene.key(Qt::Key_Right);
        QCOMPARE(scene.root()->property("selected").toInt(), 1);
        QVERIFY(scene.item(QStringLiteral("windows"))->property("visualFocus").toBool());
        // It also ends when the overview closes, and the hidden overview takes no keys.
        scene.key(Qt::Key_F2);
        QCOMPARE(overview(scene)->property("renamingWorkspace").toInt(), 0);
        other.forceActiveFocus();
        overview(scene)->setVisible(false);
        scene.settle();
        QCOMPARE(overview(scene)->property("renamingWorkspace").toInt(), -1);
        scene.root()->setProperty("current", 1);
        scene.settle();
        QVERIFY(other.hasActiveFocus());
    }

    // A workspace goes away with its last window, and the next one takes its place.
    void anEmptyWorkspaceGoesAway()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     "workspaces: [{ name: \"a\", windows: [{ icon: \"edit\", title: \"A\" }] }, { name: \"b\", mode: "
                     "\"scrolling\", windows: [{ icon: \"chat\", title: \"B\" }] }, { name: \"\", windows: [] }]"));
        QVERIFY(QMetaObject::invokeMethod(overview(scene), "_moveTo", Q_ARG(int, 1)));
        scene.settle();
        const auto items = QmlScene::withProperty(scene.item(QStringLiteral("column")), "isCurrent");
        QCOMPARE(items.size(), 2);
        QVERIFY(items.first()->property("isCurrent").toBool());
        const QJSValue first = overview(scene)->property("workspaces").value<QJSValue>().property(0);
        QCOMPARE(first.property(QStringLiteral("name")).toString(), QStringLiteral("b"));
        QCOMPARE(first.property(QStringLiteral("windows")).property(QStringLiteral("length")).toInt(), 2);
        QCOMPARE(overview(scene)->property("mode").toString(), QStringLiteral("scrolling"));
    }

    // Each workspace after the one that goes away keeps the mode that the user gave it. The list always ends with an
    // empty workspace, also when the last one goes away.
    void theModesStayWithTheirWorkspaces()
    {
        QmlScene scene;
        QVERIFY(load(
            scene,
            "workspaces: [\"a\", \"b\", \"c\"].map(name => ({ name: name, windows: [{ icon: \"edit\", title: name }] "
            "}))"));
        QQuickItem* const screen = overview(scene);
        scene.root()->setProperty("current", 2);
        scene.settle();
        screen->setProperty("mode", QStringLiteral("off"));
        scene.root()->setProperty("current", 0);
        screen->setProperty("mode", QStringLiteral("tiling"));
        scene.settle();
        QVERIFY(QMetaObject::invokeMethod(screen, "_moveTo", Q_ARG(int, 1)));
        scene.settle();
        const auto mode = [screen](int index) {
            QString found;
            QMetaObject::invokeMethod(screen, "modeOf", Q_RETURN_ARG(QString, found), Q_ARG(int, index));
            return found;
        };
        QCOMPARE(mode(0), QStringLiteral("tiling"));
        QCOMPARE(mode(1), QStringLiteral("off"));
        const auto count = [screen] {
            return screen->property("workspaces").value<QJSValue>().property(QStringLiteral("length")).toInt();
        };
        QCOMPARE(count(), 3);
        scene.root()->setProperty("current", 1);
        scene.settle();
        QVERIFY(QMetaObject::invokeMethod(screen, "_moveTo", Q_ARG(int, 0)));
        scene.settle();
        QCOMPARE(count(), 2);
    }

    // A key after the menu does not move the selection from a card. The open menu and a hidden overview keep the keys
    // from the workspace.
    void theKeysAfterTheMenu()
    {
        QmlScene scene;
        QVERIFY(
            load(scene, "mode: \"snapping\"; workspaces: " + withCards(2) + ".concat([{ name: \"\", windows: [] }])"));
        QQuickItem* const windows = scene.item(QStringLiteral("windows"));
        const auto selected = [&scene] {
            return scene.root()->property("selected").toInt();
        };
        windows->forceActiveFocus(Qt::TabFocusReason);
        scene.key(Qt::Key_Down);
        const int card = selected();
        QVERIFY(card > 0);
        scene.key(Qt::Key_Menu);
        scene.key(Qt::Key_PageDown);
        QCOMPARE(scene.root()->property("current").toInt(), 0);
        scene.key(Qt::Key_Escape);
        QVERIFY(windows->hasActiveFocus());
        scene.key(Qt::Key_Down);
        scene.settle();
        QCOMPARE(selected(), card);
        QVERIFY(!windows->hasActiveFocus());
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.root()->property("opened").toInt(), card);
        overview(scene)->setVisible(false);
        scene.settle();
        scene.key(Qt::Key_F2);
        scene.key(Qt::Key_PageDown);
        QCOMPARE(overview(scene)->property("renamingWorkspace").toInt(), -1);
        QCOMPARE(scene.root()->property("current").toInt(), 0);
    }

    // The keys work on after a part with the focus goes away.
    void theFocusDoesNotStayOnAPartThatGoesAway()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     "mode: overviewWindow.mode; workspaces: [{ name: \"\", zones: [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]], "
                     "windows: [{ icon: \"edit\", title: \"A\", zone: 0 }, { icon: \"chat\", title: \"C\" }, "
                     "{ icon: \"chat\", title: \"D\" }] }, { name: \"\", windows: [] }]"));
        QQuickItem* const windows = scene.item(QStringLiteral("windows"));
        scene.root()->setProperty("mode", QStringLiteral("snapping"));
        scene.settle();
        const auto toCard = [&scene, windows] {
            windows->forceActiveFocus(Qt::TabFocusReason);
            scene.key(Qt::Key_Down);
            QVERIFY(!windows->hasActiveFocus());
        };
        toCard();
        // Return on the empty workspace goes there, and it opens no window.
        scene.key(Qt::Key_PageDown);
        QCOMPARE(scene.root()->property("current").toInt(), 1);
        QVERIFY(windows->hasActiveFocus());
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.root()->property("opened").toInt(), -1);
        QVERIFY(scene.root()->property("closed").toBool());
        scene.key(Qt::Key_PageUp);
        QCOMPARE(scene.root()->property("current").toInt(), 0);
        toCard();
        QVERIFY(QMetaObject::invokeMethod(overview(scene), "_fill", Q_ARG(int, 1)));
        scene.settle();
        QVERIFY(windows->hasActiveFocus());
        // The cards go away with the mode.
        scene.root()->setProperty("current", 0);
        toCard();
        overview(scene)->setProperty("mode", QStringLiteral("tiling"));
        scene.settle();
        QVERIFY(windows->hasActiveFocus());
        // A press on a workspace ends the rename.
        scene.key(Qt::Key_F2);
        QVERIFY(!windows->hasActiveFocus());
        scene.click(QmlScene::withProperty(scene.item(QStringLiteral("column")), "isCurrent").at(1));
        QVERIFY(windows->hasActiveFocus());
    }

    // A press beside an open menu closes only the menu.
    void aPressBesideTheMenuKeepsTheOverview()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces"));
        QQuickItem* const windows = scene.item(QStringLiteral("windows"));
        windows->forceActiveFocus(Qt::TabFocusReason);
        scene.key(Qt::Key_Menu);
        QVERIFY(!windows->hasActiveFocus());
        press(scene, QPointF(3, 700));
        QVERIFY(windows->hasActiveFocus());
        QVERIFY(!scene.root()->property("closed").toBool());
        // A mode below that press does not change.
        scene.key(Qt::Key_Menu);
        const QRectF modes = place(scene, "placement");
        press(scene, QPointF(modes.right() - 12, modes.center().y()));
        QVERIFY(windows->hasActiveFocus());
        QCOMPARE(overview(scene)->property("mode").toString(), QStringLiteral("tiling"));
        // A window below that press does not open.
        scene.key(Qt::Key_Menu);
        press(scene, place(scene, "large").bottomRight() - QPointF(30, 30));
        QVERIFY(windows->hasActiveFocus());
        QCOMPARE(scene.root()->property("opened").toInt(), -1);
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

    // The size of a workspace of the column.
    static QSizeF tile(const QmlScene& scene)
    {
        const auto items = QmlScene::withProperty(scene.item(QStringLiteral("column")), "isCurrent");
        return items.isEmpty() ? QSizeF() : items.first()->size();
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

    static void prepare(QmlScene& scene)
    {
        // The storybook gives this object. A still picture has no animations.
        scene.engine().rootContext()->setContextProperty(QStringLiteral("Session"),
                                                         QVariantMap{{QStringLiteral("capture"), true}});
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
    }

    static bool load(QmlScene& scene, const QByteArray& properties, int width = 1280, int height = 720)
    {
        prepare(scene);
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
