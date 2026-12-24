// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Checks the marks of the window map in each state. render_stories.py finds a QML warning, but not a
// mark that is absent or on the wrong window.

#include <DesignFonts.h>
#include <QmlScene.h>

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
    }

    // `marks` has each mark that shows, as "name" or "name:value", in the order of the names.
    void marks_data()
    {
        QTest::addColumn<QString>("panel");
        QTest::addColumn<QStringList>("marks");

        const QString urgent = QStringLiteral("workspaces: changed(%1, { 1: { urgent: true } })");
        QTest::newRow("no state") << QString() << QStringList();
        QTest::newRow("urgent window") << urgent.arg(0)
                                       << QStringList{QStringLiteral("urgentRow"), QStringLiteral("urgentWindow")};
        QTest::newRow("urgent on a different workspace")
            << urgent.arg(1) << QStringList{QStringLiteral("urgentWorkspace")};
        QTest::newRow("minimized") << QStringLiteral("workspaces: changed(0, { 2: { minimized: true } })")
                                   << QStringList{QStringLiteral("away:minimize")};
        QTest::newRow("urgent and minimized")
            << QStringLiteral("workspaces: changed(0, { 2: { minimized: true, urgent: true } })")
            << QStringList{QStringLiteral("away:minimize"), QStringLiteral("urgentRow")};
        QTest::newRow("off the screen") << QStringLiteral(
            "mode: \"scrolling\"; current: 2; screenAt: 0.84; selected: 2")
                                        << QStringList{QStringLiteral("away:arrowLeft"),
                                                       QStringLiteral("away:arrowLeft"),
                                                       QStringLiteral("away:arrowRight")};
        QTest::newRow("off the screen, a strip that goes down")
            << QStringLiteral("mode: \"scrolling\"; vertical: true; current: 2; screenAt: 0.84; selected: 2")
            << QStringList{QStringLiteral("away:arrowDown"), QStringLiteral("away:arrowUp"),
                           QStringLiteral("away:arrowUp")};
        QTest::newRow("the strip moved") << QStringLiteral("mode: \"scrolling\"; current: 2; selected: 3")
                                         << QStringList{QStringLiteral("away:arrowRight"),
                                                        QStringLiteral("away:arrowRight"),
                                                        QStringLiteral("away:arrowRight"), QStringLiteral("screen")};
        QTest::newRow("no live picture") << QStringLiteral("workspaces: changed(0, { 0: { picture: false } })")
                                         << QStringList{QStringLiteral("noPicture")};
        QTest::newRow("drag to a zone") << QStringLiteral("mode: \"snapping\"; emptyZones: 1; dragged: 0; dropAt: 3")
                                        << QStringList{QStringLiteral("dragCard"), QStringLiteral("zone:1"),
                                                       QStringLiteral("zone:2"), QStringLiteral("zone:3"),
                                                       QStringLiteral("zone:4 active")};
        QTest::newRow("drag to a window") << QStringLiteral("dragged: 0; dropAt: 2")
                                          << QStringList{QStringLiteral("dragCard"), QStringLiteral("zone: active")};
        QTest::newRow("drag to a tab") << QStringLiteral(
            "mode: \"scrolling\"; current: 1; dragged: 0; dropAt: 1; dropAsTab: true")
                                       << QStringList{QStringLiteral("dragCard"), QStringLiteral("tabTarget"),
                                                      QStringLiteral("zone: active")};
        QTest::newRow("drag to a workspace")
            << QStringLiteral("dragged: 0; dropWorkspace: 1")
            << QStringList{QStringLiteral("workspaceCard"), QStringLiteral("workspaceTarget")};
        QTest::newRow("placement off, layouts")
            << QStringLiteral("mode: \"off\"; page: \"menu\"") << QStringList{QStringLiteral("noLayouts")};
        QTest::newRow("no layouts") << QStringLiteral("page: \"menu\"; layoutNames: []")
                                    << QStringList{QStringLiteral("noLayouts")};
        QTest::newRow("no layouts in the scrolling mode")
            << QStringLiteral("page: \"menu\"; mode: \"scrolling\"") << QStringList();
        QTest::newRow("a long list") << QStringLiteral(
            "workspaces: [{ name: \"\", windows: Array.from({ length: 12 }, () => ({ icon: \"globe\", "
            "title: \"Firefox\" })) }]")
                                     << QStringList{QStringLiteral("namesBar")};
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

    // The bar of a long list is in the margin of the panel, so it covers no row.
    void theBarIsInTheMargin()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     QStringLiteral("workspaces: [{ name: \"\", windows: Array.from({ length: 12 }, () => ({ icon: "
                                    "\"globe\", title: \"Firefox\" })) }]")));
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
            if (name == QLatin1String("away"))
                name += QLatin1Char(':') + item->property("name").toString();
            else if (name == QLatin1String("zone"))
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
