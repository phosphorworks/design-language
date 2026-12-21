// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The picker that a shortcut opens: each layout that the screen can use. The arrow keys move the
// cursor, and Enter takes the layout below the cursor. The cursor is keyboard focus, so its card has
// the focus ring. The check mark is on the layout that the screen uses.
//
// The title is the name of the list. The last card takes the layout away from the screen. With
// `locked`, the user cannot take a different layout. The title then has a lock, and each other
// card is dim.
Surface {
    id: root

    property string current: "main"
    // The layout below the cursor of the arrow keys.
    property string cursor: "grid"
    property bool locked: false
    property string title: "Layouts"
    property var layouts: PlacementSamples.layouts
    property int columns: 3

    padding: Metrics.padCard
    width: implicitWidth
    height: implicitHeight

    Column {
        spacing: Metrics.space12

        Row {
            x: Metrics.space10
            spacing: Metrics.space8

            Text {
                text: root.title
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.locked
                name: "lock"
                size: Metrics.iconSmall
                color: Theme.muted
            }
        }

        Grid {
            columns: root.columns
            spacing: Metrics.space4

            Repeater {
                model: root.layouts

                LayoutCard {
                    required property var modelData

                    text: modelData.name
                    chip: modelData.chip ?? ""
                    zones: PlacementSamples.preview(modelData.zones, [], true)
                    axis: modelData.axis ?? ""
                    current: modelData.id === root.current
                    cursor: modelData.id === root.cursor && !root.locked
                    enabled: !root.locked || modelData.id === root.current
                }
            }

            LayoutCard {
                text: "None"
                zones: []
                current: root.current === ""
                cursor: root.cursor === "" && !root.locked
                enabled: !root.locked || root.current === ""
            }
        }
    }
}
