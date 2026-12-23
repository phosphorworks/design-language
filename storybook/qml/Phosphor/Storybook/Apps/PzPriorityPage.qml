// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// An order that the user sets. The content is Priority: the layouts that the shortcut for the next
// layout goes through, in order. One page has the order of each placement mode.
Column {
    id: root

    property string variant
    property string mode: "snapping"

    readonly property var orders: ({
            "snapping": ["Wide left", "Columns", "Focus", "Grid", "Streaming"],
            "tiling": ["Binary Split", "Master + Stack", "Spiral", "Columns", "Monocle"],
            "scrolling": ["Thirds", "Halves", "One wide column"]
        })

    spacing: Metrics.space20

    Segmented {
        label: "Placement"
        options: [
            {
                "value": "snapping",
                "text": "Snapping"
            },
            {
                "value": "tiling",
                "text": "Tiling"
            },
            {
                "value": "scrolling",
                "text": "Scrolling"
            }
        ]
        value: root.mode
        onPicked: value => root.mode = value
    }

    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: list.implicitHeight + 2 * Metrics.space8
        radius: Metrics.radiusCard
        color: Theme.card

        ReorderList {
            id: list

            x: Metrics.space8
            y: Metrics.space8
            width: parent.width - 2 * Metrics.space8
            numbered: true
            model: root.orders[root.mode].map(name => ({
                        "id": name,
                        "text": name,
                        "icon": root.mode === "snapping" ? "zones" : root.mode
                    }))
        }
    }

    Button {
        text: "Reset to Default Order"
    }
}
