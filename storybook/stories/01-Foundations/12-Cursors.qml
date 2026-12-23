// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Cursors

Doc {
    id: doc

    readonly property string variant: Theme.dark ? "dark" : "light"
    readonly property var _pal: CursorShapes.palette(variant)

    Para {
        text: "The Phosphor cursor theme covers all 34 wp_cursor_shape_v1 shapes plus dnd-ask. Every shape pairs a solid fill with a uniform outer rim so it stays clear on dark and light surfaces."
    }

    Heading {
        text: "Construction"
    }
    Spec {
        columns: [
            {
                "title": "Rule",
                "width": 150
            },
            {
                "title": "Specification",
                "width": 660
            }
        ]
        rows: [["Grid", "A square of " + CursorShapes.gridSize + " units. Keep inner geometry inside a 2 unit margin so the outer rim never clips."], ["Silhouette", "Draw the outer rim behind the body fill. The rim adds 1.25 units outside each edge without thinning the body."], ["Dark theme", "Obsidian fill from Theme.palettes.dark.surface with a porcelain rim from Theme.palettes.dark.text."], ["Light theme", "Porcelain fill from Theme.palettes.light.surface with an obsidian rim from Theme.palettes.light.text."], ["Accents", "Reserve color for functional badges, reticles, lenses and spinners. Structural shapes use only fill and rim."], ["Hotspots", "Use exact integer coordinates on the " + CursorShapes.gridSize + " unit grid. Keep all arrow badge shapes locked to (4, 3)."], ["Animation", "Step progress and wait through " + CursorShapes.animFrames + " frames at " + CursorShapes.animFrameDelayMs + " ms per frame for clean XCursor export."]]
    }

    Heading {
        text: "Sizes"
    }
    Row {
        spacing: Metrics.space24

        Repeater {
            model: CursorShapes.sizes

            Column {
                required property int modelData

                anchors.bottom: parent.bottom
                spacing: Metrics.space8

                Row {
                    spacing: Metrics.space10

                    CursorGlyph {
                        anchors.bottom: parent.bottom
                        name: "default"
                        variant: doc.variant
                        size: modelData
                    }
                    CursorGlyph {
                        anchors.bottom: parent.bottom
                        name: "pointer"
                        variant: doc.variant
                        size: modelData
                    }
                    CursorGlyph {
                        anchors.bottom: parent.bottom
                        name: "wait"
                        variant: doc.variant
                        size: modelData
                        frameIndex: Session.capture ? 2 : -1
                    }
                }

                Text {
                    text: modelData + " px"
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }
            }
        }
    }

    Heading {
        text: "Semantic accents"
    }
    Spec {
        columns: [
            {
                "title": "",
                "width": 56,
                "swatch": true
            },
            {
                "title": "Role",
                "width": 120
            },
            {
                "title": "Shapes",
                "width": 240,
                "mono": true
            },
            {
                "title": "Meaning",
                "width": 380
            }
        ]
        rows: [[doc._pal.accent.toString(), "accent", "progress, wait, help, crosshair, all-scroll, zoom-in, zoom-out, context-menu", "Activity, precise aim, help, magnification and a menu at the pointer. The focus color shows only keyboard focus."], [doc._pal.success.toString(), "success", "copy", "Additive drag transfer that keeps the source item."], [doc._pal.purple.toString(), "purple", "alias, dnd-ask", "Link creation or explicit drop action selection."], [doc._pal.danger.toString(), "danger", "no-drop, not-allowed", "Blocked drop target or prohibited operation."]]
    }

    Heading {
        text: "All 35 shapes"
    }
    Para {
        text: "Open the Cursors section in the sidebar to inspect 4x hotspots, test backdrop contrast and hover live zones."
    }
    Flow {
        width: parent.width
        spacing: Metrics.space6

        Repeater {
            model: CursorShapes.shapes

            Column {
                required property var modelData

                width: 108
                spacing: Metrics.space6
                topPadding: Metrics.space10
                bottomPadding: Metrics.space8

                CursorGlyph {
                    anchors.horizontalCenter: parent.horizontalCenter
                    name: modelData.name
                    variant: doc.variant
                    size: 32
                    frameIndex: Session.capture ? 2 : -1
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: modelData.name
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightBody
                }
            }
        }
    }
}
