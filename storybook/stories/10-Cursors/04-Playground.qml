// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Cursors

// Animated 12-frame cursor strips and live interactive UI zones for testing custom cursors.
Item {
    id: root

    property string variantOverride: ""
    readonly property string cursorVariant: variantOverride !== "" ? variantOverride : (Theme.dark ? "dark" : "light")
    property int cursorSize: 32
    property bool zoomedIn: false

    property HoverZone _hoverZone: null
    property real pointerX: 0
    property real pointerY: 0

    implicitHeight: content.height + 2 * Metrics.pageMargin

    component HoverZone: Rectangle {
        id: zone

        property string cursorName: "default"
        property string pressedCursorName: ""
        property string title: ""
        property string caption: ""
        property bool clickable: false
        signal clicked

        readonly property string effectiveCursor: (zoneMouse.pressed && pressedCursorName !== "") ? pressedCursorName : cursorName
        readonly property bool hovered: zoneMouse.containsMouse
        readonly property bool visualFocus: activeFocus

        activeFocusOnTab: clickable
        Accessible.role: clickable ? Accessible.Button : Accessible.Grouping
        Accessible.name: zone.title

        radius: Metrics.radiusCard
        color: hovered ? Theme.field : Theme.card
        border.width: Metrics.lineWidth
        border.color: hovered ? Theme.accent : Theme.line

        Keys.onSpacePressed: event => {
            if (zone.clickable) {
                zone.clicked();
                event.accepted = true;
            }
        }
        Keys.onReturnPressed: event => {
            if (zone.clickable) {
                zone.clicked();
                event.accepted = true;
            }
        }

        FocusRing {
            target: zone
            around: Metrics.radiusCard
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - 2 * Metrics.pad
            spacing: Metrics.space6

            CursorGlyph {
                anchors.horizontalCenter: parent.horizontalCenter
                name: zone.effectiveCursor
                variant: root.cursorVariant
                size: 28
                frameIndex: Session.capture ? 2 : -1
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: zone.title
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightStrong
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: zone.caption !== "" ? zone.caption : zone.effectiveCursor
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }
        }

        MouseArea {
            id: zoneMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.BlankCursor
            onEntered: {
                const pt = mapToItem(root, mouseX, mouseY);
                root.pointerX = pt.x;
                root.pointerY = pt.y;
                root._hoverZone = zone;
            }
            onClicked: zone.clicked()
            onPositionChanged: mouse => {
                const pt = mapToItem(root, mouse.x, mouse.y);
                root.pointerX = pt.x;
                root.pointerY = pt.y;
            }
            onExited: if (root._hoverZone === zone)
                root._hoverZone = null
            Component.onDestruction: if (root._hoverZone === zone)
                root._hoverZone = null
        }
    }

    Column {
        id: content

        x: Metrics.pageMargin
        y: Metrics.space16
        width: Math.min(root.width - 2 * Metrics.pageMargin, 1060)
        spacing: Metrics.gapSection

        Column {
            width: parent.width
            spacing: Metrics.gapLoose

            Text {
                width: Math.min(parent.width, Metrics.readingWidth)
                wrapMode: Text.Wrap
                text: "Animated 12-frame orbital spinners for progress and wait, paired with interactive zones that switch the live Phosphor cursor on hover and press."
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
            }

            Flow {
                width: parent.width
                spacing: Metrics.space20

                Row {
                    spacing: Metrics.space8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Theme"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    Segmented {
                        label: "Cursor theme"
                        options: [
                            {
                                "value": "dark",
                                "text": "Phosphor Dark"
                            },
                            {
                                "value": "light",
                                "text": "Phosphor Light"
                            }
                        ]
                        value: root.cursorVariant
                        onPicked: value => root.variantOverride = value
                    }
                }

                Row {
                    spacing: Metrics.space8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Size"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    Segmented {
                        label: "Hover cursor size"
                        options: [
                            {
                                "value": 24,
                                "text": "24 px"
                            },
                            {
                                "value": 32,
                                "text": "32 px"
                            },
                            {
                                "value": 48,
                                "text": "48 px"
                            },
                            {
                                "value": 64,
                                "text": "64 px"
                            }
                        ]
                        value: root.cursorSize
                        onPicked: value => root.cursorSize = value
                    }
                }
            }
        }

        // ── Animated 12-frame XCursor strips ────────────────────────────────
        Column {
            width: parent.width
            spacing: Metrics.gapLoose

            Text {
                text: "Animated frame strips (" + CursorShapes.animFrames + " frames at " + CursorShapes.animFrameDelayMs + " ms)"
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            Repeater {
                model: ["progress", "wait"]

                Rectangle {
                    id: stripCard

                    required property string modelData

                    width: content.width
                    height: Math.max(100, stripRow.implicitHeight + 2 * Metrics.padCard)
                    radius: Metrics.radiusCard
                    color: Theme.card
                    border.width: Metrics.lineWidth
                    border.color: Theme.line

                    Row {
                        id: stripRow

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Metrics.padCard
                        spacing: Metrics.space20

                        Column {
                            id: previewCol

                            width: 88
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            CursorGlyph {
                                anchors.horizontalCenter: parent.horizontalCenter
                                name: stripCard.modelData
                                variant: root.cursorVariant
                                size: 44
                                frameIndex: Session.capture ? 0 : -1
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: stripCard.modelData
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightStrongMono
                            }
                        }

                        Rectangle {
                            id: divider

                            width: Metrics.lineWidth
                            height: 64
                            anchors.verticalCenter: parent.verticalCenter
                            color: Theme.line
                        }

                        Flow {
                            width: Math.max(0, stripRow.width - previewCol.width - divider.width - 2 * stripRow.spacing)
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space20

                            Repeater {
                                model: CursorShapes.animFrames

                                Column {
                                    required property int index

                                    spacing: Metrics.space6

                                    CursorGlyph {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        name: stripCard.modelData
                                        variant: root.cursorVariant
                                        size: 40
                                        animate: false
                                        frameIndex: index
                                    }

                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: (index < 10 ? "0" : "") + index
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
        }

        // ── Live interactive zones ──────────────────────────────────────────
        Column {
            width: parent.width
            spacing: Metrics.gapLoose

            Text {
                text: "Interactive cursor zones"
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            Flow {
                width: parent.width
                spacing: Metrics.space10

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "pointer"
                    title: "Primary button"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "text"
                    title: "Text field"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "grab"
                    pressedCursorName: "grabbing"
                    title: "Drag card (hold)"
                }

                HoverZone {
                    width: 204
                    height: 112
                    clickable: true
                    cursorName: root.zoomedIn ? "zoom-out" : "zoom-in"
                    title: "Zoom canvas (click)"
                    onClicked: root.zoomedIn = !root.zoomedIn
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "not-allowed"
                    title: "Disabled action"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "progress"
                    title: "Background work"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "wait"
                    title: "Blocking wait"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "crosshair"
                    title: "Precision reticle"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "copy"
                    title: "Drop to copy"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "alias"
                    title: "Drop as alias"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "col-resize"
                    title: "Column split"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "row-resize"
                    title: "Row split"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "ew-resize"
                    title: "Horizontal resize"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "ns-resize"
                    title: "Vertical resize"
                }

                HoverZone {
                    width: 204
                    height: 112
                    cursorName: "nwse-resize"
                    title: "Diagonal resize"
                }
            }
        }
    }

    CursorOverlay {
        active: root._hoverZone !== null
        cursorName: root._hoverZone ? root._hoverZone.effectiveCursor : "default"
        variant: root.cursorVariant
        cursorSize: root.cursorSize
        pointerX: root.pointerX
        pointerY: root.pointerY
    }
}
