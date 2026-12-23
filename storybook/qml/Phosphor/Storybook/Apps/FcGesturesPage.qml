// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The gestures of Phosphor. The picture shows the action of each corner and each edge of the screen, and the first
// row changes the selected one.
Column {
    id: root

    property string variant
    property string tab
    property string selectedCorner: "top-left"
    // The action that the user selected for a corner or an edge, by its id. No entry is None.
    property var actions: ({})

    // `x` and `y` are the position on the screen, from 0 to 1.
    readonly property var corners: [
        {
            "id": "top-left",
            "position": "Top-left hot corner",
            "x": 0,
            "y": 0
        },
        {
            "id": "top",
            "position": "Top screen edge",
            "x": 0.5,
            "y": 0
        },
        {
            "id": "top-right",
            "position": "Top-right hot corner",
            "x": 1,
            "y": 0
        },
        {
            "id": "left",
            "position": "Left screen edge",
            "x": 0,
            "y": 0.5
        },
        {
            "id": "right",
            "position": "Right screen edge",
            "x": 1,
            "y": 0.5
        },
        {
            "id": "bottom-left",
            "position": "Bottom-left hot corner",
            "x": 0,
            "y": 1
        },
        {
            "id": "bottom",
            "position": "Bottom screen edge",
            "x": 0.5,
            "y": 1
        },
        {
            "id": "bottom-right",
            "position": "Bottom-right hot corner",
            "x": 1,
            "y": 1
        }
    ]
    readonly property var current: corners.find(corner => corner.id === selectedCorner)

    spacing: Metrics.gapSection

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Screen edges and hot corners"

        Rectangle {
            width: parent.width
            height: 152
            radius: Metrics.radiusCard
            color: Theme.card

            Rectangle {
                id: screenFrame

                anchors.centerIn: parent
                width: 340
                height: 112
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Repeater {
                    model: root.corners

                    T.AbstractButton {
                        id: cornerButton

                        required property var modelData
                        readonly property bool selected: root.selectedCorner === modelData.id
                        readonly property string cornerAction: root.actions[modelData.id] ?? "None"

                        x: Metrics.space8 + modelData.x * (screenFrame.width - width - 2 * Metrics.space8)
                        y: Metrics.space8 + modelData.y * (screenFrame.height - height - 2 * Metrics.space8)
                        implicitWidth: label.implicitWidth + 2 * Metrics.space12
                        implicitHeight: Metrics.targetMin
                        onClicked: root.selectedCorner = modelData.id

                        Accessible.name: modelData.position + ", " + cornerAction
                        Accessible.description: selected ? qsTr("Selected") : ""

                        background: Rectangle {
                            radius: Metrics.radiusControl
                            color: cornerButton.selected ? Theme.tint(Theme.accent, 0.16) : cornerButton.hovered ? Theme.track : Theme.field
                            border.width: cornerButton.selected ? Metrics.focusWidth : Metrics.lineWidth
                            border.color: cornerButton.selected ? Theme.accent : Theme.line

                            Behavior on color {
                                Tint {}
                            }

                            FocusRing {
                                target: cornerButton
                                around: parent.radius
                            }
                        }

                        contentItem: Text {
                            id: label

                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: cornerButton.cornerAction
                            color: cornerButton.selected ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: cornerButton.selected ? Metrics.weightStrong : Metrics.weightBody
                        }
                    }
                }
            }
        }

        SettingGroup {
            width: parent.width

            SettingRow {
                text: root.current.position

                ComboBox {
                    model: PhosphorPages.cornerActions
                    currentIndex: Math.max(0, PhosphorPages.cornerActions.indexOf(root.actions[root.selectedCorner] ?? "None"))
                    onActivated: index => {
                        root.actions = Object.assign({}, root.actions, {
                            [root.selectedCorner]: PhosphorPages.cornerActions[index]
                        });
                        // The control writes its index, so the page connects it to the corner again.
                        currentIndex = Qt.binding(() => Math.max(0, PhosphorPages.cornerActions.indexOf(root.actions[root.selectedCorner] ?? "None")));
                    }
                    Accessible.name: root.current.position
                }
            }

            SettingRow {
                text: "Hot-corner activation delay"

                Slider {
                    from: 0
                    to: 2000
                    stepSize: 50
                    value: 150
                    suffix: "ms"
                    Accessible.name: "Hot-corner activation delay"
                }
            }

            SettingRow {
                text: "Hot-corner push-back barrier"

                Slider {
                    from: 0
                    to: 64
                    stepSize: 2
                    value: 8
                    suffix: "px"
                    Accessible.name: "Hot-corner push-back barrier"
                }
            }

            SettingRow {
                text: "Drag-and-drop edge workspace switch"

                Switch {
                    checked: true
                    Accessible.name: "Drag-and-drop edge workspace switch"
                }
            }

            SettingRow {
                text: "Drag-and-drop edge delay"

                Slider {
                    from: 100
                    to: 2000
                    stepSize: 50
                    value: 450
                    suffix: "ms"
                    Accessible.name: "Drag-and-drop edge delay"
                }
            }
        }
    }

    PzSettingsPage {
        width: parent.width
        variant: root.variant
        content: PhosphorPages.pages["gestures/Swipes and corners"]
    }
}
