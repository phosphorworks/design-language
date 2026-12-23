// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The menu of a zone: a press of the right button. It has the actions of the row of the zone and
// the actions that have no icon there. Each action shows its shortcut.
Rectangle {
    id: root

    readonly property var groups: [[["Split into rows", "Ctrl+Shift+H"], ["Split into columns", "Ctrl+Alt+V"], ["Fill free space", "Ctrl+Shift+F"]], [["Copy", "Ctrl+C"], ["Cut", "Ctrl+X"], ["Paste", "Ctrl+V"], ["Duplicate", "Ctrl+D"]], [["To the front", ""], ["Forward", ""], ["Backward", ""], ["To the back", ""]], [["Delete", "Del"], ["Delete and fill", ""]]]

    width: 248
    height: column.height + 2 * Metrics.space6
    radius: Metrics.radiusCard
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
    }

    Column {
        id: column

        x: Metrics.space6
        y: Metrics.space6
        width: parent.width - 2 * Metrics.space6

        Repeater {
            model: root.groups

            Column {
                id: group

                required property int index
                required property var modelData

                width: parent.width

                Item {
                    visible: group.index > 0
                    width: parent.width
                    height: Metrics.space8

                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width - 2 * Metrics.space8
                        height: Metrics.lineWidth
                        color: Theme.line
                    }
                }

                Repeater {
                    model: group.modelData

                    Rectangle {
                        id: entry

                        required property int index
                        required property var modelData
                        readonly property bool lit: group.index === 0 && index === 0

                        width: parent.width
                        height: Metrics.controlHeight
                        radius: Metrics.radiusInner
                        color: lit ? Theme.hover : "transparent"

                        Text {
                            x: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData[0]
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData[1]
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }
    }
}
