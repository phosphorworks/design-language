// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The selector that opens when the user moves a window to the edge of the screen. It shows each
// layout, and the user puts the window on a zone of one of them. The zone below the pointer has
// the accent color.
//
// On a scrolling screen, `strip` shows the columns of the strip. The user puts the window on a
// column, or on the line between two columns. `insert` is the position of that line, and a value
// below 0 shows no line.
Surface {
    id: root

    property var layouts: PlacementSamples.layouts.slice(0, 4)
    property string current: "main"
    // The layout and the zone below the pointer.
    property string hover: "columns"
    property int zone: 2
    property bool locked: false
    property bool strip: false
    property int insert: -1
    // The column that gets the window as a tab, from 0. A value below 0 selects no column.
    property int column: -1
    property var columns: [1, 2, 1]

    padding: Metrics.pad
    width: implicitWidth
    height: implicitHeight

    Row {
        visible: !root.strip
        spacing: Metrics.space4

        Repeater {
            model: root.strip ? [] : root.layouts

            LayoutCard {
                required property var modelData

                previewWidth: 132
                text: modelData.name
                zones: PlacementSamples.preview(modelData.zones, modelData.id === root.hover && !locked ? [root.zone] : [], true)
                current: modelData.id === root.current
                locked: root.locked && modelData.id !== root.current
            }
        }
    }

    // The columns of the strip. A column with two windows shows the two.
    Row {
        visible: root.strip && root.columns.length > 0
        spacing: Metrics.space10

        Repeater {
            model: root.strip ? root.columns : []

            Item {
                id: column

                required property int index
                required property int modelData

                width: 84
                height: 104

                Column {
                    anchors.fill: parent
                    spacing: Metrics.space2

                    Repeater {
                        model: column.modelData

                        // The column below the pointer gets the window. It has the highlight
                        // of a zone in the previews: a tint and an edge of the accent.
                        Rectangle {
                            width: column.width
                            height: (column.height - (column.modelData - 1) * Metrics.space2) / column.modelData
                            radius: Metrics.radiusInner
                            color: column.index === root.column ? Theme.tint(Theme.accent, 0.32) : Theme.field
                            border.width: column.index === root.column ? Metrics.focusWidth : Metrics.lineWidth
                            border.color: column.index === root.column ? Theme.accent : Theme.line
                        }
                    }
                }

                // The line between two columns: the window becomes a column at this position.
                Rectangle {
                    x: -Metrics.space10 / 2 - width / 2
                    width: 3
                    height: parent.height
                    radius: width / 2
                    visible: column.index === root.insert
                    color: Theme.accent
                }
            }
        }
    }

    // A strip with no column. The frame is the place for the first window.
    ZoneFrame {
        visible: root.strip && root.columns.length === 0
        width: visible ? 200 : 0
        height: visible ? 104 : 0
        radius: Metrics.radiusControl
        active: root.column === 0

        Icon {
            anchors.centerIn: parent
            name: "plus"
            size: Metrics.iconLarge
            color: parent.active ? Theme.text : Theme.muted
        }
    }
}
