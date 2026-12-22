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

    Variant {
        name: "Automatic query highlight and accent marker on the current row"
        surface: true

        Palette {
            query: "tab"
            highlightQuery: true
            marker: true
            model: [
                {
                    "text": "New tab",
                    "icon": "tabNew",
                    "keys": ["Ctrl", "T"]
                },
                {
                    "text": "Close the tab",
                    "icon": "close",
                    "keys": ["Ctrl", "W"]
                },
                {
                    "text": "Last used tab",
                    "icon": "clock",
                    "detail": "Tabs"
                }
            ]
        }
    }

    Variant {
        name: "Explicit match ranges highlight exact slices in each label"
        surface: true

        Palette {
            query: "sp r"
            model: [
                {
                    "text": "Split right",
                    "icon": "paneRight",
                    "matchRanges": [[0, 2], [6, 7]],
                    "keys": ["Ctrl", "D"]
                },
                {
                    "text": "Swap pane right",
                    "icon": "swap",
                    "matchRanges": [
                        {
                            "start": 0,
                            "length": 1
                        },
                        {
                            "start": 5,
                            "length": 1
                        },
                        {
                            "start": 10,
                            "length": 5
                        }
                    ]
                },
                {
                    "text": "Reset font size",
                    "icon": "fontReset",
                    "detail": "Window",
                    "tone": "muted"
                }
            ]
        }
    }

    Variant {
        name: "Footer key hints show the available actions below the list"
        surface: true

        Palette {
            marker: true
            model: story.items
            footerHints: [
                {
                    "keys": ["↑", "↓"],
                    "label": "Move"
                },
                {
                    "keys": ["Enter"],
                    "label": "Run"
                },
                {
                    "keys": ["Esc"],
                    "label": "Close"
                }
            ]
        }
    }
}
