// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

// The list of a parameter whose values have names, in the dialog of the effect parameters. A render presses nothing.

#include <DesignFonts.h>
#include <QmlScene.h>

#include <QAccessible>
#include <QQuickStyle>

class TestEffectDialog : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void initTestCase()
    {
        qmlRegisterType<PhosphorDesign::DesignFonts>("Phosphor.Design", 1, 0, "DesignFonts");
        QQuickStyle::setStyle(QStringLiteral("Phosphor.Style"));
        QAccessible::setActive(true);
    }

    void theListOfTheStyleChangesAndResets()
    {
        QmlScene scene;
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Apps

            Window {
                width: 700
                height: 700

                TerminalEffectDialog {
                    variant: "tabs"
                }
            }
        )"));
        const auto named = [&scene](const char* type, const QString& name) -> QQuickItem* {
            for (QQuickItem* const item : QmlScene::descendants(scene.window()->contentItem())) {
                if (!item->isVisible() || !item->inherits(type)) {
                    continue;
                }
                const QAccessibleInterface* const accessible = QAccessible::queryAccessibleInterface(item);
                if (accessible && accessible->text(QAccessible::Name) == name) {
                    return item;
                }
            }
            return nullptr;
        };
        const QString reset = QStringLiteral("Reset Phosphor tabs, Style");
        QQuickItem* const list = named("QQuickComboBox", QStringLiteral("Phosphor tabs, Style"));
        QVERIFY(list);
        QCOMPARE(list->property("displayText").toString(), QStringLiteral("Slide"));
        QVERIFY(!named("QQuickAbstractButton", reset));

        scene.click(list);
        auto* const popup = list->property("popup").value<QObject*>();
        QVERIFY(popup);
        QTRY_VERIFY(popup->property("opened").toBool());
        QStringList texts;
        QQuickItem* fade = nullptr;
        for (QQuickItem* const item : QmlScene::descendants(popup->property("contentItem").value<QQuickItem*>())) {
            if (item->inherits("QQuickItemDelegate")) {
                texts << item->property("text").toString();
                fade = texts.last() == QStringLiteral("Fade") ? item : fade;
            }
        }
        QCOMPARE(texts, (QStringList{QStringLiteral("Slide"), QStringLiteral("Fade")}));
        scene.click(fade);
        QTRY_VERIFY(!popup->property("visible").toBool());
        QCOMPARE(list->property("displayText").toString(), QStringLiteral("Fade"));

        QQuickItem* const button = named("QQuickAbstractButton", reset);
        QVERIFY(button);
        scene.click(button);
        QCOMPARE(list->property("displayText").toString(), QStringLiteral("Slide"));
        QVERIFY(!named("QQuickAbstractButton", reset));
    }

    void theVariantListOpensTheList()
    {
        QmlScene scene;
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-design/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_COMPONENTS_DIR "/libs/phosphor-style/qml"));
        scene.engine().addImportPath(QStringLiteral(STORYBOOK_SOURCE_DIR "/storybook/qml"));
        QVERIFY(scene.load(R"(
            import QtQuick
            import Phosphor.Storybook.Apps

            Window {
                width: 700
                height: 700

                TerminalEffectDialog {
                    variant: "list"
                }
            }
        )"));
        QTRY_COMPARE(scene.openPopups().size(), 1);
    }
};

QTEST_MAIN(TestEffectDialog)
#include "test_effect_dialog.moc"
