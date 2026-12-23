// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The Title bars tab of Windows. On the Phosphor desktop, a picture of each theme is above the rows. KWin draws the
// title bars of Plasma, so the pictures are not there.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    readonly property var themes: [
        {
            "text": "Phosphor",
            "barHeight": 16,
            "radius": 10,
            "accentBorder": true,
            "buttonsLeft": false
        },
        {
            "text": "Compact",
            "barHeight": 11,
            "radius": 6,
            "accentBorder": false,
            "buttonsLeft": false
        },
        {
            "text": "Classic",
            "barHeight": 18,
            "radius": 4,
            "accentBorder": false,
            "buttonsLeft": false
        },
        {
            "text": "Minimal",
            "barHeight": 14,
            "radius": 12,
            "accentBorder": true,
            "buttonsLeft": true
        }
    ]

    spacing: Metrics.gapSection

    PickerStrip {
        visible: root.modules.includes("phosphor")
        label: "Theme"
        current: 0
        model: root.themes

        delegate: Item {
            id: preview

            readonly property var spec: parent.modelData

            width: 112
            height: 64

            Rectangle {
                anchors.fill: parent
                anchors.margins: Metrics.space6
                radius: preview.spec.radius
                color: Theme.surface
                border.width: preview.spec.accentBorder ? Metrics.focusWidth : Metrics.lineWidth
                border.color: preview.spec.accentBorder ? Theme.accent : Theme.line

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: parent.border.width
                    anchors.rightMargin: parent.border.width
                    anchors.topMargin: parent.border.width
                    height: preview.spec.barHeight
                    topLeftRadius: Math.max(0, parent.radius - parent.border.width)
                    topRightRadius: topLeftRadius
                    color: Theme.card

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: preview.spec.buttonsLeft ? parent.left : undefined
                        anchors.right: preview.spec.buttonsLeft ? undefined : parent.right
                        anchors.margins: Metrics.space6
                        spacing: Metrics.space4

                        Repeater {
                            model: 3

                            Rectangle {
                                width: 5
                                height: 5
                                radius: 3
                                color: Theme.muted
                            }
                        }
                    }
                }
            }
        }
    }

    Button {
        visible: root.modules.includes("phosphor")
        text: "Add a folder"
        Accessible.name: "Add a folder with themes"
    }

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "windows"
        tab: "Title bars"
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }
}
