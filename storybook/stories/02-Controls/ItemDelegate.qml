// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// List row styled by Phosphor.Style. The highlighted row uses Theme.selected and keeps Theme.text.
// Caller text renders as plain text so symbols such as ampersands and angle brackets stay literal.
Story {
    Variant {
        name: "Default, highlighted, literal symbols, elided and disabled"
        surface: true

        Column {
            width: 260
            spacing: Metrics.space2

            ItemDelegate {
                width: parent.width
                text: "Documents"
            }

            ItemDelegate {
                width: parent.width
                text: "Projects"
                highlighted: true
            }

            ItemDelegate {
                width: parent.width
                text: "R&D <drafts>"
            }

            ItemDelegate {
                width: parent.width
                text: "Long folder name that elides cleanly at the right edge"
            }

            ItemDelegate {
                width: parent.width
                text: "Archived"
                enabled: false
            }
        }
    }

    Variant {
        name: "Interactive list selection"
        surface: true

        Column {
            id: listColumn

            property int chosen: 1

            width: 260
            spacing: Metrics.space2

            Repeater {
                model: ["Monitor 1 (DP-1)", "Monitor 2 (HDMI-A-1)", "Virtual Display"]

                ItemDelegate {
                    required property int index
                    required property string modelData

                    width: listColumn.width
                    text: modelData
                    highlighted: listColumn.chosen === index
                    onClicked: listColumn.chosen = index
                }
            }
        }
    }
}
