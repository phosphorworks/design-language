// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// The pointer and the keys on the desktop icons. A render is one frame, so render_stories.py cannot find
// a defect in a press.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QQmlContext>
#include <QQuickStyle>

class TestDesktopIcons : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    void thePointerSelects()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        press(scene, icon(scene, "Projects"));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Projects")});
        press(scene, icon(scene, "Notes.txt"), Qt::LeftButton, Qt::ControlModifier);
        QCOMPARE(selected(scene).size(), 2);
        press(scene, Empty);
        QCOMPARE(selected(scene).size(), 0);
        QVERIFY(!desk(scene)->property("keys").toBool());
    }

    // The frame starts only on the empty desktop, and the keys then work on the icons in it.
    void aFrameSelects()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        item(scene, "other")->forceActiveFocus();
        drag(scene, QPoint(100, 5), QPoint(60, 200));
        QCOMPARE(selected(scene), (QStringList{QStringLiteral("Projects"), QStringLiteral("Notes.txt")}));
        scene.key(Qt::Key_Return);
        QCOMPARE(opened(scene).size(), 2);

        press(scene, Empty);
        drag(scene, icon(scene, "Projects"), QPoint(300, 300));
        QCOMPARE(selected(scene).size(), 0);
        drag(scene, InBar, QPoint(60, 60));
        QCOMPARE(selected(scene).size(), 0);
    }

    // The bar and a window are above the desktop.
    void aPressOnTheBarIsNotForTheDesktop()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        press(scene, icon(scene, "Projects"));
        press(scene, InBar);
        QCOMPARE(selected(scene).size(), 1);
        press(scene, InBar, Qt::RightButton);
        QVERIFY(!menuShown(scene));
    }

    // Tab shows the ring. The pointer, and a window that comes back, do not.
    void theRingIsForTheKeys()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        item(scene, "other")->forceActiveFocus();
        scene.key(Qt::Key_Tab);
        QVERIFY(ring(scene, "Projects"));
        // The keys use the icon with the ring, also when the user selected none.
        scene.key(Qt::Key_Return);
        QCOMPARE(opened(scene), QStringList{QStringLiteral("Projects")});
        scene.key(Qt::Key_Backtab, Qt::ShiftModifier);
        QVERIFY(item(scene, "other")->hasActiveFocus());
        QVERIFY(!ring(scene, "Projects"));

        press(scene, icon(scene, "Notes.txt"));
        QVERIFY(!ring(scene, "Notes.txt"));
        QQuickWindow second;
        second.show();
        second.requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(&second));
        scene.window()->requestActivate();
        QVERIFY(QTest::qWaitForWindowActive(scene.window()));
        QVERIFY(!ring(scene, "Notes.txt"));
        scene.key(Qt::Key_Down);
        QVERIFY(ring(scene, "North coast.png"));
    }

    // Left and Right keep the row.
    void theArrowsKeepTheRow()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        // Four rows: the second column has two icons.
        press(scene, icon(scene, "Notes.txt"));
        scene.key(Qt::Key_Left);
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Notes.txt")});
        scene.key(Qt::Key_Right);
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Trash")});
        scene.key(Qt::Key_Right);
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Trash")});
        scene.key(Qt::Key_Left);
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Notes.txt")});
        // The second column is shorter.
        scene.key(Qt::Key_End);
        scene.key(Qt::Key_Home);
        for (int i = 0; i < 3; ++i) {
            scene.key(Qt::Key_Down);
        }
        scene.key(Qt::Key_Right);
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Trash")});
    }

    void theFieldRenames()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        press(scene, icon(scene, "Notes.txt"));
        scene.key(Qt::Key_F2);
        scene.key(Qt::Key_Down);
        QCOMPARE(renaming(scene), QStringLiteral("Notes.txt"));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Notes.txt")});
        // A name that is not valid keeps the field, with the cause.
        scene.key(Qt::Key_Slash);
        scene.key(Qt::Key_Return);
        QCOMPARE(renaming(scene), QStringLiteral("Notes.txt"));
        QVERIFY(!icon(scene, "Notes.txt")->property("renameError").toString().isEmpty());
        scene.key(Qt::Key_Backspace);
        QVERIFY(icon(scene, "Notes.txt")->property("renameError").toString().isEmpty());
        scene.key(Qt::Key_Z);
        scene.key(Qt::Key_Return);
        QCOMPARE(renaming(scene), QString());
        QCOMPARE(selected(scene), QStringList{QStringLiteral("z.txt")});
        // The Return of the field does not open the icon. The next one does.
        QCOMPARE(opened(scene).size(), 0);
        scene.key(Qt::Key_Return);
        QCOMPARE(opened(scene), QStringList{QStringLiteral("z.txt")});
        // Alt and Return are for the properties.
        desk(scene)->setProperty("selected", QStringList{});
        scene.root()->setProperty("names", QStringList{});
        scene.key(Qt::Key_Return, Qt::AltModifier);
        QCOMPARE(opened(scene).size(), 0);
    }

    // Each way out of the field ends the rename, so that the keys work again.
    void aRenameEndsWithItsFocus()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        const auto start = [&] {
            press(scene, icon(scene, "Notes.txt"));
            scene.key(Qt::Key_F2);
            return renaming(scene) == QStringLiteral("Notes.txt");
        };
        QVERIFY(start());
        press(scene, icon(scene, "Projects"));
        QCOMPARE(renaming(scene), QString());
        scene.key(Qt::Key_Down);
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Notes.txt")});

        QVERIFY(start());
        press(scene, icon(scene, "Projects"), Qt::RightButton);
        QVERIFY(menuShown(scene));
        QCOMPARE(renaming(scene), QString());
        scene.key(Qt::Key_Escape);

        QVERIFY(start());
        drag(scene, QPoint(100, 5), QPoint(60, 200));
        QCOMPARE(renaming(scene), QString());

        QVERIFY(start());
        scene.key(Qt::Key_Tab);
        QTRY_COMPARE(renaming(scene), QString());
    }

    // A left press beside an open menu closes only the menu.
    void aPressBesideTheMenuClosesOnlyTheMenu()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        press(scene, icon(scene, "Projects"), Qt::RightButton);
        QVERIFY(menuShown(scene));
        press(scene, icon(scene, "Trash"));
        QVERIFY(!menuShown(scene));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Projects")});
        press(scene, icon(scene, "Trash"));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Trash")});
        // A right press beside it opens the menu of the icon there.
        press(scene, icon(scene, "Trash"), Qt::RightButton);
        QVERIFY(!menuEntry(scene, "empty").isEmpty());
        press(scene, icon(scene, "Projects"), Qt::RightButton);
        QVERIFY(menuShown(scene));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Projects")});
        QVERIFY(menuEntry(scene, "empty").isEmpty());
        scene.key(Qt::Key_Escape);
        press(scene, icon(scene, "Trash"));
        // A drag beside it draws no selection frame.
        scene.key(Qt::Key_Menu);
        drag(scene, Empty, QPoint(60, 60));
        QVERIFY(!menuShown(scene));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Trash")});
        scene.key(Qt::Key_Menu);
        QVERIFY(menuShown(scene));
        press(scene, Empty);
        QVERIFY(!menuShown(scene));
        QCOMPARE(selected(scene), QStringList{QStringLiteral("Trash")});
    }

    // The menu of several icons, and the keys, do only what applies to each icon.
    void theKeysFollowTheMenu()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        press(scene, icon(scene, "Projects"));
        scene.key(Qt::Key_A, Qt::ControlModifier);
        QCOMPARE(selected(scene).size(), 6);
        scene.key(Qt::Key_X, Qt::ControlModifier);
        QCOMPARE(desk(scene)->property("cut").toStringList().size(), 0);
        press(scene, icon(scene, "Trash"));
        scene.key(Qt::Key_F2);
        QCOMPARE(renaming(scene), QString());
        press(scene, icon(scene, "Notes.txt"));
        scene.key(Qt::Key_X, Qt::ControlModifier);
        QCOMPARE(desk(scene)->property("cut").toStringList(), QStringList{QStringLiteral("Notes.txt")});
    }

    // With no folder to show, the menu makes no file that the user cannot see.
    void aDesktopWithNoFolderHasOnlyTheMenu()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        desk(scene)->setProperty("problem", QStringLiteral("denied"));
        QCOMPARE(icon(scene, "Projects"), nullptr);
        press(scene, Empty, Qt::RightButton);
        QVERIFY(menuShown(scene));
        QCOMPARE(menuEntry(scene, "new").value(QStringLiteral("enabled")), QVariant(false));
        QCOMPARE(menuEntry(scene, "undo").value(QStringLiteral("enabled")), QVariant(false));
        QCOMPARE(menuEntry(scene, "selectAll").value(QStringLiteral("enabled")), QVariant(false));
        QCOMPARE(menuEntry(scene, "paste").value(QStringLiteral("enabled")), QVariant(false));
        QVERIFY(!menuEntry(scene, "displays").isEmpty());
        scene.key(Qt::Key_Escape);
        // The message is not the empty desktop.
        press(scene, QPoint(60, 36), Qt::RightButton);
        QVERIFY(!menuShown(scene));
    }

    // A file and the link of an app go to the trash together. The trash itself cannot.
    void aMixedSelectionCanGoToTheTrash()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        press(scene, icon(scene, "Notes.txt"));
        press(scene, icon(scene, "Browser"), Qt::LeftButton, Qt::ControlModifier);
        scene.key(Qt::Key_Menu);
        QVERIFY(!menuEntry(scene, "trash").isEmpty());
        QVERIFY(menuEntry(scene, "cut").isEmpty());
        scene.key(Qt::Key_Escape);
        press(scene, icon(scene, "Trash"), Qt::LeftButton, Qt::ControlModifier);
        scene.key(Qt::Key_Menu);
        QVERIFY(menuShown(scene));
        QVERIFY(menuEntry(scene, "trash").isEmpty());
    }

    // The field keeps the keyboard, and the keys select in the list.
    void theKeysPickAnApp()
    {
        QmlScene scene;
        QVERIFY(load(scene));
        QQuickItem* const picker = item(scene, "picker");
        picker->setVisible(true);
        picker->forceActiveFocus();
        scene.key(Qt::Key_Down);
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.value("app").toString(), QStringLiteral("Browser"));
        // Shift+Tab leaves the dialog, also when the card itself could take the focus.
        const QQuickItem* const field = scene.window()->activeFocusItem();
        scene.key(Qt::Key_Backtab, Qt::ShiftModifier);
        QVERIFY(scene.window()->activeFocusItem() != field);
        picker->forceActiveFocus();
        scene.key(Qt::Key_M);
        scene.key(Qt::Key_U);
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.value("app").toString(), QStringLiteral("Music"));
        // Nothing to take, and Escape clears the field before it closes the dialog.
        scene.key(Qt::Key_Z);
        scene.root()->setProperty("app", QString());
        scene.key(Qt::Key_Down);
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.value("app").toString(), QString());
        scene.key(Qt::Key_Escape);
        QVERIFY(!scene.value("canceled").toBool());
        scene.key(Qt::Key_Return);
        QCOMPARE(scene.value("app").toString(), QStringLiteral("Afterglow"));
        scene.key(Qt::Key_Escape);
        QVERIFY(scene.value("canceled").toBool());
    }

