// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dock and the apps, a page of the Lambent module. The dock is a surface of its own for the
// apps. The row of apps in the bar is a widget of the bar, and the Bar page adds it. The two show
// the same apps. Thus the pinned apps, the apps that show and the marks of an app are one
// setting for the two. The variant "on" shows the page with the dock on.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    spacing: Metrics.gapSection

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "dock"
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Pinned apps"

        trailing: Button {
            text: "Pin an app"
        }

        ReorderList {
            width: parent.width
            model: [
                {
                    "id": "afterglow",
                    "text": "Afterglow",
                    "icon": "terminal"
                },
                {
                    "id": "firefox",
                    "text": "Firefox",
                    "icon": "globe"
                },
                {
                    "id": "files",
                    "text": "Files",
                    "icon": "folder"
                },
                {
                    "id": "messages",
                    "text": "Messages",
                    "icon": "chat"
                }
            ]
        }
    }
}
