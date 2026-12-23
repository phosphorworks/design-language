// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Cursors

// Side-by-side Phosphor Dark and Phosphor Light contrast verification across five real surfaces.
Item {
    id: root

    property int cursorSize: 32
    property bool showHotspots: false

    property Item _hoverZone: null
    property string _hoverCursor: "default"
    property string _hoverVariant: "dark"
    property real pointerX: 0
    property real pointerY: 0

    readonly property list<string> sampleShapes: ["default", "pointer", "text", "crosshair", "progress", "wait", "copy", "not-allowed", "nwse-resize", "zoom-in"]

    readonly property var backdrops: [
        {
            "id": "obsidian",
            "title": "Obsidian terminal",
            "subtitle": "Theme.palettes.dark.desktop",
            "bg": Theme.palettes.dark.desktop,
            "labelColor": Theme.palettes.dark.text,
            "mutedColor": Theme.palettes.dark.muted,
            "gradient": false
        },
        {
            "id": "slate",
            "title": "Mid slate",
            "subtitle": "Neutral mid-tone surface",
            "bg": Qt.darker(Theme.palettes.light.muted, 1.45),
            "labelColor": Theme.palettes.dark.text,
            "mutedColor": Theme.palettes.dark.muted,
            "gradient": false
        },
        {
            "id": "document",
            "title": "Light document",
            "subtitle": "Theme.palettes.light.surface",
            "bg": Theme.palettes.light.surface,
            "labelColor": Theme.palettes.light.text,
            "mutedColor": Theme.palettes.light.muted,
            "gradient": false
        },
        {
            "id": "white",
            "title": "Pure white",
            "subtitle": "Theme.palettes.light.card",
            "bg": Theme.palettes.light.card,
            "labelColor": Theme.palettes.light.text,
            "mutedColor": Theme.palettes.light.muted,
            "gradient": false
        },
        {
            "id": "wallpaper",
            "title": "Wallpaper gradient",
            "subtitle": "Phosphor spectrum backdrop",
            "bg": Theme.palettes.dark.card,
            "labelColor": Theme.palettes.dark.text,
            "mutedColor": Theme.palettes.dark.text,
            "gradient": true
        }
    ]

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
                text: "Compare Phosphor Dark and Phosphor Light side by side on dark, neutral, light, pure white and gradient surfaces. Hover any cursor to preview it live."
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

        Column {
            width: parent.width
            spacing: Metrics.gapLoose

            Repeater {
                model: root.backdrops

                Rectangle {
                    id: band

                    required property var modelData

                    width: content.width
                    height: bandCol.implicitHeight + 2 * Metrics.padCard
                    radius: Metrics.radiusCard
                    color: band.modelData.bg
                    border.width: Metrics.lineWidth
                    border.color: Theme.line
                    clip: true

                    // Phosphor spectrum wallpaper gradient for the fifth backdrop.
                    Rectangle {
                        anchors.fill: parent
                        visible: band.modelData.gradient
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop {
                                position: 0.0
                                color: Theme.tint(Theme.spectrum[0], 0.42)
                            }
                            GradientStop {
                                position: 0.35
                                color: Theme.tint(Theme.spectrum[1], 0.48)
                            }
                            GradientStop {
                                position: 0.70
                                color: Theme.tint(Theme.spectrum[2], 0.48)
                            }
                            GradientStop {
                                position: 1.0
                                color: Theme.tint(Theme.spectrum[3], 0.44)
                            }
                        }
                    }

                    Column {
                        id: bandCol

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Metrics.padCard
                        spacing: Metrics.space12

                        Row {
                            width: parent.width
                            spacing: Metrics.space12

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: band.modelData.title
                                color: band.modelData.labelColor
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textHeading
                                font.weight: Metrics.weightStrong
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: band.modelData.subtitle
                                color: band.modelData.mutedColor
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                        }

                        Row {
                            width: parent.width
                            spacing: Metrics.space24

                            Repeater {
                                model: [
                                    {
                                        "id": "dark",
                                        "label": "Phosphor Dark"
                                    },
                                    {
                                        "id": "light",
                                        "label": "Phosphor Light"
                                    }
                                ]

                                Column {
                                    id: variantCol

                                    required property var modelData

                                    width: (bandCol.width - Metrics.space24) / 2
                                    spacing: Metrics.space8

                                    Text {
                                        text: variantCol.modelData.label
                                        color: band.modelData.mutedColor
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightStrongMono
                                    }

                                    Flow {
                                        width: parent.width
                                        spacing: Metrics.space10

                                        Repeater {
                                            model: root.sampleShapes

                                            Item {
                                                id: sampleCell

                                                required property string modelData

                                                width: Math.max(40, root.cursorSize + Metrics.space8)
                                                height: Math.max(40, root.cursorSize + Metrics.space8)

                                                CursorGlyph {
                                                    anchors.centerIn: parent
                                                    name: sampleCell.modelData
                                                    variant: variantCol.modelData.id
                                                    size: root.cursorSize
                                                    showHotspot: root.showHotspots
                                                    frameIndex: Session.capture ? 2 : -1
                                                }

                                                MouseArea {
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: Qt.BlankCursor
                                                    onEntered: {
                                                        const pt = mapToItem(root, mouseX, mouseY);
                                                        root.pointerX = pt.x;
                                                        root.pointerY = pt.y;
                                                        root._hoverCursor = sampleCell.modelData;
                                                        root._hoverVariant = variantCol.modelData.id;
                                                        root._hoverZone = sampleCell;
                                                    }
                                                    onPositionChanged: mouse => {
                                                        const pt = mapToItem(root, mouse.x, mouse.y);
                                                        root.pointerX = pt.x;
                                                        root.pointerY = pt.y;
                                                    }
                                                    onExited: if (root._hoverZone === sampleCell)
                                                        root._hoverZone = null
                                                    Component.onDestruction: if (root._hoverZone === sampleCell)
                                                        root._hoverZone = null
                                                }
                                            }
                                        }
                                    }
                                }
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
        variant: root._hoverVariant
        cursorSize: root.cursorSize
        pointerX: root.pointerX
        pointerY: root.pointerY
    }
}
