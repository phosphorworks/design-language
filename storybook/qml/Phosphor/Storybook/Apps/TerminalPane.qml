// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// One pane of the terminal: the text and the cursor. The text uses the colors of the terminal
// palette for its own purposes. They are not states of the interface.
//
// `active` is the pane that takes the keys. A pane that is not active is dim, so the user sees
// where the keys go. `framed` puts the accent edge of a focused window on the active pane. A
// tab with one pane does not need it, because the window has that edge. `title` shows the name of
// the pane at its top right corner, with the state of its task. `hints` puts a label on each link,
// for the mode that selects a link with the keyboard.
Rectangle {
    id: root

    // Each line is a list of [color name, text]. An empty line is a gap. A third value is the
    // label of a link for `hints`. A fourth value is "link" for a link below the pointer, or
    // "selected" for text that the user selected.
    property var lines: []
    property bool active: true
    property bool framed: false
    property string title
    property string status
    property string chip
    property string chipTone: "neutral"
    property bool hints: false

    // The terminal has a font setting of its own. Thus its text does not follow the text size of the interface.
    readonly property int textHeight: Metrics.textSize("textBody", 1)
    readonly property int lineHeight: Metrics.textSize("lineBody", 1)

    color: Theme.surface
    clip: true

    Column {
        x: Metrics.padCard
        y: Metrics.space8
        spacing: Metrics.space2

        Repeater {
            model: root.lines

            Row {
                id: line

                required property var modelData
                required property int index

                // A positioner does not place an item with a width of 0, so an empty line has a width.
                width: Math.max(1, implicitWidth)
                height: root.lineHeight

                Repeater {
                    model: line.modelData

                    Text {
                        required property var modelData

                        text: modelData[1]
                        color: Theme[modelData[0]] ?? Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: root.textHeight
                        // No weight: the user sets the font of the grid, and its default is 400.
                        font.underline: (root.hints && modelData[2] !== undefined) || modelData[3] === "link"

                        // The text that the user selected.
                        Rectangle {
                            anchors.fill: parent
                            z: -1
                            visible: parent.modelData[3] === "selected"
                            color: Theme.selected
                        }

                        // The label of a link. The user types its letters to open the link.
                        Keycap {
                            x: -Metrics.space4
                            y: -Metrics.space2
                            visible: root.hints && parent.modelData[2] !== undefined
                            text: parent.modelData[2] ?? ""
                            lit: true
                        }
                    }
                }

                // The cursor is at the end of the last line.
                Rectangle {
                    visible: line.index === root.lines.length - 1
                    width: Metrics.space8
                    height: root.lineHeight - Metrics.space2
                    radius: 1
                    color: Theme.focus
                    opacity: root.active ? 1 : 0.4
                }
            }
        }
    }

    // A pane that does not take the keys is dim.
    Rectangle {
        anchors.fill: parent
        visible: !root.active
        color: Theme.tint(Theme.desktop, 0.25)
    }

    // The edge of the pane that takes the keys. It is above the text and moves nothing.
    Rectangle {
        anchors.fill: parent
        visible: root.framed && root.active
        color: "transparent"
        border.width: Metrics.focusWidth
        border.color: Theme.accent
    }

    // The name of the pane. The edge has the accent color when the pane takes the keys.
    Rectangle {
        anchors.right: parent.right
        anchors.rightMargin: Metrics.space8
        y: Metrics.space6
        visible: root.title !== ""
        width: Math.min(label.width + 2 * Metrics.space10, parent.width / 2)
        height: 24
        radius: height / 2
        color: Theme.shellSurface
        border.width: Metrics.lineWidth
        border.color: root.active ? Theme.accent : Theme.line

        Row {
            id: label

            anchors.centerIn: parent
            spacing: Metrics.space6

            StatusMark {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.status !== ""
                status: root.status
            }

            Chip {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.chip !== ""
                text: root.chip
                tone: root.chipTone
                scale: 0.86
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: root.active ? Theme.text : Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightStrong
            }
        }
    }
}
