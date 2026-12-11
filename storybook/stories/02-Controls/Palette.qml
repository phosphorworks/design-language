// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    id: story

    readonly property var items: [
        {
            "text": "New tab",
            "icon": "plus",
            "keys": ["Ctrl", "T"]
        },
        {
            "text": "Find",
            "icon": "search",
            "keys": ["Ctrl", "F"]
        },
        {
            "text": "Deploy to staging",
            "icon": "send",
            "detail": "Script"
        },
        {
            "text": "An item with no icon"
        }
    ]

    Variant {
        name: "Items with an icon, a second name and keys"
        surface: true

        Palette {
            model: story.items
        }
    }

    Variant {
        name: "A search, with the second item current"
        surface: true

        Palette {
            query: "t"
            current: 1
            model: story.items.filter(item => item.text.toLowerCase().includes(query))
        }
    }

    Variant {
        name: "No item matches"
        surface: true

        Palette {
            query: "zed"
            model: []
        }
    }

    Variant {
        name: "An empty field: the commands are in groups, with the name of each group"
        surface: true

        Palette {
            rows: 9
            model: [
                {
                    "text": "New tab",
                    "icon": "tabNew",
                    "keys": ["Ctrl", "T"],
                    "group": "Tabs"
                },
                {
                    "text": "Close the tab",
                    "icon": "close",
                    "keys": ["Ctrl", "W"],
                    "group": "Tabs"
                },
                {
                    "text": "Split to the right",
                    "icon": "paneRight",
                    "group": "Panes"
                },
                {
                    "text": "Split down",
                    "icon": "paneDown",
                    "group": "Panes"
                },
                {
                    "text": "Find",
                    "icon": "search",
                    "keys": ["Ctrl", "F"],
                    "group": "Text"
                }
            ]
        }
    }
}
