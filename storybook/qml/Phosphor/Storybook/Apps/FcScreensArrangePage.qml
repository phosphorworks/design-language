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

    Row {
        spacing: Metrics.gap

        ComboBox {
            anchors.verticalCenter: parent.verticalCenter
            width: 200
            model: ["Default (saved outputs)", "Desk Dock", "Laptop"]
            Accessible.name: "Active display profile"
        }

        TextField {
            height: Metrics.controlHeight
            anchors.verticalCenter: parent.verticalCenter
            width: 150
            placeholderText: "Profile name"
            Accessible.name: "Profile name"
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            text: "Save profile"
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            flat: true
            text: "Arrange horizontally"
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

    PzSettingsPage {
        width: parent.width
        variant: root.variant
        content: PhosphorPages.outputs(root.selected)
    }
}
