// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Shell

// The desktop with its icons, the bar and one window that floats above the icons. The icons and the
// menus work: right-click the wallpaper or an icon.
DesktopIcons {
    id: scene

    property bool fill: true
    readonly property var _window: ({
            "title": "North coast",
            "focused": true,
            "floating": true,
            "x": 0.4,
            "y": 0.2,
            "w": 0.45,
            "h": 0.6
        })

    inset: Metrics.screenInset
    topInset: Metrics.screenInset + Metrics.barHeight + 2 * Metrics.surfaceGap
    selected: ["North coast.png"]

    // The window keeps the pointer from the icons below it.
    MouseArea {
        anchors.fill: browser
        acceptedButtons: Qt.AllButtons
    }

    WindowFrame {
        id: browser

        x: Math.round(scene.width * 0.4)
        y: Math.round(scene.height * 0.2)
        width: Math.round(scene.width * 0.45)
        height: Math.round(scene.height * 0.6)
        icon: "globe"
        title: "Browser"
        focused: true

        // The sample picture is for a small window, so it is larger here. Its edge is outside
        // the window.
        WindowPicture {
            x: -scale
            y: -scale
            width: parent.width / scale + 2
            height: parent.height / scale + 2
            scale: 3
            transformOrigin: Item.TopLeft
            radius: 0
            kind: "browser"
        }
    }

    BarStrip {
        width: parent.width
        app: "Browser"
        appIcon: "globe"
        layoutMode: "off"
        workspaces: [
            {
                "name": "",
                "windows": [scene._window]
            },
            {
                "name": "",
                "windows": []
            }
        ]
    }
}
