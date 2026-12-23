// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// All rows of the settings, by page or by page and tab. A setting is in one place here, and each desktop and each
// story takes it from here. Thus the same setting has the same name, control, unit and default on each page.
QtObject {
    readonly property var pages: Object.assign({}, PlacementRows.pages, LookRows.pages, SystemRows.pages, AppRows.pages)

    // The first entry is the value for all screens.
    readonly property var screens: ["All screens", "DP-1", "DP-2", "HDMI-A-1"]

    // The placement modes. A new mode is one more entry here, and one more column or line on each page that shows
    // them. `installed` is false for a mode that comes from a package that is not there.
    readonly property var modes: [
        {
            "id": "snapping",
            "text": "Snapping"
        },
        {
            "id": "tiling",
            "text": "Tiling"
        },
        {
            "id": "scrolling",
            "text": "Scrolling"
        }
    ]
}
