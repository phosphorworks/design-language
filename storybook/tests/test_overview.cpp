// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Checks the keys, the size of the workspaces and the red dots of the overview.

#include <DesignFonts.h>
#include <QmlScene.h>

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

    void allWorkspacesFitOrTheRowScrolls_data()
    {
        QTest::addColumn<int>("width");
        QTest::addColumn<int>("height");
        QTest::addColumn<int>("count");
        QTest::addColumn<bool>("scrolls");
        QTest::newRow("one") << 1280 << 720 << 1 << false;
        QTest::newRow("four") << 1280 << 720 << 4 << false;
        QTest::newRow("ten") << 1280 << 720 << 10 << true;
        QTest::newRow("ten, wide") << 3440 << 1440 << 10 << false;
        QTest::newRow("four, upright") << 720 << 1280 << 4 << false;
        QTest::newRow("ten, upright") << 720 << 1280 << 10 << true;
    }

    void allWorkspacesFitOrTheRowScrolls()
    {
        QFETCH(int, width);
        QFETCH(int, height);
        QFETCH(int, count);
        QFETCH(bool, scrolls);
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.sample(" + QByteArray::number(count) + ")", width, height));
        QCOMPARE(scene.item(QStringLiteral("row"))->property("interactive").toBool(), scrolls);
        // The selected workspace is more than two times as wide as the other ones, and all is on the screen.
        const QQuickItem* const windows = scene.item(QStringLiteral("windows"));
        QVERIFY(windows->width() > width * 0.4);
        const QQuickItem* const placement = scene.item(QStringLiteral("placement"));
        QVERIFY(placement->mapToScene(QPointF(0, placement->height())).y() <= height);
    }

    // A workspace out of view has its dot on the bar of the row. A workspace in view has it only at its corner.
    void theBarTellsAWorkspaceOutOfView()
    {
        QmlScene scene;
        QVERIFY(load(scene,
                     "workspaces: { const all = SamplePlacement.sample(10); all[8] = Object.assign({}, all[8], "
                     "{ \"windows\": all[8].windows.map(w => Object.assign({}, w, { \"urgent\": true })) }); "
                     "return all; }"));
        const auto marks = [&scene] {
            int shown = 0;
            const auto all = QmlScene::withProperty(scene.item(QStringLiteral("rowBar")), "before");
            for (const QQuickItem* const mark : all) {
                shown += mark->isVisible() ? 1 : 0;
            }
            return shown;
        };
        QCOMPARE(marks(), 1);
        scene.root()->setProperty("current", 7);
        scene.settle();
        QCOMPARE(marks(), 0);
    }

    // The message does not move the mode away from the pointer, and "Dismiss" gives the focus back to the mode.
    void theMessageOfARefusedModeKeepsTheModeInPlace()
    {
        QmlScene scene;
        QVERIFY(load(scene, "workspaces: SamplePlacement.workspaces; refusal: overviewWindow.refusal"));
        QQuickItem* const placement = scene.item(QStringLiteral("placement"));
        QQuickItem* const message = scene.item(QStringLiteral("refusal"));
        QVERIFY(!message->isVisible());
        const QPointF before = placement->mapToScene(QPointF());
        scene.root()->setProperty("refusal", QStringLiteral("Tiling is off for this screen"));
        scene.settle();
        QVERIFY(message->isVisible());
        QVERIFY(message->mapToScene(QPointF(0, message->height())).y() <= before.y());
        QVERIFY(qAbs(placement->mapToScene(QPointF()).y() - before.y()) <= 1);
        QVERIFY(QMetaObject::invokeMethod(message, "dismissed"));
        scene.settle();
        QVERIFY(!message->isVisible());
        QVERIFY(placement->hasActiveFocus());
    }

private:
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
