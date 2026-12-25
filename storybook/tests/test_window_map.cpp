// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Checks the marks of the window map in each state. render_stories.py finds a QML warning, but not a
// mark that is absent or on the wrong window.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QAccessible>
#include <QQmlContext>
#include <QQuickStyle>

class TestWindowMap : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
        QAccessible::setActive(true);
    }

    // `marks` has each mark that shows, as "name@index:value", in the order of the names. The index is
    // that of the window in the list, of the place in the map, or of the workspace.
    void marks_data()
    {
        QTest::addColumn<QString>("panel");
        QTest::addColumn<QStringList>("marks");

        const QString urgent = QStringLiteral("workspaces: changed(%1, { 1: { urgent: true } })");
        QTest::newRow("no state") << QString() << QStringList();
        QTest::newRow("urgent window") << urgent.arg(0)
                                       << QStringList{QStringLiteral("urgentRow@1"), QStringLiteral("urgentWindow@1")};
        QTest::newRow("urgent on a different workspace")
            << urgent.arg(1) << QStringList{QStringLiteral("urgentWorkspace@1")};
        QTest::newRow("minimized") << QStringLiteral("workspaces: changed(0, { 2: { minimized: true } })")
                                   << QStringList{QStringLiteral("away@2:minimize")};
        QTest::newRow("urgent and minimized")
            << QStringLiteral("workspaces: changed(0, { 2: { minimized: true, urgent: true } })")
            << QStringList{QStringLiteral("away@2:minimize"), QStringLiteral("urgentRow@2")};
        QTest::newRow("urgent behind a tab")
            << QStringLiteral(
                   "mode: \"scrolling\"; current: 2; workspaces: changed(2, { 1: { urgent: true, tabOf: 0 } })")
            << QStringList{QStringLiteral("away@4:arrowRight"), QStringLiteral("away@5:arrowRight"),
                           QStringLiteral("urgentRow@1"), QStringLiteral("urgentWindow@0")};
        QTest::newRow("a selected tab is in front")
            << QStringLiteral(
                   "mode: \"scrolling\"; current: 2; selected: 1; workspaces: changed(2, { 0: { urgent: true }, "
                   "1: { tabOf: 0 } })")
            << QStringList{QStringLiteral("away@4:arrowRight"), QStringLiteral("away@5:arrowRight"),
                           QStringLiteral("urgentRow@0"), QStringLiteral("urgentWindow@0")};
        QTest::newRow("a tab off the screen")
            << QStringLiteral("mode: \"scrolling\"; current: 2; workspaces: changed(2, { 5: { tabOf: 4 } })")
            << QStringList{QStringLiteral("away@3:arrowRight"), QStringLiteral("away@4:arrowRight"),
                           QStringLiteral("away@5:arrowRight")};
        QTest::newRow("a tab group with a minimized first window")
            << QStringLiteral(
                   "mode: \"scrolling\"; current: 2; selected: 2; workspaces: changed(2, { 0: { minimized: true }, "
                   "1: { urgent: true, tabOf: 0 } })")
            << QStringList{QStringLiteral("away@0:minimize"), QStringLiteral("away@4:arrowRight"),
                           QStringLiteral("away@5:arrowRight"), QStringLiteral("urgentRow@1"),
                           QStringLiteral("urgentWindow@0")};
        QTest::newRow("no tabs in the tiling mode")
            << QStringLiteral("current: 2; workspaces: changed(2, { 1: { urgent: true, tabOf: 0 } })")
            << QStringList{QStringLiteral("namesBar"), QStringLiteral("urgentRow@1"), QStringLiteral("urgentWindow@1")};
        QTest::newRow("off the screen") << QStringLiteral(
            "mode: \"scrolling\"; current: 2; screenAt: 0.84; selected: 2")
                                        << QStringList{QStringLiteral("away@0:arrowLeft"),
                                                       QStringLiteral("away@1:arrowLeft"),
                                                       QStringLiteral("away@5:arrowRight")};
        QTest::newRow("off the screen, a strip that goes down")
            << QStringLiteral("mode: \"scrolling\"; vertical: true; current: 2; screenAt: 0.84; selected: 2")
            << QStringList{QStringLiteral("away@0:arrowUp"), QStringLiteral("away@1:arrowUp"),
                           QStringLiteral("away@5:arrowDown")};
        QTest::newRow("the strip moved") << QStringLiteral("mode: \"scrolling\"; current: 2; selected: 3")
                                         << QStringList{QStringLiteral("away@3:arrowRight"),
                                                        QStringLiteral("away@4:arrowRight"),
                                                        QStringLiteral("away@5:arrowRight"), QStringLiteral("screen")};
        QTest::newRow("no live picture") << QStringLiteral("workspaces: changed(0, { 0: { picture: false } })")
                                         << QStringList{QStringLiteral("noPicture@0")};
        QTest::newRow("drag to a zone") << QStringLiteral("mode: \"snapping\"; emptyZones: 1; dragged: 0; dropAt: 3")
                                        << QStringList{QStringLiteral("dragCard"), QStringLiteral("zone@0:1"),
                                                       QStringLiteral("zone@1:2"), QStringLiteral("zone@2:3"),
                                                       QStringLiteral("zone@3:4 active")};
        QTest::newRow("drag to a window") << QStringLiteral("dragged: 0; dropAt: 2")
                                          << QStringList{QStringLiteral("dragCard"), QStringLiteral("zone@2: active")};
        QTest::newRow("drag to a tab") << QStringLiteral(
            "mode: \"scrolling\"; current: 1; dragged: 0; dropAt: 1; dropAsTab: true")
                                       << QStringList{QStringLiteral("dragCard"), QStringLiteral("tabTarget@1"),
                                                      QStringLiteral("zone@1: active")};
        QTest::newRow("drag to a workspace")
            << QStringLiteral("dragged: 0; dropWorkspace: 1")
            << QStringList{QStringLiteral("workspaceCard@1"), QStringLiteral("workspaceTarget@1")};
        QTest::newRow("placement off, layouts")
            << QStringLiteral("mode: \"off\"; page: \"menu\"") << QStringList{QStringLiteral("noLayouts")};
        QTest::newRow("no layouts") << QStringLiteral("page: \"menu\"; layoutNames: []")
                                    << QStringList{QStringLiteral("noLayouts")};
        QTest::newRow("no layouts in the scrolling mode")
            << QStringLiteral("page: \"menu\"; mode: \"scrolling\"") << QStringList();
        QTest::newRow("a long list") << longList() << QStringList{QStringLiteral("namesBar")};
        QTest::newRow("many layouts") << QStringLiteral(
            "page: \"menu\"; layoutNames: Array.from({ length: 12 }, (unused, at) => \"L\" + at)")
                                      << QStringList{QStringLiteral("layoutsBar")};
    }
    void marks()
    {
        QFETCH(QString, panel);
        QmlScene scene;
        QVERIFY(load(scene, panel));
        scene.settle();
        QTEST(shown(scene), "marks");
    }

    // A minimized window has no tile. When each window is minimized, the map tells so.
    void aMinimizedWindowHasNoPlace()
    {
        QmlScene scene;
        QVERIFY(load(
            scene,
            QStringLiteral("current: 1; workspaces: changed(1, { 0: { minimized: true }, 1: { minimized: true } })")));
        QCOMPARE(QmlScene::withProperty(scene.window()->contentItem(), "chosen").size(), 0);
        QQuickItem* names = scene.item(QStringLiteral("names"));
        QVERIFY(names);
        QCOMPARE(names->property("count").toInt(), 2);
        QQuickItem* empty = scene.item(QStringLiteral("noWindows"));
        QVERIFY(empty && empty->isVisible());
        QCOMPARE(empty->property("text").toString(), QStringLiteral("No windows on the screen"));
    }

    // The place of a tab group shows its selected tab, or else its first one.
    void aSelectedTabIsInFront()
    {
        for (const int selected : {0, 1, 2}) {
            QmlScene scene;
            QVERIFY(load(scene,
                         QStringLiteral("mode: \"scrolling\"; current: 2; selected: %1; "
                                        "workspaces: changed(2, { 1: { tabOf: 0 } })")
                             .arg(selected)));
            scene.settle();
            QCOMPARE(tile(scene, 0)->property("chosen").toBool(), selected < 2);
            QCOMPARE(tile(scene, 1)->property("chosen").toBool(), selected == 2);
        }
    }

    // A tab group stays at the place of its column when the user selects a tab from further on in the list.
    void aTabGroupKeepsItsPlace()
    {
        for (const int selected : {0, 2}) {
            QmlScene scene;
            QVERIFY(load(scene,
                         QStringLiteral("mode: \"scrolling\"; current: 2; selected: %1; "
                                        "workspaces: changed(2, { 2: { tabOf: 0 } })")
                             .arg(selected)));
            scene.settle();
            QVERIFY(tile(scene, 0)->property("chosen").toBool());
        }
    }

    // The small picture of a workspace that is not the current one has one place for a tab group, also
    // when its first window is minimized.
    void aSmallPictureHasOnePlaceForATabGroup()
    {
        for (const QString& first : {QStringLiteral("false"), QStringLiteral("true")}) {
            QmlScene scene;
            QVERIFY(load(scene,
                         QStringLiteral("mode: \"scrolling\"; "
                                        "workspaces: changed(2, { 0: { minimized: %1 }, 1: { tabOf: 0 } })")
                             .arg(first)));
            scene.settle();
            const QList<QQuickItem*> pictures = QmlScene::withProperty(scene.window()->contentItem(), "windows");
            QVERIFY(pictures.size() > 2);
            QVariant windows = pictures.at(2)->property("windows");
            if (windows.canConvert<QJSValue>())
                windows = windows.value<QJSValue>().toVariant();
            QCOMPARE(windows.toList().size(), 5);
        }
    }

    // The name of a workspace has the line height of a caption, 14 px, also when its font is higher.
    void aWorkspaceHasTheLineHeightOfItsName()
    {
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("current: 2")));
        const QList<QQuickItem*> workspaces = QmlScene::withProperty(scene.window()->contentItem(), "isCurrent");
        QCOMPARE(workspaces.size(), 4);
        const int padding = 6, picture = 56, space = 4, name = 14;
        for (const QQuickItem* workspace : workspaces)
            QCOMPARE(workspace->height(), 2.0 * padding + picture + space + name);
    }

    // Windows with no zones cover each other. The focused one is on top in the map and in the small picture.
    void theFocusedWindowIsOnTop()
    {
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("mode: \"off\"; selected: 1")));
        scene.settle();
        const QList<QQuickItem*> tiles = QmlScene::withProperty(scene.window()->contentItem(), "chosen");
        QCOMPARE(tiles.size(), 3);
        for (const QQuickItem* place : tiles)
            QCOMPARE(place->z() > 0, place->property("chosen").toBool());

        const QList<QQuickItem*> pictures = QmlScene::withProperty(scene.window()->contentItem(), "windows");
        QVERIFY(!pictures.isEmpty());
        QVariant windows = pictures.first()->property("windows");
        if (windows.canConvert<QJSValue>())
            windows = windows.value<QJSValue>().toVariant();
        QStringList focused;
        for (const QVariant& window : windows.toList())
            focused.append(window.toMap().value(QStringLiteral("focused")).toString());
        QCOMPARE(focused, (QStringList{QStringLiteral("false"), QStringLiteral("false"), QStringLiteral("true")}));
    }

    // A minimized window stays minimized, so an empty zone does not show it.
    void anEmptyZoneShowsNoMinimizedWindow()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     QStringLiteral("mode: \"snapping\"; emptyZones: 1; selected: 2; "
                                    "workspaces: changed(0, { 2: { minimized: true } })")));
        scene.settle();
        const QStringList before = shown(scene);
        scene.click(tile(scene, 2));
        scene.settle();
        QCOMPARE(shown(scene), before);
        QVERIFY(tile(scene, 2)->property("empty").toBool());
    }

    // New values for the windows keep the selected row in view.
    void aLongListKeepsTheSelectedRow()
    {
        QmlScene scene;
        QVERIFY(load(scene, longList() + QStringLiteral("; selected: 11")));
        scene.settle();
        QQuickItem* names = scene.item(QStringLiteral("names"));
        QVERIFY(names);
        const double end = names->property("contentHeight").toDouble() - names->height();
        QTRY_COMPARE(names->property("contentY").toDouble(), end);
        QObject* map = mapOf(scene);
        QVERIFY(map);
        QVERIFY(QMetaObject::invokeMethod(scene.root(), "makeUrgent", Q_ARG(QVariant, QVariant::fromValue(map))));
        scene.settle();
        QVERIFY(shown(scene).contains(QStringLiteral("urgentRow@11")));
        QTRY_COMPARE(names->property("contentY").toDouble(), end);
    }

    // Space on a row selects its window, and the focus stays on the row. The arrow keys do nothing.
    void theFocusStaysOnTheRow()
    {
        QmlScene scene;
        QVERIFY(load(scene, longList()));
        scene.settle();
        QObject* map = mapOf(scene);
        QQuickItem* names = scene.item(QStringLiteral("names"));
        QVERIFY(map && names);
        const auto isRow = [&](const QQuickItem* item, int index) {
            return item && item->parentItem() && names->isAncestorOf(item)
                && item->parentItem()->parentItem()->property("index").toInt() == index;
        };
        for (int presses = 0; presses < 40 && !isRow(scene.window()->activeFocusItem(), 1); ++presses)
            scene.key(Qt::Key_Tab);
        QQuickItem* row = scene.window()->activeFocusItem();
        QVERIFY(isRow(row, 1));
        scene.key(Qt::Key_Space);
        scene.settle();
        QCOMPARE(map->property("selected").toInt(), 1);
        QCOMPARE(scene.window()->activeFocusItem(), row);
        QVERIFY(row->property("visualFocus").toBool());
        scene.key(Qt::Key_Down);
        scene.settle();
        QCOMPARE(scene.window()->activeFocusItem(), row);
        QCOMPARE(map->property("selected").toInt(), 1);
    }

    // What a screen reader says of the list, of an empty zone and of a workspace.
    void aScreenReaderGetsTheNames()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     QStringLiteral("mode: \"snapping\"; emptyZones: 1; workspaces: [{ name: \"Solo\", "
                                    "windows: [{ icon: \"globe\", title: \"Firefox\" }] }]")));
        scene.settle();
        const auto* zone = QAccessible::queryAccessibleInterface(tile(scene, 1));
        QVERIFY(zone);
        QCOMPARE(zone->text(QAccessible::Name), QStringLiteral("Zone 2, empty"));
        const auto* list = QAccessible::queryAccessibleInterface(scene.item(QStringLiteral("names")));
        QVERIFY(list);
        QCOMPARE(list->role(), QAccessible::List);
        QCOMPARE(list->text(QAccessible::Name), QStringLiteral("Windows"));
        const QList<QQuickItem*> rows = QmlScene::withProperty(scene.window()->contentItem(), "minimized");
        QCOMPARE(rows.size(), 1);
        const auto* row = QAccessible::queryAccessibleInterface(rows.first());
        QVERIFY(row);
        QCOMPARE(row->role(), QAccessible::ListItem);
        QVERIFY(row->state().selected);
        const QList<QQuickItem*> spaces = QmlScene::withProperty(scene.window()->contentItem(), "isCurrent");
        QCOMPARE(spaces.size(), 1);
        const auto* space = QAccessible::queryAccessibleInterface(spaces.first());
        QVERIFY(space);
        QCOMPARE(space->text(QAccessible::Name), QStringLiteral("Solo, 1 window"));
    }

    // The position of the screen is for one strip. A different workspace has a strip of its own.
    void aDifferentWorkspaceStartsAtItsScreen()
    {
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("mode: \"scrolling\"; current: 2; screenAt: 0.84; selected: 2")));
        scene.settle();
        QCOMPARE(shown(scene).size(), 3);
        QQuickItem* names = scene.item(QStringLiteral("names"));
        QVERIFY(names);
        QObject* map = qmlContext(names)->objectForName(QStringLiteral("root"));
        QVERIFY(map);

        // The strip keeps the position of the screen after a different mode.
        map->setProperty("mode", QStringLiteral("tiling"));
        scene.settle();
        // The map of this mode is lower, so the list of six windows scrolls.
        QCOMPARE(shown(scene), QStringList{QStringLiteral("namesBar")});
        map->setProperty("mode", QStringLiteral("scrolling"));
        scene.settle();
        QCOMPARE(shown(scene).size(), 3);
        QVERIFY(!shown(scene).contains(QStringLiteral("screen")));

        map->setProperty("current", 1);
        scene.settle();
        QCOMPARE(shown(scene), QStringList());
    }

    // A list that scrolls opens at its first row when the selected row is in view there. A row out of
    // view comes into view.
    void aLongListOpensAtTheSelectedRow_data()
    {
        QTest::addColumn<int>("selected");
        QTest::addColumn<bool>("moved");
        QTest::newRow("the first row") << 0 << false;
        QTest::newRow("the second row") << 1 << false;
        QTest::newRow("the last row") << 11 << true;
    }
    void aLongListOpensAtTheSelectedRow()
    {
        QFETCH(int, selected);
        QFETCH(bool, moved);
        QmlScene scene;
        QVERIFY(load(scene, longList() + QStringLiteral("; selected: %1").arg(selected)));
        scene.settle();
        QQuickItem* names = scene.item(QStringLiteral("names"));
        QVERIFY(names);
        const double end = names->property("contentHeight").toDouble() - names->height();
        QVERIFY(end > 0);
        QTRY_COMPARE(names->property("contentY").toDouble(), moved ? end : 0.0);

        QObject* map = mapOf(scene);
        QVERIFY(map);
        map->setProperty("selected", moved ? 0 : 11);
        QTRY_COMPARE(names->property("contentY").toDouble(), moved ? 0.0 : end);
    }

    // A press on an empty zone, or Space on it, moves the selected window there.
    void anEmptyZoneTakesTheSelectedWindow_data()
    {
        QTest::addColumn<bool>("keyboard");
        QTest::newRow("a press") << false;
        QTest::newRow("Space") << true;
    }
    void anEmptyZoneTakesTheSelectedWindow()
    {
        QFETCH(bool, keyboard);
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("mode: \"snapping\"; emptyZones: 1; selected: 1")));
        scene.settle();
        QQuickItem* zone = tile(scene, 3);
        QVERIFY(zone && zone->property("empty").toBool());
        if (keyboard) {
            for (int presses = 0; presses < 30 && !zone->hasActiveFocus(); ++presses)
                scene.key(Qt::Key_Tab);
            QVERIFY(zone->property("visualFocus").toBool());
            QCOMPARE(focusRings(scene), 1);
            scene.key(Qt::Key_Space);
        } else {
            scene.click(zone);
        }
        scene.settle();
        QVERIFY(tile(scene, 1)->property("empty").toBool());
        QVERIFY(tile(scene, 3)->property("chosen").toBool());
        QCOMPARE(shown(scene), QStringList{QStringLiteral("zone@1:2")});
        // The focus goes with the window. Only the keyboard shows a ring.
        QCOMPARE(scene.window()->activeFocusItem(), tile(scene, 3));
        QCOMPARE(focusRings(scene), keyboard ? 1 : 0);
    }

    // A window is selected from its picture, its row, and the buttons of the strip.
    void eachControlSelectsAWindow()
    {
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("mode: \"scrolling\"; current: 2")));
        scene.settle();
        QObject* map = mapOf(scene);
        QVERIFY(map);
        scene.click(tile(scene, 1));
        QCOMPARE(map->property("selected").toInt(), 1);
        QVERIFY(press(scene, QStringLiteral("Next window")));
        QCOMPARE(map->property("selected").toInt(), 2);
        QVERIFY(press(scene, QStringLiteral("Previous window")));
        QCOMPARE(map->property("selected").toInt(), 1);
        // The row of the first window.
        for (QQuickItem* row : QmlScene::withProperty(scene.window()->contentItem(), "highlighted")) {
            if (row->property("text").toString() == QLatin1String("Music"))
                scene.click(row);
        }
        QCOMPARE(map->property("selected").toInt(), 0);
    }

    // The control changes the mode. A press on a layout uses it and goes back to the windows.
    void theModeAndTheLayoutChange()
    {
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("mode: \"tiling\"")));
        scene.settle();
        QObject* map = mapOf(scene);
        QVERIFY(map);
        QVERIFY(press(scene, QStringLiteral("Snapping")));
        QCOMPARE(map->property("mode").toString(), QStringLiteral("snapping"));
        map->setProperty("page", QStringLiteral("menu"));
        scene.settle();
        QVERIFY(press(scene, QStringLiteral("Columns")));
        QCOMPARE(map->property("layoutName").toString(), QStringLiteral("Columns"));
        QCOMPARE(map->property("page").toString(), QStringLiteral("windows"));
    }

    // The strip follows a change of its direction.
    void theStripTurnsWithTheScreen()
    {
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral("mode: \"scrolling\"; current: 2; screenAt: 0.84; selected: 2")));
        scene.settle();
        QObject* map = mapOf(scene);
        QVERIFY(map);
        map->setProperty("vertical", true);
        QTRY_COMPARE(shown(scene),
                     (QStringList{QStringLiteral("away@0:arrowUp"), QStringLiteral("away@1:arrowUp"),
                                  QStringLiteral("away@5:arrowDown")}));
    }

    // The bar of a long list is in the margin of the panel, so it covers no row.
    void theBarIsInTheMargin()
    {
        QmlScene scene;
        QVERIFY(load(scene, longList()));
        scene.settle();
        QQuickItem* names = scene.item(QStringLiteral("names"));
        QQuickItem* bar = scene.item(QStringLiteral("namesBar"));
        QVERIFY(names && bar);
        const QRectF list = names->mapRectToScene(names->boundingRect());
        const QRectF margin = bar->mapRectToScene(bar->boundingRect());
        QCOMPARE(margin.left(), list.right());
        QCOMPARE(margin.top(), list.top());
        QCOMPARE(margin.height(), list.height());
    }

