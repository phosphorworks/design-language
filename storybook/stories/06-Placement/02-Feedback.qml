// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Placement
import Phosphor.Storybook.Shell

// The display that answers a key which moves a window. It shows only what the screen does not
// show. That is the number of a zone, a level, a state and the reason for a key that did nothing.
// A result that the user sees on the screen has no display: a rotation, a new focus, a scroll.
//
// The result has one of five forms. A result that has a position shows a picture of it. A result
// that has a level shows a meter. Only a key that did nothing shows a sentence.
Story {
    Variant {
        name: "On the screen: the window went to zone 3"

        ScreenScene {
            focused: 2

            FeedbackOsd {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Metrics.space24 * 2
                form: "zone"
                selected: [3]
                text: "Zone 3"
            }
        }
    }

    Variant {
        name: "A position: move, snap and push, two zones for a swap, many zones for a span"

        Column {
            spacing: Metrics.gapLoose

            FeedbackOsd {
                form: "zone"
                selected: [3]
                text: "Zone 3"
            }

            FeedbackOsd {
                form: "zone"
                selected: [1, 2]
                iconName: "sync"
                text: "Zones 1 and 2"
            }

            FeedbackOsd {
                form: "zone"
                selected: [2, 3]
                text: "Zones 2 to 3"
            }
        }
    }

    Variant {
        name: "A level: the meter shows the limit, so the limit has no message"

        Column {
            spacing: Metrics.gapLoose

            FeedbackOsd {
                form: "level"
                iconName: "tiling"
                text: "Main area"
                value: 0.6
                number: "60%"
            }

            FeedbackOsd {
                form: "level"
                iconName: "tiling"
                text: "Main area"
                value: 1
                number: "90%"
            }

            Osd {
                iconName: "tiling"
                text: "Main windows"

                trailing: Chip {
                    text: "2"
                }
            }
        }
    }

    Variant {
        name: "A state of the window that is on or off"

        Column {
            spacing: Metrics.gapLoose

            FeedbackOsd {
                form: "state"
                iconName: "fullscreen"
                text: "Full column"
            }

            FeedbackOsd {
                form: "state"
                iconName: "tabs"
                text: "Tabs"
                on: false
            }

            Osd {
                iconName: "float"
                text: "Floating"
            }

            Osd {
                iconName: "tiling"
                text: "Tiled"
            }
        }
    }

    Variant {
        name: "The key did nothing: one sentence gives the reason. It is not an error."

        Column {
            spacing: Metrics.gapLoose

            Osd {
                iconName: "info"
                text: "No window is in that direction."
            }

            Osd {
                iconName: "info"
                text: "No window has the focus."
            }

            Osd {
                iconName: "info"
                text: "This screen has no layout."
            }

            Osd {
                iconName: "lock"
                text: "The layout is locked."
            }
        }
    }

    Variant {
        name: "The app did not complete the action: the danger color"

        Column {
            spacing: Metrics.gapLoose

            FeedbackOsd {
                form: "failed"
                iconName: "warning"
                text: "The window did not move."
            }

            FeedbackOsd {
                form: "failed"
                iconName: "warning"
                text: "The virtual screens did not change places."
            }
        }
    }
}
