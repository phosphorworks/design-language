// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Cursors

// Magnified 4x loupe view with 24 unit pixel grid and hotspot crosshair verification.
Item {
    id: root

    property string variantOverride: ""
    readonly property string cursorVariant: variantOverride !== "" ? variantOverride : (Theme.dark ? "dark" : "light")
    property int loupeScale: 4
    property bool showHotspots: true
    property bool showGrid: true

    readonly property list<string> featuredShapes: ["default", "pointer", "text", "crosshair", "progress", "wait", "grab", "nwse-resize", "not-allowed", "zoom-in"]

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
                text: "Magnified geometry and hotspot crosshairs on the 24 unit canonical grid. Red crosshairs mark the active integer hotspot coordinate for each shape."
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
                        text: "Zoom"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    Segmented {
                        label: "Magnification"
                        options: [
                            {
                                "value": 2,
                                "text": "2x"
                            },
                            {
                                "value": 4,
                                "text": "4x"
                            },
                            {
                                "value": 5,
                                "text": "5x"
                            }
                        ]
                        value: root.loupeScale
                        onPicked: value => root.loupeScale = value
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
                        label: "Hotspot crosshair"
                        options: [
                            {
                                "value": true,
                                "text": "On"
                            },
                            {
                                "value": false,
                                "text": "Off"
                            }
                        ]
                        value: root.showHotspots
                        onPicked: value => root.showHotspots = value
                    }
                }

                Row {
                    spacing: Metrics.space8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Grid"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    Segmented {
                        label: "24 px grid"
                        options: [
                            {
                                "value": true,
                                "text": "On"
                            },
                            {
                                "value": false,
                                "text": "Off"
                            }
                        ]
                        value: root.showGrid
                        onPicked: value => root.showGrid = value
                    }
                }
            }
        }

        Flow {
            width: parent.width
            spacing: Metrics.space12

            Repeater {
                model: root.featuredShapes

                Rectangle {
                    id: loupeCard

                    required property string modelData
                    readonly property var spec: CursorShapes.byName(modelData)
                    readonly property real glyphPx: CursorShapes.gridSize * root.loupeScale

                    width: Math.max(198, glyphPx + 2 * Metrics.space24)
                    height: glyphPx + 122
                    radius: Metrics.radiusCard
                    color: Theme.card
                    border.width: Metrics.lineWidth
                    border.color: Theme.line

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.padCard
                        spacing: Metrics.space10

                        Row {
                            width: parent.width

                            Text {
                                width: parent.width - wpTag.implicitWidth
                                text: loupeCard.spec.name
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightStrongMono
                            }

                            Text {
                                id: wpTag

                                text: "#" + loupeCard.spec.wpId
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                        }

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: loupeCard.glyphPx + 2
                            height: loupeCard.glyphPx + 2
                            radius: Metrics.radiusInner
                            color: root.cursorVariant === "dark" ? Theme.palettes.dark.field : Theme.palettes.light.field
                            border.width: Metrics.lineWidth
                            border.color: Theme.line
                            clip: true

                            CursorGlyph {
                                anchors.centerIn: parent
                                name: loupeCard.spec.name
                                variant: root.cursorVariant
                                size: loupeCard.glyphPx
                                showHotspot: root.showHotspots
                                showGrid: root.showGrid
                                frameIndex: Session.capture ? 2 : -1
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: Metrics.space2

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: "hotspot (" + loupeCard.spec.hx + ", " + loupeCard.spec.hy + ")"
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightStrongMono
                            }

                            Text {
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: loupeCard.spec.aliases[0] ?? ""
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
