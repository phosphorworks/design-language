// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The wallpaper, a page of the Lambent module. The map of the screens is at the top: the user
// selects a screen, and the pictures below are for that screen. A picture is a press, with no
// dialog. The variant "colors" gives each screen the same picture.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    property bool all: variant === "colors"
    // The two colors of each picture stand for the picture.
    readonly property var pictures: [[Theme.purple, Theme.cyan], [Theme.blue, Theme.purple], [Theme.rose, Theme.amber], [Theme.green, Theme.cyan], [Theme.amber, Theme.rose], [Theme.cyan, Theme.blue]]

    spacing: Metrics.gapSection

    ScreenMap {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 150
        label: "Screen"
        current: root.all ? "" : "DP-1"
        screens: [
            {
                "name": "HDMI-A-1",
                "x": 0,
                "y": 180,
                "width": 1080,
                "height": 1920
            },
            {
                "name": "DP-1",
                "x": 1080,
                "y": 400,
                "width": 2560,
                "height": 1440
            }
        ]
    }

    PickerStrip {
        label: "Picture"
        current: 1
        model: root.pictures

        delegate: Rectangle {
            id: picture

            width: 96
            height: 60
            radius: Metrics.radiusInner

            gradient: Gradient {
                orientation: Gradient.Horizontal

                GradientStop {
                    position: 0
                    color: Theme.tint(picture.parent.modelData[0], 0.7)
                }

                GradientStop {
                    position: 1
                    color: Theme.tint(picture.parent.modelData[1], 0.5)
                }
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)

        SettingRow {
            text: "Picture from a file"

            Button {
                text: "Select"
                Accessible.name: "Select a picture from a file"
            }
        }

        SettingRow {
            text: "Same picture on all screens"

            Switch {
                checked: root.all
                onToggled: root.all = checked
                Accessible.name: "Same picture on all screens"
            }
        }
    }

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "wallpaper"
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }
}
