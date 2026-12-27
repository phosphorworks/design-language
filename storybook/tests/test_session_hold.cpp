// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// The dialog when an app or a program holds an action that ends the session: its text, and the way
// to it and back with the keyboard alone.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QQmlContext>
#include <QQuickStyle>

class TestSessionHold : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    // In the titles here, "<" and ">" are the characters that keep the direction of a name inside it.
    void theTitleNamesTheHolders_data()
    {
        QTest::addColumn<QString>("action");
        QTest::addColumn<QString>("holders");
        QTest::addColumn<QString>("title");
        QTest::addColumn<QString>("reason");

        const QString logOut = QStringLiteral("Log out");
        const QString restart = QStringLiteral("Restart");
        const QString none;
        QTest::newRow("an app") << logOut << QStringLiteral("[{name: 'Notes'}]")
                                << QStringLiteral("<Notes> has unsaved work") << none;
        QTest::newRow("two apps") << logOut << QStringLiteral("[{name: 'Notes'}, {name: 'Mail'}]")
                                  << QStringLiteral("<Notes> and 1 more app have unsaved work") << none;
        QTest::newRow("an app with a reason")
            << logOut << QStringLiteral("[{name: 'Burner', reason: 'Writes a disc'}]")
            << QStringLiteral("<Burner> is blocking the logout") << QStringLiteral("Writes a disc");
        QTest::newRow("a program without a reason")
            << QStringLiteral("Shut down") << QStringLiteral("[{name: 'Backup', system: true}]")
            << QStringLiteral("<Backup> is blocking the shutdown") << none;
        QTest::newRow("a program and two apps")
            << restart << QStringLiteral("[{name: 'Updater', system: true}, {name: 'Notes'}, {name: 'Mail'}]")
            << QStringLiteral("<Updater> and 2 more apps are blocking the restart") << none;
        QTest::newRow("a program among the others")
            << restart
            << QStringLiteral("[{name: 'Updater', system: true}, {name: 'Backup', system: true}, {name: 'Notes'}]")
            << QStringLiteral("<Updater> and 2 others are blocking the restart") << none;
        QTest::newRow("an app without a name") << logOut << QStringLiteral("[{name: '  ', reason: ' '}]")
                                               << QStringLiteral("An app has unsaved work") << none;
        QTest::newRow("a program without a name") << restart << QStringLiteral("[{system: true}]")
                                                  << QStringLiteral("A program is blocking the restart") << none;
        QTest::newRow("line breaks") << restart << QStringLiteral("[{name: 'A\\n\\nB', reason: 'C\\n\\n\\nD'}]")
                                     << QStringLiteral("<A B> is blocking the restart") << QStringLiteral("C D");
        QTest::newRow("letters that do not show")
            << restart << QStringLiteral("[{name: 'No\\u202Etes\\u200B', reason: '\\u2066C\\u0007'}]")
            << QStringLiteral("<Notes> is blocking the restart") << QStringLiteral("C");
        QTest::newRow("a name that does not show")
            << logOut << QStringLiteral("[{name: '\\u200B\\u200D\\u202E\\u3164'}]")
            << QStringLiteral("An app has unsaved work") << none;
        // A letter that needs two units of the text stays whole at the limit.
        QTest::newRow("long texts") << restart
                                    << QStringLiteral("[{name: '\U0001F600'.repeat(80), reason: 'r'.repeat(2000)}]")
                                    << QStringLiteral("<") + QStringLiteral("\U0001F600").repeated(59)
                + QStringLiteral("…> is blocking the restart")
                                    << QString(199, QLatin1Char('r')) + QStringLiteral("…");
    }
    void theTitleNamesTheHolders()
    {
        QFETCH(QString, action);
        QFETCH(QString, holders);
        QFETCH(QString, title);
        title.replace(QLatin1Char('<'), QChar(0x2068)).replace(QLatin1Char('>'), QChar(0x2069));
        QFETCH(QString, reason);

        QmlScene scene;
        QString source = QStringLiteral(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                property alias heading: hold.title
                property alias reason: hold.text

                width: 420
                height: 400

                SessionHold {
                    id: hold
                    action: "ACTION"
                    holders: HOLDERS
                }
            }
        )");
        source.replace(QLatin1String("ACTION"), action).replace(QLatin1String("HOLDERS"), holders);
        QVERIFY(load(scene, source));
        QCOMPARE(scene.value("heading").toString(), title);
        QCOMPARE(scene.value("reason").toString(), reason);
    }

    // The accessible description has the reason, and then what Return does.
    void theDescriptionTellsWhatReturnDoes()
    {
        QmlScene scene;
        QVERIFY(loadAnswers(scene));
        QCOMPARE(scene.value("spoken").toString(), QStringLiteral("Press Return to cancel."));
        scene.root()->setProperty(
            "holders", QVariantList{QVariantMap{{QStringLiteral("reason"), QStringLiteral("Writes a disc")}}});
        QCOMPARE(scene.value("spoken").toString(), QStringLiteral("Writes a disc. Press Return to cancel."));
        scene.root()->setProperty(
            "holders", QVariantList{QVariantMap{{QStringLiteral("reason"), QStringLiteral("Writes a disc.")}}});
        QCOMPARE(scene.value("spoken").toString(), QStringLiteral("Writes a disc. Press Return to cancel."));
    }

    // "Anyway" runs only from a key on its own button.
    void onlyItsOwnButtonGoesOn()
    {
        QmlScene scene;
        QVERIFY(loadAnswers(scene));
        const auto answers = [&scene] {
            return std::pair(scene.value("anyway").toInt(), scene.value("cancel").toInt());
        };
        const auto focused = [&scene] {
            const QQuickItem* item = scene.window()->activeFocusItem();
            return item && item->property("visualFocus").toBool() ? item->objectName() : QString();
        };
        scene.key(Qt::Key_Space);
        QCOMPARE(answers(), std::pair(0, 0));
        scene.key(Qt::Key_Return);
        scene.key(Qt::Key_Enter);
        scene.key(Qt::Key_Escape);
        QCOMPARE(answers(), std::pair(0, 3));

        // Tab reaches both buttons, and `visualFocus` shows the ring.
        scene.key(Qt::Key_Tab);
        QCOMPARE(focused(), QStringLiteral("accept"));
        scene.key(Qt::Key_Escape);
        QCOMPARE(answers(), std::pair(0, 4));
        scene.key(Qt::Key_Return);
        QCOMPARE(answers(), std::pair(1, 4));
        scene.key(Qt::Key_Space);
        QCOMPARE(answers(), std::pair(2, 4));

        scene.key(Qt::Key_Tab);
        QCOMPARE(focused(), QStringLiteral("reject"));
        scene.key(Qt::Key_Return);
        scene.key(Qt::Key_Space);
        QCOMPARE(answers(), std::pair(2, 6));
    }

    void theKeyboardAloneIsEnough_data()
    {
        QTest::addColumn<int>("key");
        QTest::newRow("escape") << int(Qt::Key_Escape);
        QTest::newRow("return") << int(Qt::Key_Return);
    }
    void theKeyboardAloneIsEnough()
    {
        QFETCH(int, key);
        QmlScene scene;
        QVERIFY(load(scene, QStringLiteral(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                property alias panel: desktop.panel
                property alias overlay: desktop.overlay

                width: 1300
                height: 800

                DesktopScene {
                    id: desktop
                    anchors.fill: parent
                }
            }
        )")));
        scene.root()->setProperty("panel", QStringLiteral("power"));
        QQuickItem* restart = nullptr;
        QTRY_VERIFY((restart = button(scene, QStringLiteral("Restart"))));
        restart->forceActiveFocus(Qt::TabFocusReason);

        scene.key(Qt::Key_Space);
        QCOMPARE(scene.value("overlay").toString(), QString());
        scene.key(Qt::Key_Space);
        QCOMPARE(scene.value("overlay").toString(), QStringLiteral("hold"));
        QCOMPARE(scene.value("panel").toString(), QString());

        scene.key(key);
        QCOMPARE(scene.value("overlay").toString(), QString());
        QQuickItem* focused = scene.window()->activeFocusItem();
        QVERIFY(focused);
        QCOMPARE(focused->objectName(), QStringLiteral("powerChip"));
    }

private:
    static bool load(QmlScene& scene, const QString& source)
    {
        // The storybook gives this object. A still picture has no animations.
        scene.engine().rootContext()->setContextProperty(QStringLiteral("Session"),
                                                         QVariantMap{{QStringLiteral("capture"), true}});
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        return scene.load(source.toUtf8());
    }
    // The dialog with the keyboard, and a count of each answer.
    static bool loadAnswers(QmlScene& scene)
    {
        return load(scene, QStringLiteral(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                property int anyway: 0
                property int cancel: 0
                property alias holders: hold.holders
                property string spoken: hold.Accessible.description

                width: 420
                height: 400

                SessionHold {
                    id: hold
                    holders: [{name: "Notes"}]
                    onAccepted: ++anyway
                    onRejected: ++cancel
                    Component.onCompleted: forceActiveFocus()
                }
            }
        )"));
    }
    // The visible button of the row with this text.
    static QQuickItem* button(const QmlScene& scene, const QString& text)
    {
        const QList<QQuickItem*> rows = QmlScene::withProperty(scene.window()->contentItem(), "tabStop");
        for (QQuickItem* row : rows) {
            if (row->property("text").toString() != text)
                continue;
            const QList<QQuickItem*> buttons = QmlScene::withProperty(row, "visualFocus");
            return buttons.isEmpty() ? nullptr : buttons.first();
        }
        return nullptr;
    }
};

QTEST_MAIN(TestSessionHold)
#include "test_session_hold.moc"
