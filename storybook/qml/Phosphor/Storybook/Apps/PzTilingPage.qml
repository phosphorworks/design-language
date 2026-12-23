// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The algorithm that tiles the windows of a screen. The picture above the group shows the result
// and changes with each control.
Column {
    id: root

    property string variant

    readonly property real ratio: master.value / 100
    readonly property int count: Math.round(most.value)
    readonly property var windows: {
        const list = [
            {
                "x": 0,
                "y": 0,
                "w": ratio,
                "h": 1,
                "focused": true
            }
        ];
        const stack = Math.max(1, count - 1);
        for (let i = 0; i < stack; ++i)
            list.push({
                "x": ratio,
                "y": i / stack,
                "w": 1 - ratio,
                "h": 1 / stack
            });
        return list;
    }

    spacing: Metrics.space20

    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 168
        radius: Metrics.radiusCard
        color: Theme.field

        LayoutPreview {
            anchors.centerIn: parent
            width: 256
            height: 144
            windows: root.windows
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Algorithm"

        trailing: Row {
            spacing: Metrics.space8

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: monitors.currentIndex > 0
                iconName: "restart"
                text: "Reset this monitor"
                onClicked: monitors.currentIndex = 0
            }

            ComboBox {
                id: monitors

                anchors.verticalCenter: parent.verticalCenter
                model: ["All Monitors", "DP-1", "DP-2", "HDMI-A-1"]
                currentIndex: root.variant === "monitor" ? 1 : 0
                Accessible.name: "Monitor of Algorithm"
            }
        }

        SettingGroup {
            width: parent.width

            // The default is Binary Split. The user selected Master + Stack, which has more controls.
            SettingRow {
                text: "Algorithm"
                modified: true

                ComboBox {
                    width: 200
                    model: ["Master + Stack", "Binary Split", "Spiral", "Centered Master", "None"]
                    Accessible.name: "Algorithm"
                }
            }

            SettingRow {
                text: "Master ratio"
                modified: root.variant === "changed"

                Slider {
                    id: master

                    from: 10
                    to: 90
                    stepSize: 5
                    value: root.variant === "changed" ? 70 : 50
                    suffix: "%"
                    Accessible.name: "Master ratio"
                }
            }

            SettingRow {
                text: "Max windows"

                Slider {
                    id: most

                    from: 1
                    to: 12
                    stepSize: 1
                    value: 5
                    Accessible.name: "Max windows"
                }
            }

            SettingRow {
                text: "Single window shape"

                ComboBox {
                    model: ["Fill the screen", "At most 16:9", "At most 21:9"]
                    Accessible.name: "Single window shape"
                }
            }

            SettingRow {
                text: "Ratio step size"

                Slider {
                    from: 1
                    to: 25
                    stepSize: 1
                    value: 5
                    suffix: "%"
                    Accessible.name: "Ratio step size"
                }
            }

            SettingRow {
                text: "Master count"

                Slider {
                    from: 1
                    to: 5
                    stepSize: 1
                    value: 1
                    Accessible.name: "Master count"
                }
            }
        }
    }

    PzSettingsPage {
        width: parent.width
        variant: root.variant
        page: "tiling-general"
    }
}
