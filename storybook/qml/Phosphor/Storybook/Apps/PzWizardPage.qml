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

    property string variant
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

        steps: ["Starting point", "Configure"]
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
                    model: [["Set a layout on a monitor", "Pick a snapping layout to use on one monitor."], ["Set a tiling algorithm on a monitor", "Pick a tiling algorithm to use on one monitor."], ["Open an app in a zone", "Snap one application's windows into a chosen zone when they open."], ["Open an app on a monitor", "Send one application's windows to a chosen monitor when they open."], ["Float an app", "Keep one application's windows floating instead of tiled."], ["Exclude an app from placement", "Keep one application's windows out of tiling, snapping, and scrolling."]]

                    Start {}
                }
            }
        }

        SettingSection {
            text: "Or start from scratch"

            Flow {
                width: parent.width
                spacing: Metrics.gap

                Repeater {
                    model: [["Monitor", "Assign a layout or engine to a monitor context."], ["Desktop", "Assign a layout or engine to a virtual desktop."], ["Activity", "Assign a layout or engine to a Plasma activity."], ["Application", "Float, exclude or tweak windows of a specific app."], ["Animation", "Override duration, curve or shader for an animation event."], ["Custom", "Build a composite AND / OR / NOT match expression."]]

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
