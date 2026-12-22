// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// Quiet toolbar action button styled by Phosphor.Style. Checked state uses Theme.accent, and
// hover shows the Theme.hover plate.
Story {
    Variant {
        name: "Default, checked, mnemonic and disabled"
        surface: true

        Row {
            spacing: Metrics.gap

            ToolButton {
                text: "Filter"
            }

            ToolButton {
                text: "Pinned"
                checkable: true
                checked: true
            }

            ToolButton {
                text: "&Sort"
            }

            ToolButton {
                text: "Unavailable"
                enabled: false
            }
        }
    }

    Variant {
        name: "Interactive toggle group"
        surface: true

        Row {
            spacing: Metrics.space4

            ToolButton {
                text: "Bold"
                checkable: true
                checked: true
            }

            ToolButton {
                text: "Italic"
                checkable: true
            }

            ToolButton {
                text: "Underline"
                checkable: true
            }
        }
    }
}
