// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Presses the rows of the quick settings. A render is one frame, so render_stories.py cannot find a
// defect in a press.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QQuickStyle>

class TestQuickPanel : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    // "Follow system" uses the mode of the theme at the press, and each change after it. "Dark" and
    // "Light" do not change with the theme.
    void followSystemUsesTheTheme()
    {
        QmlScene scene;
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Design
            import Phosphor.Storybook.Shell

            Window {
                property alias mode: panel.colorMode
                property alias dark: panel.darkMode
                property string scheme: "dark"

                width: 420
                height: 700

                Binding {
                    target: Theme
                    property: "scheme"
                    value: scheme
                }

                QuickPanel {
                    id: panel
                    page: "darkmode"
                }
            }
        )"));

        QVERIFY(press(scene, QStringLiteral("Light")));
        QCOMPARE(scene.value("mode").toString(), QStringLiteral("light"));
        QCOMPARE(scene.value("dark").toBool(), false);

        QVERIFY(press(scene, QStringLiteral("Follow system")));
        QCOMPARE(scene.value("mode").toString(), QStringLiteral("system"));
        QCOMPARE(scene.value("dark").toBool(), true);
        scene.root()->setProperty("scheme", QStringLiteral("light"));
        QCOMPARE(scene.value("dark").toBool(), false);
        scene.root()->setProperty("scheme", QStringLiteral("dark"));
        QCOMPARE(scene.value("dark").toBool(), true);

        QVERIFY(press(scene, QStringLiteral("Dark")));
        scene.root()->setProperty("scheme", QStringLiteral("light"));
        QCOMPARE(scene.value("mode").toString(), QStringLiteral("dark"));
        QCOMPARE(scene.value("dark").toBool(), true);
    }

    // A time turns the setting on until its end. The clock then turns it off.
    void aTimeEnds_data()
    {
        QTest::addColumn<QString>("page");
        QTest::newRow("do not disturb") << QStringLiteral("quiet");
        QTest::newRow("keep awake") << QStringLiteral("awake");
    }
    void aTimeEnds()
    {
        QFETCH(QString, page);
        QmlScene scene;
        QVERIFY(loadTimer(scene, page, page));
        QCOMPARE(scene.value("on").toBool(), false);
        QCOMPARE(checkedRow(scene), QString());

        // The clock is 10:24.
        QVERIFY(press(scene, QStringLiteral("1 hour")));
        QCOMPARE(scene.value("on").toBool(), true);
        QCOMPARE(scene.value("end").toString(), QStringLiteral("11:24"));
        QCOMPARE(checkedRow(scene), QStringLiteral("1 hour"));
        scene.root()->setProperty("clock", 11 * 60 + 23);
        QCOMPARE(scene.value("on").toBool(), true);

        // A new time starts at the press.
        QVERIFY(press(scene, QStringLiteral("30 minutes")));
        QCOMPARE(scene.value("end").toString(), QStringLiteral("11:53"));
        scene.root()->setProperty("clock", 11 * 60 + 24);
        QCOMPARE(scene.value("on").toBool(), true);
        scene.root()->setProperty("clock", 11 * 60 + 53);
        QCOMPARE(scene.value("on").toBool(), false);
        QCOMPARE(checkedRow(scene), QString());

        QVERIFY(press(scene, QStringLiteral("Until I turn it off")));
        QCOMPARE(scene.value("on").toBool(), true);
        QCOMPARE(scene.value("end").toString(), QString());

        // A command can give a time that the page does not offer.
        scene.root()->setProperty("clock", 10 * 60 + 24);
        scene.root()->setProperty("start", 10 * 60 + 24);
        scene.root()->setProperty("time", QStringLiteral("45"));
        QCOMPARE(checkedRow(scene), QStringLiteral("Until 11:09"));
    }

    // The tile turns the setting on with no end, also after a time that ended.
    void theTileHasNoEnd_data()
    {
        aTimeEnds_data();
    }
    void theTileHasNoEnd()
    {
        QFETCH(QString, page);
        QmlScene scene;
        QVERIFY(loadTimer(scene, page, QStringLiteral("main")));
        scene.root()->setProperty("time", QStringLiteral("60"));

        const QString name =
            page == QLatin1String("quiet") ? QStringLiteral("Do not disturb") : QStringLiteral("Keep awake");
        QQuickItem* tile = nullptr;
        const QList<QQuickItem*> tiles = QmlScene::withProperty(scene.window()->contentItem(), "moreLabel");
        for (QQuickItem* item : tiles) {
            if (item->property("moreLabel").toString() == name)
                tile = item;
        }
        QVERIFY(tile);
        scene.click(tile);
        QCOMPARE(scene.value("on").toBool(), true);
        QCOMPARE(scene.value("end").toString(), QString());
        QCOMPARE(tile->property("text").toString(), name);
        scene.root()->setProperty("time", QStringLiteral("60"));
        QCOMPARE(tile->property("text").toString(), QStringLiteral("Until 11:24"));
        scene.click(tile);
        QCOMPARE(scene.value("on").toBool(), false);
    }

private:
    // The panel with a setting that can end, "quiet" or "awake", and the page that shows.
    static bool loadTimer(QmlScene& scene, const QString& setting, const QString& page)
    {
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QString source = QStringLiteral(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                property alias on: panel.SETTING
                property alias time: panel.SETTINGTime
                property alias start: panel.SETTINGStart
                property alias end: panel.SETTINGEnd
                property alias clock: panel.clock

                width: 420
                height: 700

                QuickPanel {
                    id: panel
                    page: "PAGE"
                }
            }
        )");
        source.replace(QLatin1String("SETTING"), setting).replace(QLatin1String("PAGE"), page);
        return scene.load(source.toUtf8());
    }
    // The text of the row with a check, or no text.
    static QString checkedRow(const QmlScene& scene)
    {
        QStringList texts;
        const QList<QQuickItem*> rows = QmlScene::withProperty(scene.window()->contentItem(), "selected");
        for (QQuickItem* row : rows) {
            if (row->isVisible() && row->property("selected").toBool())
                texts.append(row->property("text").toString());
        }
        return texts.join(QLatin1Char('|'));
    }
    static bool press(const QmlScene& scene, const QString& text)
    {
        // Only a row has `selected` and this text. The text item in the row does not have `selected`.
        const QList<QQuickItem*> rows = QmlScene::withProperty(scene.window()->contentItem(), "selected");
        for (QQuickItem* row : rows) {
            if (row->property("text").toString() == text) {
                scene.click(row);
                return true;
            }
        }
        return false;
    }
};

QTEST_MAIN(TestQuickPanel)

#include "test_quick_panel.moc"
