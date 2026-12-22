// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The placement of the current workspace, as a small picture of its windows. The chip opens the
// overview. No word tells the mode: the name of the chip gives it to a screen reader.
BarChip {
    id: root

    property var windows: []
    property string mode: "tiling" // snapping, tiling, scrolling, off
    readonly property var _modes: ({
            "snapping": "Snapping",
            "tiling": "Tiling",
            "scrolling": "Scrolling",
            "off": "Off"
        })

    text: "Overview, placement: " + _modes[mode]

    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 18

        LayoutPreview {
            anchors.fill: parent
            windowColor: root.ink
            windows: SamplePlacement.arrange(root.windows, root.mode)
        }

        // A workspace with no window is an empty screen.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            visible: root.windows.length === 0
            radius: 2
            color: "transparent"
            border.width: Metrics.lineWidth
            border.color: root.ink
        }
    }
}
