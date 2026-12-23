// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Two screens, one selected"

        ScreenMap {
            width: 420
            height: 150
            label: "Screens"
            current: "DP-1"
            screens: [
                {
                    "name": "DP-1",
                    "caption": "Snapping",
                    "x": 0,
                    "y": 0,
                    "width": 2560,
                    "height": 1440,
                    "windows": [
                        {
                            "x": 0,
                            "y": 0,
                            "w": 0.6,
                            "h": 1
                        },
                        {
                            "x": 0.6,
                            "y": 0,
                            "w": 0.4,
                            "h": 1
                        }
                    ]
                },
                {
                    "name": "DP-2",
                    "caption": "Tiling",
                    "x": 2560,
                    "y": 180,
                    "width": 1920,
                    "height": 1080
                }
            ]
        }
    }

    Variant {
        name: "A screen that stands on its side"

        ScreenMap {
            width: 420
            height: 190
            label: "Screens"
            current: "HDMI-A-1"
            screens: [
                {
                    "name": "HDMI-A-1",
                    "x": 0,
                    "y": 0,
                    "width": 1080,
                    "height": 1920
                },
                {
                    "name": "DP-1",
                    "x": 1080,
                    "y": 240,
                    "width": 3440,
                    "height": 1440
                }
            ]
        }
    }

    Variant {
        name: "One screen"

        ScreenMap {
            width: 260
            height: 150
            label: "Screens"
            current: "eDP-1"
            screens: [
                {
                    "name": "eDP-1",
                    "x": 0,
                    "y": 0,
                    "width": 1920,
                    "height": 1200
                }
            ]
        }
    }
}