private:
    static QString longList()
    {
        return QStringLiteral(
            "workspaces: [{ name: \"\", windows: Array.from({ length: 12 }, () => ({ icon: \"globe\", "
            "title: \"Firefox\" })) }]");
    }
    // The MapPanel, which a test changes.
    static QObject* mapOf(const QmlScene& scene)
    {
        QQuickItem* names = scene.item(QStringLiteral("names"));
        return names ? qmlContext(names)->objectForName(QStringLiteral("root")) : nullptr;
    }
    // The picture of the window or the empty zone at a place of the map.
    static QQuickItem* tile(const QmlScene& scene, int index)
    {
        for (QQuickItem* item : QmlScene::withProperty(scene.window()->contentItem(), "chosen")) {
            if (item->property("index").toInt() == index)
                return item;
        }
        return nullptr;
    }
    // The number of places that show the ring of the keyboard focus.
    static int focusRings(const QmlScene& scene)
    {
        int count = 0;
        for (const QQuickItem* item : QmlScene::descendants(scene.window()->contentItem()))
            count += item->objectName() == QLatin1String("placeFocus") && item->isVisible();
        return count;
    }
    // Presses the visible item that has this text.
    static bool press(const QmlScene& scene, const QString& text)
    {
        const QList<QQuickItem*> items = QmlScene::withProperty(scene.window()->contentItem(), "text");
        for (QQuickItem* item : items) {
            if (item->property("text").toString() == text) {
                scene.click(item);
                return true;
            }
        }
        return false;
    }
    static bool load(QmlScene& scene, const QString& panel)
    {
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QString source = QStringLiteral(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                function changed(workspace, changes) {
                    return SamplePlacement.workspaces.map((entry, at) => at !== workspace ? entry : {
                        name: entry.name,
                        windows: entry.windows.map((window, index) => Object.assign({}, window, changes[index]))
                    });
                }

                // The last window needs the user.
                function makeUrgent(map) {
                    map.workspaces = map.workspaces.map(entry => ({
                        name: entry.name,
                        windows: entry.windows.map((window, at) => Object.assign({}, window, {
                            urgent: at === entry.windows.length - 1
                        }))
                    }));
                }

                width: 640
                height: 700

                MapPanel {
                    PANEL
                }
            }
        )");
        source.replace(QLatin1String("PANEL"), panel);
        return scene.load(source.toUtf8());
    }
    static QStringList shown(const QmlScene& scene)
    {
        static const QStringList names{
            QStringLiteral("urgentWindow"),  QStringLiteral("urgentRow"),       QStringLiteral("urgentWorkspace"),
            QStringLiteral("away"),          QStringLiteral("screen"),          QStringLiteral("noPicture"),
            QStringLiteral("zone"),          QStringLiteral("tabTarget"),       QStringLiteral("dragCard"),
            QStringLiteral("workspaceCard"), QStringLiteral("workspaceTarget"), QStringLiteral("noLayouts"),
            QStringLiteral("namesBar"),      QStringLiteral("layoutsBar")};
        QStringList out;
        const QList<QQuickItem*> items = QmlScene::descendants(scene.window()->contentItem());
        for (QQuickItem* item : items) {
            QString name = item->objectName();
            if (!item->isVisible() || !names.contains(name))
                continue;
            for (QQuickItem* owner = item; owner; owner = owner->parentItem()) {
                const QVariant index = owner->property("index");
                if (index.isValid()) {
                    name += QLatin1Char('@') + index.toString();
                    break;
                }
            }
            if (item->objectName() == QLatin1String("away"))
                name += QLatin1Char(':') + item->property("name").toString();
            else if (item->objectName() == QLatin1String("zone"))
                name += QLatin1Char(':') + item->property("label").toString()
                    + (item->property("active").toBool() ? QStringLiteral(" active") : QString());
            out.append(name);
        }
        out.sort();
        return out;
    }
};

QTEST_MAIN(TestWindowMap)
#include "test_window_map.moc"
