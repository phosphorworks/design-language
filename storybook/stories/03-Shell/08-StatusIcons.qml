// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The settings of the status icons. The shell has them until the settings app exists. The bar has one
// status chip that opens the quick settings, so an icon has no menu of its own.
Story {
    Variant {
        name: "The place of these settings is not final"

        InlineMessage {
            width: 900
            text: "The shell has these settings only until the settings app exists. Then the Bar page of the settings app replaces them. See the story Shell in Settings."
        }
    }

    Variant {
        name: "The icons in the bar, their number and their order"

        PanelFrame {
            StatusIconsPanel {}
        }
    }

    Variant {
        name: "Two icons in the bar: the quick settings have the others"

        PanelFrame {
            StatusIconsPanel {
                maxVisible: 2
                showBatteryPercentage: false
            }
        }
    }

    Variant {
        name: "Two icons in the bar, and keep awake is on: the limit does not count it"

        PanelFrame {
            StatusIconsPanel {
                maxVisible: 2
                showBatteryPercentage: false
                active: ["awake", "battery", "bluetooth"]
            }
        }
    }

    Variant {
        name: "The shell could not save the order"

        PanelFrame {
            StatusIconsPanel {
                errorText: "Could not save icon order. Try again."
            }
        }
    }
}
