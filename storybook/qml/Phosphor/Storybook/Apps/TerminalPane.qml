// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// One pane of the terminal: the text and the cursor. The text uses the colors of the terminal
// palette for its own purposes. They are not states of the interface.
//
// `active` is the pane that takes the keys. A pane that is not active is dim, so the user sees
// where the keys go. `framed` puts the accent edge of a focused window on the active pane. A
// tab with one pane does not need it, because the window has that edge. `showHeader` draws a
// compact bar with the title, working directory, shell and pane actions. Without `showHeader`,
// `title` shows the name of the pane at its top right corner with the state of its task. `hints`
// puts a label on each link, for the mode that selects a link with the keyboard. `dropZone`
// previews a split dock on one edge, and `draggingOut` marks the source pane during promotion.
Rectangle {
    id: root

    // Each line is a list of [color name, text]. An empty line is a gap. A third value is the
    // label of a link for `hints`. A fourth value is "link" for a link below the pointer,
    // "selected" for text that the user selected, or "redacted" for a hidden span.
    property var lines: []
    property bool active: true
    property bool framed: false
    property bool showHeader: false
    property string title
    property string detail
    property string status
    property string chip
    property string chipTone: "neutral"
    property bool maximized: false
    property int splitTotal: 1
    property bool hints: false
    property string dropZone: ""
    property string dropLabel: ""
    property bool draggingOut: false
    property bool showDetachHint: false

    // The terminal has a font setting of its own. Thus its text does not follow the text size of the interface.
    readonly property int textHeight: Metrics.textSize("textBody", 1)
    readonly property int lineHeight: Metrics.textSize("lineBody", 1)

    color: Theme.surface
    clip: true

    // Optional compact pane header bar with title, path, shell and pane actions.
    Rectangle {
        id: paneHeaderRow

        visible: root.showHeader
        width: parent.width
        height: visible ? Metrics.controlHeight + Metrics.space4 : 0
        color: root.active ? Theme.surface : Theme.sidebar

        Rectangle {
            visible: root.active
            x: root.framed ? Metrics.focusWidth : 0
            width: Metrics.markerWidth
            height: parent.height - Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            radius: width / 2
            color: Theme.accent
        }

        Row {
            id: headerMetaRow

            readonly property real _fixedWidth: (headerStatus.visible ? headerStatus.width : headerIcon.width) + (headerChip.visible ? headerChip.width + Metrics.space6 : 0) + (paneMaxChip.visible ? paneMaxChip.width + Metrics.space6 : 0) + Metrics.space6
            readonly property real _textRoom: Math.max(0, width - _fixedWidth)

            anchors.left: parent.left
            anchors.leftMargin: Metrics.space10
            anchors.right: paneHeaderActions.left
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space6
            clip: true

            StatusMark {
                id: headerStatus

                anchors.verticalCenter: parent.verticalCenter
                visible: root.status !== ""
                status: root.status
            }

            Icon {
                id: headerIcon

                anchors.verticalCenter: parent.verticalCenter
                visible: root.status === ""
                name: "terminal"
                size: Metrics.space12
                color: root.active ? Theme.accent : Theme.muted
            }

            Text {
                id: headerTitle

                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, root.detail !== "" ? Math.min(headerMetaRow._textRoom, Math.max(Metrics.space48, headerMetaRow._textRoom * 0.45)) : headerMetaRow._textRoom)
                text: root.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.active ? Theme.text : Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: root.active ? Metrics.weightStrong : Metrics.weightBody
            }

            Text {
                id: headerDetail

                readonly property real _available: Math.max(0, headerMetaRow._textRoom - headerTitle.width - Metrics.space6)

                anchors.verticalCenter: parent.verticalCenter
                visible: root.detail !== "" && _available >= Metrics.space32
                width: Math.min(implicitWidth, _available)
                text: root.detail
                textFormat: Text.PlainText
                elide: Text.ElideMiddle
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }

            Chip {
                id: headerChip

                anchors.verticalCenter: parent.verticalCenter
                visible: root.chip !== ""
                text: root.chip
                tone: root.chipTone
            }

            Chip {
                id: paneMaxChip

                anchors.verticalCenter: parent.verticalCenter
                visible: root.maximized && root.splitTotal > 1
                text: "Maximized · " + root.splitTotal + " panes"
                tone: "accent"
            }
        }

        Row {
            id: paneHeaderActions

            anchors.right: parent.right
            anchors.rightMargin: Metrics.space6
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space2

            IconButton {
                iconName: "tiling"
                iconSize: Metrics.space12
                text: "Split automatically"
            }

            IconButton {
                iconName: "zoomPane"
                iconSize: Metrics.space12
                text: root.maximized ? "Restore pane" : "Maximize pane"
                color: root.maximized ? Theme.accent : hovered || down ? Theme.text : Theme.muted
            }

            IconButton {
                iconName: "tabs"
                iconSize: Metrics.space12
                text: "Promote to tab"
            }

            IconButton {
                iconName: "detach"
                iconSize: Metrics.space12
                text: "Detach to window"
            }

            IconButton {
                iconName: "close"
                iconSize: Metrics.space12
                text: "Close pane"
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.lineWidth
            color: Theme.line
        }
    }

    Item {
        id: paneBody

        y: paneHeaderRow.height
        width: parent.width
        height: Math.max(0, parent.height - y)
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
                            textFormat: Text.PlainText
                            color: modelData[3] === "redacted" ? "transparent" : (Theme[modelData[0]] ?? Theme.text)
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

                            // Solid redaction bar over matched sensitive cells.
                            Rectangle {
                                anchors.fill: parent
                                anchors.topMargin: Metrics.space2
                                anchors.bottomMargin: Metrics.space2
                                visible: parent.modelData[3] === "redacted"
                                radius: Metrics.space2
                                color: Theme.muted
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

        // Directional split drop target preview in Theme.target.
        Rectangle {
            visible: root.dropZone !== ""
            x: root.dropZone === "right" ? Math.round(parent.width * 0.5) : Metrics.space8
            y: root.dropZone === "bottom" ? Math.round(parent.height * 0.5) : Metrics.space8
            width: Math.max(0, root.dropZone === "right" || root.dropZone === "left" ? Math.round(parent.width * 0.5) - Metrics.space8 : parent.width - 2 * Metrics.space8)
            height: Math.max(0, root.dropZone === "bottom" || root.dropZone === "top" ? Math.round(parent.height * 0.5) - Metrics.space8 : parent.height - 2 * Metrics.space8)
            radius: Metrics.radiusControl
            color: Theme.tint(Theme.target, 0.16)
            border.width: Metrics.focusWidth
            border.color: Theme.target
            clip: true

            Surface {
                id: dropPill

                readonly property real _maxWidth: Math.max(0, parent.width - 2 * Metrics.space8)
                readonly property real _naturalWidth: dropPillIcon.width + Metrics.space6 + dropPillText.implicitWidth + 2 * padding

                anchors.centerIn: parent
                color: Theme.surface
                radius: height / 2
                padding: Metrics.space8
                width: Math.min(_naturalWidth, _maxWidth)
                height: Math.max(dropPillIcon.height, dropPillText.implicitHeight) + Metrics.space8
                clip: true

                Row {
                    anchors.centerIn: parent
                    spacing: Metrics.space6

                    Icon {
                        id: dropPillIcon

                        anchors.verticalCenter: parent.verticalCenter
                        name: root.dropZone === "right" ? "paneRight" : root.dropZone === "left" ? "paneLeft" : root.dropZone === "top" ? "paneUp" : "paneDown"
                        size: Metrics.space12
                        color: Theme.target
                    }

                    Text {
                        id: dropPillText

                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, Math.max(0, dropPill.width - 2 * dropPill.padding - dropPillIcon.width - Metrics.space6))
                        elide: Text.ElideRight
                        text: root.dropLabel !== "" ? root.dropLabel : root.dropZone === "right" ? "Split right" : root.dropZone === "left" ? "Split left" : root.dropZone === "top" ? "Split up" : "Split down"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrong
                    }
                }
            }
        }

        // Source pane outline and detach affordance while dragging a pane to the tab strip.
        Rectangle {
            visible: root.draggingOut
            anchors.fill: parent
            anchors.margins: Metrics.space8
            radius: Metrics.radiusControl
            color: Theme.tint(Theme.target, 0.08)
            border.width: Metrics.focusWidth
            border.color: Theme.target

            Surface {
                id: detachCard

                readonly property real _innerMax: Math.max(0, parent.width - 2 * Metrics.space16 - 2 * padding)
                readonly property real _contentWidth: detachIcon.width + Metrics.space8 + detachText.implicitWidth

                visible: root.showDetachHint
                anchors.centerIn: parent
                color: Theme.surface
                radius: Metrics.radiusCard
                padding: Metrics.space10
                width: Math.min(_contentWidth, _innerMax) + 2 * padding
                height: Math.max(detachIcon.height, detachText.implicitHeight) + 2 * padding
                clip: true

                Row {
                    anchors.centerIn: parent
                    spacing: Metrics.space8

                    Icon {
                        id: detachIcon

                        anchors.verticalCenter: parent.verticalCenter
                        name: "detach"
                        size: Metrics.iconSmall
                        color: Theme.target
                    }

                    Text {
                        id: detachText

                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, Math.max(0, detachCard._innerMax - detachIcon.width - Metrics.space8))
                        elide: Text.ElideRight
                        text: "Drop on tabs to promote, or outside to detach"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightStrong
                    }
                }
            }
        }

        // The name of the pane when compact headers are off. The edge takes the accent color when active.
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space8
            y: Metrics.space6
            visible: root.title !== "" && !root.showHeader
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
                    textFormat: Text.PlainText
                    color: root.active ? Theme.text : Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightStrong
                }
            }
        }
    }

    // The edge of the pane that takes the keys. It is above the text and moves nothing.
    Rectangle {
        anchors.fill: parent
        visible: root.framed && root.active
        color: "transparent"
        border.width: Metrics.focusWidth
        border.color: Theme.accent
    }
}
