// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The Size and position tab of Screens. The user moves a screen in the map, and the rows are for the selected screen.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]
    property string selected: "DP-1"

    readonly property var screens: variant === "many" ? _many : _three
    // Three screens, and two above them.
    readonly property var _many: _three.concat([
        {
            "name": "DP-3",
            "mode": "1080p, 60 Hz",
            "x": 0.23,
            "y": -0.7,
            "w": 0.28,
            "h": 0.68
        },
        {
            "name": "DP-4",
            "mode": "1080p, 60 Hz",
            "x": 0.53,
            "y": -0.7,
            "w": 0.28,
            "h": 0.68
        }
    ])
    readonly property var _three: [
        {
            "name": "HDMI-A-1",
            "mode": "1080p, 60 Hz",
            "x": 0,
            "y": 0.16,
            "w": 0.28,
            "h": 0.68
        },
        {
            "name": "DP-1",
            "mode": "1440p, 165 Hz",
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

    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: root.variant === "many" ? 280 : 184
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

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "screens"
        tab: "Size and position"
        variant: root.variant
        modules: root.modules
        modes: root.modes
        screen: root.selected
        screens: ["All screens"].concat(root.screens.map(screen => screen.name))
        onScreenPicked: name => root.selected = name
        values: {
            const screen = root.screens.find(screen => screen.name === root.selected) ?? root.screens[0];
            const small = screen.mode.startsWith("1080p");
            return {
                "Resolution and refresh rate": {
                    // A screen with one mode has no other value.
                    "changed": small ? undefined : 1,
                    "options": small ? ["1920 × 1080, " + screen.mode.split(", ")[1]] : ["2560 × 1440, 165 Hz", "2560 × 1440, 60 Hz", "1920 × 1080, 165 Hz"]
                },
                "Primary screen": {
                    "options": ["DP-1"].concat(root.screens.map(screen => screen.name).filter(name => name !== "DP-1"))
                },
                "Shows": {
                    "options": ["Its own picture"].concat(root.screens.filter(other => other !== screen).map(other => "The picture of " + other.name))
                }
            };
        }
    }
}
