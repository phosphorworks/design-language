// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// Screen arrangement and controls for each screen in the Size and position tab of Screens.
Column {
    id: root

    property string variant
    property string tab
    property string selected: "DP-1"

    readonly property var screens: [
        {
            "name": "HDMI-A-1",
            "mode": "60 Hz",
            "x": 0,
            "y": 0.16,
            "w": 0.28,
            "h": 0.68
        },
        {
            "name": "DP-1",
            "mode": "1440p, 144 Hz",
            "x": 0.3,
            "y": 0,
            "w": 0.42,
            "h": 0.84
        },
        {
            "name": "DP-2",
            "mode": "1080p, 120 Hz",
            "x": 0.74,
            "y": 0.1,
            "w": 0.26,
            "h": 0.56
        }
    ]

    spacing: Metrics.gapSection

    Item {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: Math.max(profileRow.implicitHeight, identifyButton.implicitHeight)

        Row {
            id: profileRow

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.gap

            ComboBox {
                anchors.verticalCenter: parent.verticalCenter
                width: 200
                model: ["Docked (3 screens)", "Laptop only", "Desk single"]
                currentIndex: 0
                Accessible.name: "Screen profile"
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                text: "Save profile"
            }
        }

        Button {
            id: identifyButton

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            flat: true
            text: "Identify"
        }
    }

    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 184
        radius: Metrics.radiusCard
        color: Theme.card

        ScreenMap {
            anchors.fill: parent
            anchors.margins: Metrics.space16
            label: "Screen arrangement"
            current: root.selected
            onPicked: name => root.selected = name
            screens: root.screens.map(screen => ({
                        "name": screen.name,
                        "caption": screen.mode,
                        "x": screen.x * 3200,
                        "y": screen.y * 1000,
                        "width": screen.w * 3200,
                        "height": screen.h * 1000,
                        "windows": []
                    }))
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: root.selected

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Resolution and refresh rate"

                ComboBox {
                    width: 230
                    model: ["2560 × 1440 at 144 Hz", "2560 × 1440 at 120 Hz", "1920 × 1080 at 144 Hz"]
                    currentIndex: 0
                    Accessible.name: "Resolution and refresh rate"
                }
            }

            SettingRow {
                text: "Scale"

                Slider {
                    from: 100
                    to: 300
                    stepSize: 25
                    value: 125
                    suffix: "%"
                    Accessible.name: "Scale"
                }
            }

            SettingRow {
                text: "Rotation"

                Segmented {
                    label: "Rotation"
                    options: [
                        {
                            "value": "0",
                            "text": "0°"
                        },
                        {
                            "value": "90",
                            "text": "90°"
                        },
                        {
                            "value": "180",
                            "text": "180°"
                        },
                        {
                            "value": "270",
                            "text": "270°"
                        }
                    ]
                    value: "0"
                }
            }

            SettingRow {
                text: "Variable refresh rate"

                Segmented {
                    label: "Variable refresh rate"
                    options: [
                        {
                            "value": "off",
                            "text": "Off"
                        },
                        {
                            "value": "fullscreen",
                            "text": "Fullscreen"
                        },
                        {
                            "value": "on",
                            "text": "Always"
                        }
                    ]
                    value: "fullscreen"
                }
            }

            SettingRow {
                text: "Allow tearing in fullscreen"

                Switch {
                    checked: false
                    Accessible.name: "Allow tearing in fullscreen"
                }
            }

            SettingRow {
                text: "Main screen"

                Switch {
                    checked: root.selected === "DP-1"
                    Accessible.name: "Main screen"
                }
            }
        }
    }
}
