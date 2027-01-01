// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// Checks the heading of the calendar in more than one language. render_stories.py uses one language only.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QLocale>
#include <QQuickStyle>
#include <QScopeGuard>

class TestCalendar : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
    }

    // Polish has a different form of the month with a day: "14 października".
    void theHeadingHasTheMonthWithoutADay_data()
    {
        QTest::addColumn<QLocale>("locale");
        QTest::addColumn<QString>("heading");

        QTest::newRow("English") << QLocale(QLocale::English, QLocale::UnitedStates) << QStringLiteral("October 2026");
        QTest::newRow("German") << QLocale(QLocale::German, QLocale::Germany) << QStringLiteral("Oktober 2026");
        QTest::newRow("Polish") << QLocale(QLocale::Polish, QLocale::Poland) << QStringLiteral("październik 2026");
    }
    void theHeadingHasTheMonthWithoutADay()
    {
        QFETCH(QLocale, locale);
        const auto restore = qScopeGuard([before = QLocale()] {
            QLocale::setDefault(before);
        });
        QLocale::setDefault(locale);

        QmlScene scene;
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Shell

            Window {
                width: 420
                height: 700

                CalendarPanel {
                    today: new Date(2026, 9, 14)
                }
            }
        )"));
        const QList<QQuickItem*> headers = QmlScene::withProperty(scene.window()->contentItem(), "canGoBack");
        QCOMPARE(headers.size(), 1);
        QTEST(headers.first()->property("text").toString(), "heading");
    }
};

QTEST_MAIN(TestCalendar)

#include "test_calendar.moc"
