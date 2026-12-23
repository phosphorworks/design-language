// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Conditions of a rule"

        SummaryTree {
            width: 420
            labelWidth: 150
            model: [
                {
                    "depth": 0,
                    "group": true,
                    "text": "All of"
                },
                {
                    "depth": 1,
                    "text": "App",
                    "pairs": [
                        {
                            "caption": "is",
                            "value": "steam"
                        }
                    ]
                },
                {
                    "depth": 1,
                    "group": true,
                    "text": "Any of"
                },
                {
                    "depth": 2,
                    "text": "Title",
                    "pairs": [
                        {
                            "caption": "contains",
                            "value": "Friends List"
                        }
                    ]
                },
                {
                    "depth": 2,
                    "text": "Kind of window",
                    "pairs": [
                        {
                            "caption": "is",
                            "value": "Utility"
                        }
                    ]
                },
                {
                    "depth": 1,
                    "text": "Floating",
                    "pairs": [
                        {
                            "caption": "is",
                            "value": "Off"
                        }
                    ]
                }
            ]
        }
    }

    Variant {
        name: "Differences between two profiles"

        SummaryTree {
            width: 460
            labelWidth: 190
            model: [
                {
                    "depth": 0,
                    "text": "Snapping"
                },
                {
                    "depth": 1,
                    "text": "Gap between windows",
                    "pairs": [
                        {
                            "caption": "from",
                            "value": "8 px"
                        },
                        {
                            "caption": "to",
                            "value": "12 px"
                        }
                    ]
                },
                {
                    "depth": 1,
                    "text": "Border color",
                    "pairs": [
                        {
                            "caption": "from",
                            "value": "#3B82F6",
                            "color": "#3B82F6"
                        },
                        {
                            "caption": "to",
                            "value": "#22D3EE",
                            "color": "#22D3EE"
                        }
                    ]
                },
                {
                    "depth": 0,
                    "text": "Rules"
                },
                {
                    "depth": 1,
                    "text": "Steam friends list",
                    "pairs": [
                        {
                            "value": "Added"
                        }
                    ]
                }
            ]
        }
    }
}
