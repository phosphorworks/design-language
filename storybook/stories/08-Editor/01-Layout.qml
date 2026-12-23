// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Editor

// The layout editor covers one screen. The screen is the canvas, so a zone has its real place and
// its real size. The bar is the only frame of the editor.
Story {
    Variant {
        name: "The editor with no selection. Save has no accent color: the layout has no changes."

        EditorScene {}
    }

    Variant {
        name: "A selected zone has the accent color, the handles and the row of its actions"

        EditorScene {
            selection: [0]
            dirty: true
        }
    }

    Variant {
        name: "The properties open from the action in the row, next to the zone"

        EditorScene {
            selection: [0]
            inspector: true
            dirty: true
        }
    }

    Variant {
        name: "The colors of a zone. They are off until the user wants colors that the layout does not have."

        EditorScene {
            selection: [1]
            inspector: true
            inspectorTab: "colors"
            ownColors: true
            dirty: true
        }
    }

    Variant {
        name: "More than one selected zone: the row shows the number of zones and the actions for each of them"

        EditorScene {
            selection: [1, 2]
            dirty: true
        }
    }

    Variant {
        name: "A move: the lines show where the zone stopped, and the value shows its position"

        EditorScene {
            zones: [
                {
                    "x": 0,
                    "y": 0,
                    "w": 0.5,
                    "h": 1,
                    "name": "Main"
                },
                {
                    "x": 0.5,
                    "y": 0.1,
                    "w": 0.3,
                    "h": 0.5,
                    "name": ""
                }
            ]
            selection: [1]
            grid: true
            guides: ({
                    "x": [0.5],
                    "y": [0.1]
                })
            readout: "50%, 10%"
            dirty: true
        }
    }

    Variant {
        name: "The menu of a zone has each action with its shortcut"

        EditorScene {
            selection: [2]
            menuAt: Qt.point(820, 380)
            dirty: true
        }
    }

    Variant {
        name: "A frame on the canvas selects the zones inside it"

        EditorScene {
            selection: [1, 2]
            band: Qt.rect(660, 120, 420, 420)
        }
    }

    Variant {
        name: "A layout with no zones"

        EditorScene {
            name: "New layout"
            zones: []
        }
    }

    Variant {
        name: "A press of a color opens the color picker next to the card"

        EditorScene {
            selection: [1]
            inspector: true
            inspectorTab: "colors"
            ownColors: true
            picking: 0
            dirty: true
        }
    }

    Variant {
        name: "A zone with a size in pixels: the position and the size are in pixels"

        EditorScene {
            selection: [0]
            inspector: true
            fixed: true
            dirty: true
        }
    }

    Variant {
        name: "A move with the fill key: the frame shows the space that the zone takes"

        EditorScene {
            zones: [
                {
                    "x": 0,
                    "y": 0,
                    "w": 0.5,
                    "h": 1,
                    "name": "Main"
                },
                {
                    "x": 0.56,
                    "y": 0.12,
                    "w": 0.3,
                    "h": 0.4,
                    "name": ""
                }
            ]
            selection: [1]
            ghost: Qt.rect(0.5, 0, 0.5, 1)
            readout: "50% × 100%"
            dirty: true
        }
    }
}
