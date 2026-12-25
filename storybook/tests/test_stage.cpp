// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Checks the cards of the stage with the keyboard. render_stories.py cannot tell that a part of the
// focus ring is absent.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QQmlContext>
#include <QQuickStyle>

class TestStage : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    // Workspace 2 has six windows, so its cards do not fit. The list clips them, and a card that comes into
    // view must bring its whole ring.
    void theRingOfACardIsNotCut()
    {
        QmlScene scene;
        QVERIFY(loadStage(scene));
        QQuickItem* const list = scene.item(QStringLiteral("cards"));
        QVERIFY(list);
        const int count = list->property("count").toInt();
        QCOMPARE(count, 6);
        QVERIFY(list->clip());

        QCOMPARE(list->property("contentX"), list->property("originX"));
        QQuickItem* const first = cardAt(list, 0);
        QVERIFY(first);
        first->forceActiveFocus(Qt::TabFocusReason);
        checkRing(scene, list, 0);
        // To the last card and back.
        for (int at = 1; at < count; ++at) {
            scene.key(Qt::Key_Tab);
            checkRing(scene, list, at);
        }
        for (int at = count - 2; at >= 0; --at) {
            scene.key(Qt::Key_Tab, Qt::ShiftModifier);
            checkRing(scene, list, at);
        }
    }

    // Shift+Tab from the control below the cards goes to the last card, also while the list is at its start.
    void shiftTabGoesToTheLastCard()
    {
        QmlScene scene;
        QVERIFY(loadStage(scene));
        QQuickItem* const list = scene.item(QStringLiteral("cards"));
        QVERIFY(list);
        const int count = list->property("count").toInt();
        QCOMPARE(count, 6);
        QQuickItem* placement = nullptr;
        for (QQuickItem* item : QmlScene::withProperty(scene.window()->contentItem(), "label")) {
            if (item->property("label").toString() == QLatin1String("Placement")) {
                placement = item;
            }
        }
        QVERIFY(placement);
        QCOMPARE(list->property("contentX"), list->property("originX"));

        placement->forceActiveFocus(Qt::TabFocusReason);
        for (int at = count - 1; at >= 0; --at) {
            scene.key(Qt::Key_Tab, Qt::ShiftModifier);
            checkRing(scene, list, at);
            if (QTest::currentTestFailed()) {
                return;
            }
        }
    }

private:
    // The stage with placement off, on workspace 2.
    static bool loadStage(QmlScene& scene)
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
                width: 900
                height: 520

                Stage {
                    anchors.fill: parent
                    mode: "off"
                    current: 2
                }
            }
        )");
        if (loaded) {
            scene.settle();
        }
        return loaded;
    }

    static QQuickItem* cardAt(QQuickItem* list, int at)
    {
        QQuickItem* card = nullptr;
        QMetaObject::invokeMethod(list, "itemAtIndex", Q_RETURN_ARG(QQuickItem*, card), Q_ARG(int, at));
        return card;
    }

    static void checkRing(const QmlScene& scene, QQuickItem* list, int at)
    {
        scene.settle();
        QQuickItem* const card = cardAt(list, at);
        QVERIFY2(card && card->hasActiveFocus(), qPrintable(QStringLiteral("card %1 has no focus").arg(at)));
        const QList<QQuickItem*> rings = QmlScene::withProperty(card, "around");
        QCOMPARE(rings.size(), 1);
        const QRectF ring = rings.first()->mapRectToItem(list, rings.first()->boundingRect());
        const QRectF shown = list->boundingRect();
        QVERIFY2(shown.contains(ring),
                 qPrintable(QStringLiteral("card %1: the ring goes from %2 to %3, and the list to %4")
                                .arg(at)
                                .arg(ring.left())
                                .arg(ring.right())
                                .arg(shown.right())));
    }
};

QTEST_MAIN(TestStage)
#include "test_stage.moc"
