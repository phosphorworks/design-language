// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// Screen corners, screen edges, and touchpad swipes for Phosphor.
Column {
    id: root

    property string variant
    property string tab
    property string selectedCorner: "top-left"

    readonly property var corners: [
        {
            "id": "top-left",
            "position": "Top left corner",
            "action": "Overview",
            "left": true,
            "top": true
        },
        {
            "id": "top-right",
            "position": "Top right corner",
            "action": "Off",
            "left": false,
            "top": true
        },
        {
            "id": "bottom-left",
            "position": "Bottom left corner",
            "action": "Off",
            "left": true,
            "top": false
        },
        {
            "id": "bottom-right",
            "position": "Bottom right corner",
            "action": "Peek desktop",
            "left": false,
            "top": false
        }
    ]

    spacing: Metrics.gapSection

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Screen corners and edges"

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

                        x: modelData.left ? Metrics.space8 : screenFrame.width - width - Metrics.space8
                        y: modelData.top ? Metrics.space8 : screenFrame.height - height - Metrics.space8
                        implicitWidth: label.implicitWidth + 2 * Metrics.space12
                        implicitHeight: Metrics.targetMin
                        onClicked: root.selectedCorner = modelData.id

                        Accessible.name: modelData.position + ", " + modelData.action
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
                            text: cornerButton.modelData.action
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
                text: "Switch workspace at screen edge during drag"

                Switch {
                    checked: true
                    Accessible.name: "Switch workspace at screen edge during drag"
                }
            }

            SettingRow {
                text: "Corner delay"

                Slider {
                    from: 0
                    to: 500
                    stepSize: 25
                    value: 150
                    suffix: "ms"
                    Accessible.name: "Corner delay"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Touchpad swipes"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Three-finger horizontal"

                ComboBox {
                    width: 230
                    model: ["Scroll strip", "Switch workspace", "Off"]
                    currentIndex: 0
                    Accessible.name: "Three-finger horizontal"
                }
            }

            SettingRow {
                text: "Three-finger vertical"

                ComboBox {
                    width: 230
                    model: ["Switch workspace", "Overview", "Off"]
                    currentIndex: 0
                    Accessible.name: "Three-finger vertical"
                }
            }

            SettingRow {
                text: "Four-finger vertical"

                ComboBox {
                    width: 230
                    model: ["Overview", "Show desktop", "Off"]
                    currentIndex: 0
                    Accessible.name: "Four-finger vertical"
                }
            }

            SettingRow {
                text: "Invert swipe direction"

                Switch {
                    checked: false
                    Accessible.name: "Invert swipe direction"
                }
            }
        }
    }
}
