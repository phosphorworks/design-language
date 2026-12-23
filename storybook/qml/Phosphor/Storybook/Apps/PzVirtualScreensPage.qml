// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The split of one monitor into virtual screens. The picture has the shape of the monitor. The
// user moves a divider to change the size of two screens. The presets are small pictures of
// splits.
Item {
    id: root

    property string variant

    readonly property bool grid: variant === "grid"
    // The left edge, the top edge, the width and the height of each screen, from 0 to 1.
    readonly property var regions: grid ? [
        {
            "name": "Top-Left",
            "x": 0,
            "y": 0,
            "w": 0.5,
            "h": 0.5
        },
        {
            "name": "Top-Right",
            "x": 0.5,
            "y": 0,
            "w": 0.5,
            "h": 0.5
        },
        {
            "name": "Bottom-Left",
            "x": 0,
            "y": 0.5,
            "w": 0.5,
            "h": 0.5
        },
        {
            "name": "Bottom-Right",
            "x": 0.5,
            "y": 0.5,
            "w": 0.5,
            "h": 0.5
        }
    ] : [
        {
            "name": "Main",
            "x": 0,
            "y": 0,
            "w": 0.6,
            "h": 1
        },
        {
            "name": "Side",
            "x": 0.6,
            "y": 0,
            "w": 0.4,
            "h": 1
        }
    ]
    readonly property var presets: [[[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]], [[0, 0, 0.6, 1], [0.6, 0, 0.4, 1]], [[0, 0, 0.333, 1], [0.333, 0, 0.334, 1], [0.667, 0, 0.333, 1]], [[0, 0, 0.4, 1], [0.4, 0, 0.2, 1], [0.6, 0, 0.4, 1]], [[0, 0, 1, 0.5], [0, 0.5, 1, 0.5]], [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]]
    readonly property int currentPreset: grid ? 5 : 1

    Column {
        id: left

        width: 470
        spacing: Metrics.space16

        Segmented {
            label: "Monitor"
            options: [
                {
                    "value": "DP-1",
                    "text": "DP-1"
                },
                {
                    "value": "DP-2",
                    "text": "DP-2"
                },
                {
                    "value": "HDMI-A-1",
                    "text": "HDMI-A-1"
                }
            ]
            value: "DP-1"
        }

        Rectangle {
            id: monitor

            width: parent.width
            height: Math.round(width * 9 / 21)
            radius: Metrics.radiusCard
            color: Theme.field

            Repeater {
                model: root.regions

                Rectangle {
                    required property var modelData

                    x: modelData.x * monitor.width + Metrics.space4
                    y: modelData.y * monitor.height + Metrics.space4
                    width: modelData.w * monitor.width - 2 * Metrics.space4
                    height: modelData.h * monitor.height - 2 * Metrics.space4
                    radius: Metrics.radiusControl
                    color: Theme.tint(Theme.accent, 0.16)
                    border.width: Metrics.lineWidth
                    border.color: Theme.tint(Theme.accent, 0.6)

                    Column {
                        anchors.centerIn: parent
                        spacing: Metrics.space2

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.name
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightStrong
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Math.round(modelData.w * 3440) + " × " + Math.round(modelData.h * 1440)
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }

            SplitHandle {
                x: (root.grid ? 0.5 : 0.6) * monitor.width - width / 2
                anchors.verticalCenter: parent.verticalCenter
                label: "Divider between the columns"
            }

            SplitHandle {
                visible: root.grid
                orientation: Qt.Horizontal
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0.5 * monitor.height - height / 2
                label: "Divider between the rows"
            }
        }

        PickerStrip {
            label: "Split"
            current: root.currentPreset
            model: root.presets

            delegate: Item {
                id: picture

                width: 62
                height: 36

                Repeater {
                    model: picture.parent.modelData

                    Rectangle {
                        required property var modelData

                        x: modelData[0] * picture.width + 1
                        y: modelData[1] * picture.height + 1
                        width: modelData[2] * picture.width - 2
                        height: modelData[3] * picture.height - 2
                        radius: Metrics.radiusInner
                        color: picture.parent.selected ? Theme.tint(Theme.accent, 0.45) : Theme.track
                    }
                }
            }
        }
    }

    Column {
        anchors.left: left.right
        anchors.leftMargin: Metrics.space20
        anchors.right: parent.right
        spacing: Metrics.space20

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Columns"

                SpinBox {
                    from: 1
                    to: 10
                    value: 2
                    Accessible.name: "Columns"
                }
            }

            SettingRow {
                text: "Rows"

                SpinBox {
                    from: 1
                    to: 5
                    value: root.grid ? 2 : 1
                    Accessible.name: "Rows"
                }
            }
        }

        SettingGroup {
            width: parent.width

            Repeater {
                model: root.regions

                Item {
                    id: region

                    required property int index
                    required property var modelData

                    width: parent.width
                    height: Metrics.rowHeight

                    Rectangle {
                        width: parent.width
                        height: Metrics.lineWidth
                        color: Theme.line
                        visible: region.index > 0
                    }

                    TextField {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 140
                        height: Metrics.controlHeight
                        text: region.modelData.name
                        Accessible.name: "Name of screen " + (region.index + 1)
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: Math.round(region.modelData.w * 100) + (root.grid ? " × " + Math.round(region.modelData.h * 100) : "") + "%"
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }

        Row {
            spacing: Metrics.gap

            Button {
                text: "Equalize"
            }

            Button {
                flat: true
                text: "Remove Subdivisions"
            }
        }
    }
}
