// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Two options"

        Segmented {
            label: "New windows"
            options: [
                {
                    "value": "main",
                    "text": "Main area"
                },
                {
                    "value": "stack",
                    "text": "Stack"
                }
            ]
            value: "stack"
        }
    }

    Variant {
        name: "Four options"

        Segmented {
            label: "Algorithm"
            options: [
                {
                    "value": "main",
                    "text": "Main and stack"
                },
                {
                    "value": "spiral",
                    "text": "Spiral"
                },
                {
                    "value": "columns",
                    "text": "Columns"
                },
                {
                    "value": "monocle",
                    "text": "Monocle"
                }
            ]
            value: "main"
        }
    }
}
