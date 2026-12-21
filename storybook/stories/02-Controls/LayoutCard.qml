// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    id: story

    readonly property var zones: [
        {
            "x": 0,
            "y": 0,
            "w": 0.6,
            "h": 1,
            "label": "1"
        },
        {
            "x": 0.6,
            "y": 0,
            "w": 0.4,
            "h": 0.5,
            "label": "2"
        },
        {
            "x": 0.6,
            "y": 0.5,
            "w": 0.4,
            "h": 0.5,
            "label": "3"
        }
    ]

    Variant {
        name: "A layout"
        surface: true

        LayoutCard {
            text: "Main and stack"
            zones: story.zones
        }
    }

    Variant {
        name: "The layout that the screen uses"
        surface: true

        LayoutCard {
            text: "Main and stack"
            zones: story.zones
            current: true
        }
    }

    Variant {
        name: "The layout that the user chose"
        surface: true

        LayoutCard {
            text: "Main and stack"
            zones: story.zones
            selected: true
        }
    }

    Variant {
        name: "The cursor of the arrow keys"
        surface: true

        LayoutCard {
            text: "Main and stack"
            zones: story.zones
            cursor: true
        }
    }

    Variant {
        name: "The chosen layout with the cursor of the arrow keys"
        surface: true

        LayoutCard {
            text: "Main and stack"
            zones: story.zones
            selected: true
            cursor: true
        }
    }

    Variant {
        name: "Locked"
        surface: true

        LayoutCard {
            text: "Main and stack"
            zones: story.zones
            locked: true
        }
    }

    Variant {
        name: "With the kind of the layout, and a zone that gets the window"
        surface: true

        LayoutCard {
            text: "Wide"
            chip: "21:9"
            ratio: 21 / 9
            zones: story.zones.map((zone, index) => Object.assign({}, zone, {
                    "selected": index === 1
                }))
        }
    }

    Variant {
        name: "A strip, and a screen in portrait"
        surface: true

        Row {
            spacing: Metrics.gap

            LayoutCard {
                text: "Thirds"
                axis: "horizontal"
                zones: [0, 1, 2].map(index => ({
                            "x": index / 3,
                            "y": 0,
                            "w": 1 / 3,
                            "h": 1
                        }))
            }

            LayoutCard {
                text: "Rows"
                ratio: 9 / 16
                previewWidth: 86
                zones: [0, 1, 2].map(index => ({
                            "x": 0,
                            "y": index / 3,
                            "w": 1,
                            "h": 1 / 3,
                            "label": String(index + 1)
                        }))
            }
        }
    }
}
