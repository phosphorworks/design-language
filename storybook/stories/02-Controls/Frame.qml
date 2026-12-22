// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// A card container styled by Phosphor.Style. Frame groups related rows on Theme.card with
// Metrics.radiusCard corners and no shadow.
Story {
    Variant {
        name: "Grouped rows inside a Frame on a surface"
        surface: true

        Frame {
            width: 340

            Column {
                width: parent.width

                SettingRow {
                    width: parent.width
                    text: "Show seconds"

                    Switch {
                        checked: true
                    }
                }

                SettingRow {
                    width: parent.width
                    text: "Use 24-hour clock"

                    Switch {
                        checked: false
                    }
                }
            }
        }
    }

    Variant {
        name: "Summary card with header and body text"
        surface: true

        Frame {
            width: 340
            topPadding: Metrics.padCard
            bottomPadding: Metrics.padCard

            Column {
                width: parent.width
                spacing: Metrics.space6

                Label {
                    text: "Display profile"
                    font.pixelSize: Metrics.textHeading
                    font.weight: Metrics.weightStrong
                }

                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    text: "Frame uses Theme.card to separate one group of controls from the surface."
                    color: Theme.muted
                }
            }
        }
    }
}
