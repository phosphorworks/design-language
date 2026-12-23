// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "One trigger"

        TriggerList {
            label: "Triggers"
            triggers: [["Meta"]]
        }
    }

    Variant {
        name: "Keys and a mouse button"

        TriggerList {
            label: "Triggers"
            triggers: [["Meta", "Shift"], ["Alt", "Middle"]]
        }
    }

    Variant {
        name: "The app reads the keys"

        TriggerList {
            label: "Triggers"
            triggers: [["Meta", "Shift"], ["Alt", "Middle"]]
            capturing: 1
        }
    }

    Variant {
        name: "Full list"

        TriggerList {
            label: "Triggers"
            maximum: 3
            triggers: [["Meta"], ["Ctrl", "Alt"], ["Right"]]
        }
    }

    Variant {
        name: "A list that is wider than its maximum width goes on below"

        TriggerList {
            label: "Triggers"
            triggers: [["Meta", "Ctrl", "Shift"], ["Ctrl", "Alt", "Right"], ["Alt", "Middle"]]
        }
    }

    Variant {
        name: "In a row"

        SettingGroup {
            width: 420

            SettingRow {
                text: "Show the zones"

                TriggerList {
                    label: "Show the zones"
                    triggers: [["Meta"], ["Alt", "Right"]]
                }
            }
        }
    }
}
