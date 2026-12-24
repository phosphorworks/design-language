// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The bar at the left or at the right edge of the screen. Its controls are in a column. A chip
// puts its icons in a column and shows no label. The apps are a column, and the clock has the
// hours above the minutes. A panel opens at the side of the bar that is away from the edge.
Item {
    id: root

    property string edge: "left"
    property bool panel: false
    property alias quiet: quick.quiet
    property alias awake: quick.awake
    property var apps: []
    property Component art: null

    implicitWidth: panel ? Metrics.barHeight + 440 : Metrics.barHeight + 20
    implicitHeight: 600

    ShellBody {
        anchors.fill: parent
        edge: root.edge
        open: root.panel
        source: statusChip
        contentWidth: quick.width
        contentHeight: quick.implicitHeight

        barContent: [
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                y: Metrics.space8
                spacing: Metrics.space8

                // A vertical chip does not show the items inside it, and its icons have the color of
                // the text. This chip has the size of a vertical chip and shows the logo in its own color.
                BarChip {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Metrics.barHeight - Metrics.space12
                    height: Metrics.iconSize + 2 * Metrics.space10
                    text: "Launcher"

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "phosphor"
                        color: Theme.logo
                    }
                }

                // The workspaces, from the top down. The current one has the accent pill.
                Column {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Metrics.space6

                    Repeater {
                        model: SamplePlacement.workspaces

                        Rectangle {
                            required property int index
                            required property var modelData
                            readonly property bool empty: modelData.windows.length === 0

                            anchors.horizontalCenter: parent.horizontalCenter
                            width: index === 0 ? 10 : 6
                            height: index === 0 ? 22 : 6
                            radius: width / 2
                            color: index === 0 ? Theme.accent : Theme.text
                            opacity: empty && index !== 0 ? 0.3 : 1

                            Accessible.role: Accessible.PageTab
                            Accessible.name: "Workspace " + (index + 1)
                            Accessible.selected: index === 0
                        }
                    }
                }

                AppStrip {
                    anchors.horizontalCenter: parent.horizontalCenter
                    vertical: true
                    model: root.apps
                    art: root.art
                }
            },
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Metrics.space8
                spacing: Metrics.space4

                // The clock: the hours above the minutes.
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "10\n24"
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                    font.weight: Metrics.weightStrong
                    lineHeight: 0.95

                    Accessible.name: "10:24"
                }

                BarChip {
                    anchors.horizontalCenter: parent.horizontalCenter
                    vertical: true
                    text: "Background apps"
                    icons: ["tray"]
                }

                BarChip {
                    id: statusChip

                    anchors.horizontalCenter: parent.horizontalCenter
                    vertical: true
                    text: root.awake ? "Quick settings, keep awake" : "Quick settings"
                    icons: root.awake ? ["cup", "wifi", "volume", "battery"] : ["wifi", "volume", "battery"]
                    active: root.panel
                }

                BarChip {
                    anchors.horizontalCenter: parent.horizontalCenter
                    vertical: true
                    text: root.quiet ? "Notifications, do not disturb" : "Notifications"
                    icons: [root.quiet ? "bellOff" : "bell"]
                }

                BarChip {
                    anchors.horizontalCenter: parent.horizontalCenter
                    vertical: true
                    text: "Power"
                    icons: ["power"]
                }
            }
        ]

        QuickPanel {
            id: quick
        }
    }
}
