// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// A new rule. The first step selects a starting point. The second step is the editor of the rule, and
// PzRulesPage has the same editor.
Item {
    id: root

    property var modules: ["placement", "plasmazones"]
    property string start: "Float an app"

    implicitHeight: content.y + content.height + Metrics.gapSection + buttons.height

    component Start: T.AbstractButton {
        id: start

        required property var modelData
        width: (parent.width - Metrics.gap) / 2
        height: words.height + 2 * Metrics.space12
        checkable: true
        checked: root.start === modelData[0]
        onClicked: {
            root.start = modelData[0];
            // The click writes `checked`, so the tile connects it to the page again.
            checked = Qt.binding(() => root.start === modelData[0]);
        }

        Accessible.role: Accessible.RadioButton
        Accessible.name: modelData[0]
        Accessible.description: modelData[1]

        background: Rectangle {
            radius: Metrics.radiusCard
            color: Theme.card
            border.width: start.checked ? 1.5 : 0
            border.color: Theme.accent

            FocusRing {
                target: start
                around: parent.radius
            }
        }

        Column {
            id: words

            x: Metrics.padCard
            y: Metrics.space12
            width: parent.width - 2 * Metrics.padCard

            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: start.modelData[0]
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textRow
                font.weight: Metrics.weightStrong
            }

            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: start.modelData[1]
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }
        }
    }

    Stepper {
        id: steps

        steps: ["Starting point", "Conditions and actions"]
        current: 0
    }

    Column {
        id: content

        anchors.top: steps.bottom
        anchors.topMargin: Metrics.gapSection
        width: Math.min(parent.width, Metrics.pageWidth)
        spacing: Metrics.gapSection

        SettingSection {
            text: "Quick start"

            Flow {
                width: parent.width
                spacing: Metrics.gap

                Repeater {
                    model: [["Layout for a screen", "One screen always has the layout that you select."], ["Algorithm for a screen", "One screen always tiles with the algorithm that you select."], ["App in a zone", "The windows of an app open in a zone."], ["App on a screen", "The windows of an app open on a screen."], ["Float an app", "The windows of an app float."], ["Leave an app alone", "No mode places the windows of an app."]]

                    Start {}
                }
            }
        }

        SettingSection {
            text: "Or start with a condition"

            Flow {
                width: parent.width
                spacing: Metrics.gap

                Repeater {
                    model: [["Screen", "A mode or a layout for a screen."], ["Workspace", "A mode or a layout for a workspace."], ["Activity", "A mode or a layout for an activity of Plasma."], ["App", "The place, the look or the behavior of the windows of an app."], ["Animation", "The duration, the curve or the effect of an animation."], ["Empty", "All, any or none of the conditions that you add."]].filter(start => start[0] !== "Activity" || root.modules.includes("plasmazones"))

                    Start {}
                }
            }
        }
    }

    Row {
        id: buttons

        anchors.right: content.right
        anchors.top: content.bottom
        anchors.topMargin: Metrics.gapLoose
        spacing: Metrics.gap

        Button {
            text: "Cancel"
            flat: true
        }

        Button {
            text: "Next"
            highlighted: true
        }
    }
}
