// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Placement
import Phosphor.Storybook.Shell

// The tabs of a column that shows one window at a time. The compositor draws them at the edge of
// the column. The current tab has the accent color.
Story {
    Variant {
        name: "Bars at the left edge: one segment for each window"

        ScreenScene {
            id: bars

            // The bar is 2 px inside the column, and the window starts 12 px after it.
            zones: [[22 / width, 0, 0.5 - 22 / width, 1], [0.5, 0, 0.5, 1]]
            focused: 0

            TabIndicator {
                x: Metrics.space10
                y: Metrics.space8
                width: 4
                height: bars.height - 2 * Metrics.space8
                current: 1
            }
        }
    }

    Variant {
        name: "Chips at the top edge: the title of each window"

        ScreenScene {
            id: chips

            // The chips are 2 px inside the column, and the window starts 5 px after them.
            zones: [[0, 39 / height, 0.5, 1 - 39 / height], [0.5, 0, 0.5, 1]]
            focused: 0

            TabIndicator {
                x: Metrics.space8
                y: Metrics.space10
                width: chips.width / 2 - Metrics.space12
                height: 28
                style: "chips"
                edge: "top"
            }
        }
    }

    Variant {
        name: "A window that needs the user has the danger color"

        Row {
            spacing: Metrics.gapSection

            TabIndicator {
                width: 4
                height: 120
                fraction: 1
                urgent: 2
            }

            TabIndicator {
                width: 28
                height: 280
                fraction: 1
                style: "chips"
                urgent: 2
            }

            TabIndicator {
                width: 300
                height: 28
                fraction: 1
                style: "chips"
                edge: "top"
                current: 1
                urgent: 0
            }
        }
    }
}