private:
    static constexpr QPoint Empty{500, 400};
    static constexpr QPoint InBar{600, 60};

    static bool load(QmlScene& scene)
    {
        // The wallpaper asks whether the storybook makes a capture.
        scene.engine().rootContext()->setContextProperty(QStringLiteral("Session"),
                                                         QVariantMap{{QStringLiteral("capture"), true}});
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        if (!scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                property var names: []
                property string app
                property bool canceled: false

                width: 800
                height: 500

                Item {
                    objectName: "other"
                    activeFocusOnTab: true
                }

                DesktopIcons {
                    objectName: "desk"
                    anchors.fill: parent
                    onOpened: list => names = list

                    Item {
                        x: 400
                        y: 40
                        width: 400
                        height: 40
                    }
                }

                DesktopAppPicker {
                    objectName: "picker"
                    visible: false
                    onPicked: name => app = name
                    onRejected: canceled = true
                }
            }
        )")) {
            return false;
        }
        scene.window()->requestActivate();
        return QTest::qWaitForWindowActive(scene.window());
    }

    static QQuickItem* item(const QmlScene& scene, const char* name)
    {
        return scene.item(QString::fromLatin1(name));
    }
    static QQuickItem* desk(const QmlScene& scene)
    {
        return item(scene, "desk");
    }
    static QStringList selected(const QmlScene& scene)
    {
        return desk(scene)->property("selected").toStringList();
    }
    static QStringList opened(const QmlScene& scene)
    {
        return scene.value("names").toStringList();
    }
    static QString renaming(const QmlScene& scene)
    {
        return desk(scene)->property("renaming").toString();
    }
    static bool ring(const QmlScene& scene, const char* name)
    {
        return icon(scene, name)->property("current").toBool();
    }
    static bool menuShown(const QmlScene& scene)
    {
        const QList<QQuickItem*> menus = QmlScene::withProperty(desk(scene), "openSubmenuIndex");
        return std::ranges::any_of(menus, [](QQuickItem* menu) {
            return menu->property("shown").toBool();
        });
    }
    static QVariantMap menuEntry(const QmlScene& scene, const char* id)
    {
        for (QQuickItem* const menu : QmlScene::withProperty(desk(scene), "openSubmenuIndex")) {
            const QVariantList entries = menu->property("items").toList();
            for (const QVariant& entry : entries) {
                if (entry.toMap().value(QStringLiteral("id")).toString() == QString::fromLatin1(id)) {
                    return entry.toMap();
                }
            }
        }
        return {};
    }
    static QQuickItem* icon(const QmlScene& scene, const char* name)
    {
        scene.settle();
        for (QQuickItem* candidate : QmlScene::withProperty(desk(scene), "dropTarget")) {
            if (candidate->property("entry").toMap().value(QStringLiteral("name")).toString()
                == QString::fromLatin1(name)) {
                return candidate;
            }
        }
        return nullptr;
    }

    static void press(const QmlScene& scene, QPoint at, Qt::MouseButton button = Qt::LeftButton,
                      Qt::KeyboardModifiers modifiers = {})
    {
        scene.settle();
        // Two steps, as with a real button: the events between them close a menu.
        QTest::mousePress(scene.window(), button, modifiers, at);
        QCoreApplication::processEvents();
        QTest::mouseRelease(scene.window(), button, modifiers, at);
        QCoreApplication::processEvents();
    }
    static void press(const QmlScene& scene, QQuickItem* target, Qt::MouseButton button = Qt::LeftButton,
                      Qt::KeyboardModifiers modifiers = {})
    {
        press(scene, scene.center(target), button, modifiers);
    }

    static void drag(const QmlScene& scene, QPoint from, QPoint to)
    {
        scene.settle();
        QTest::mousePress(scene.window(), Qt::LeftButton, {}, from);
        for (int step = 1; step <= 8; ++step) {
            QTest::mouseMove(scene.window(), from + (to - from) * step / 8);
        }
        QTest::mouseRelease(scene.window(), Qt::LeftButton, {}, to);
        QCoreApplication::processEvents();
    }
    static void drag(const QmlScene& scene, QQuickItem* from, QPoint to)
    {
        drag(scene, scene.center(from), to);
    }
};

QTEST_MAIN(TestDesktopIcons)
#include "test_desktop_icons.moc"
