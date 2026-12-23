// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Cursors

// Full catalog of all 35 Phosphor cursor shapes organized into six protocol groups.
Item {
    id: root

    property string variantOverride: ""
    readonly property string cursorVariant: variantOverride !== "" ? variantOverride : (Theme.dark ? "dark" : "light")
    property int cursorSize: 32
    property bool showHotspots: false

    property Item _hoverZone: null
    property string _hoverCursor: "default"
    property real pointerX: 0
    property real pointerY: 0

    implicitHeight: content.height + 2 * Metrics.pageMargin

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
                text: "All 34 wp_cursor_shape_v1 shapes plus dnd-ask on the 24 unit grid. Hover any tile to test that live Phosphor cursor."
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
                        label: "Size"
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

                Row {
                    spacing: Metrics.space8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Hotspots"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    Segmented {
                        label: "Hotspots"
                        options: [
                            {
                                "value": false,
                                "text": "Hide"
                            },
                            {
                                "value": true,
                                "text": "Show"
                            }
                        ]
                        value: root.showHotspots
                        onPicked: value => root.showHotspots = value
                    }
                }
            }
        }

        Repeater {
            model: CursorShapes.groups

            Column {
                id: groupSection

                required property var modelData
                readonly property var items: CursorShapes.shapesInGroup(modelData.id)

                width: content.width
                spacing: Metrics.gapLoose

                Row {
                    spacing: Metrics.space10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: groupSection.modelData.title
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textHeading
                        font.weight: Metrics.weightStrong
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: countLabel.implicitWidth + Metrics.space12
                        height: 20
                        radius: Metrics.radiusInner
                        color: Theme.field

                        Text {
                            id: countLabel

                            anchors.centerIn: parent
                            text: groupSection.items.length
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: groupSection.modelData.summary
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }
                }

                Flow {
                    width: groupSection.width
                    spacing: Metrics.space10

                    Repeater {
                        model: groupSection.items

                        Rectangle {
                            id: tile

                            required property var modelData

                            readonly property bool hovered: tileMouse.containsMouse

                            width: 164
                            height: Math.max(132, tileCol.implicitHeight + 2 * Metrics.space10)
                            radius: Metrics.radiusCard
                            color: hovered ? Theme.field : Theme.card
                            border.width: Metrics.lineWidth
                            border.color: hovered ? Theme.accent : Theme.line

                            Column {
                                id: tileCol

                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Metrics.space10
                                spacing: Metrics.space6

                                Row {
                                    width: parent.width

                                    Text {
                                        width: parent.width - hotspotBadge.implicitWidth
                                        text: "#" + tile.modelData.wpId
                                        color: Theme.muted
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightBody
                                    }

                                    Text {
                                        id: hotspotBadge

                                        text: "(" + tile.modelData.hx + "," + tile.modelData.hy + ")"
                                        color: tile.modelData.animated ? Theme.text : Theme.muted
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightBody
                                    }
                                }

                                Item {
                                    width: parent.width
                                    height: Math.max(44, root.cursorSize + Metrics.space8)

                                    CursorGlyph {
                                        anchors.centerIn: parent
                                        name: tile.modelData.name
                                        variant: root.cursorVariant
                                        size: root.cursorSize
                                        showHotspot: root.showHotspots
                                        frameIndex: Session.capture ? 2 : -1
                                    }
                                }

                                Text {
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    text: tile.modelData.name
                                    color: Theme.text
                                    font.family: Metrics.fontMono
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightStrongMono
                                }

                                Text {
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    text: tile.modelData.aliases[0] ?? ""
                                    color: Theme.muted
                                    font.family: Metrics.fontMono
                                    font.pixelSize: Metrics.textCaption
                                    font.weight: Metrics.weightBody
                                }
                            }

                            MouseArea {
                                id: tileMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.BlankCursor
                                onEntered: {
                                    const pt = mapToItem(root, mouseX, mouseY);
                                    root.pointerX = pt.x;
                                    root.pointerY = pt.y;
                                    root._hoverCursor = tile.modelData.name;
                                    root._hoverZone = tile;
                                }
                                onPositionChanged: mouse => {
                                    const pt = mapToItem(root, mouse.x, mouse.y);
                                    root.pointerX = pt.x;
                                    root.pointerY = pt.y;
                                }
                                onExited: if (root._hoverZone === tile)
                                    root._hoverZone = null
                                Component.onDestruction: if (root._hoverZone === tile)
                                    root._hoverZone = null
                            }
                        }
                    }
                }
            }
        }
    }

    CursorOverlay {
        active: root._hoverZone !== null
        cursorName: root._hoverCursor
        variant: root.cursorVariant
        cursorSize: root.cursorSize
        pointerX: root.pointerX
        pointerY: root.pointerY
    }
}
