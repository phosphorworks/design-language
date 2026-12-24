// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The two quick settings that can end by themselves: do not disturb and keep awake. A press on the
// tile turns the setting on with no end. The page of the tile has the times. With a time, the tile
// shows when the setting ends in place of its name.
Story {
    Variant {
        name: "Keep awake: off, on, and on until a time"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {}
            }

            PanelFrame {
                QuickPanel {
                    awake: true
                }
            }

            PanelFrame {
                QuickPanel {
                    awake: true
                    awakeTime: "60"
                }
            }
        }
    }

    Variant {
        name: "The page of keep awake: off, on, and on until a time"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {
                    page: "awake"
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "awake"
                    awake: true
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "awake"
                    awake: true
                    awakeTime: "60"
                }
            }
        }
    }

    Variant {
        name: "The bar with keep awake off and on"

        Column {
            spacing: Metrics.gap

            BarStrip {}

            BarStrip {
                awake: true
            }
        }
    }

    Variant {
        name: "Do not disturb: off, on, and on until a time"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {}
            }

            PanelFrame {
                QuickPanel {
                    quiet: true
                }
            }

            PanelFrame {
                QuickPanel {
                    quiet: true
                    quietTime: "120"
                }
            }
        }
    }

    Variant {
        name: "The page of do not disturb: off, on, on until a time, and on until tomorrow"

        Grid {
            columns: 2
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {
                    page: "quiet"
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "quiet"
                    quiet: true
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "quiet"
                    quiet: true
                    quietTime: "120"
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "quiet"
                    quiet: true
                    quietTime: "tomorrow"
                }
            }
        }
    }

    Variant {
        name: "The bar with do not disturb off and on: the bell has a line through it"

        Column {
            spacing: Metrics.gap

            BarStrip {}

            BarStrip {
                quiet: true
            }
        }
    }

    Variant {
        name: "The notifications say why no card came, and turn do not disturb off"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                InboxPanel {
                    quiet: true
                    quietEnd: "12:24"
                    onQuietTurnedOff: quiet = false
                }
            }

            PanelFrame {
                InboxPanel {
                    items: []
                    quiet: true
                    onQuietTurnedOff: quiet = false
                }
            }
        }
    }

    Variant {
        name: "The two at the same time, each until a time"

        PanelFrame {
            QuickPanel {
                quiet: true
                quietTime: "tomorrow"
                awake: true
                awakeTime: "120"
            }
        }
    }

    Variant {
        name: "A command gave 45 minutes: the page has a row for that end"

        PanelFrame {
            QuickPanel {
                page: "awake"
                awake: true
                awakeTime: "45"
            }
        }
    }

    Variant {
        name: "A bar with no space for the bell: the status chip shows do not disturb"

        BarStrip {
            implicitWidth: 560
            hidden: ["media", "tray", "numbers", "bell"]
            quiet: true
        }
    }

    Variant {
        name: "A bar at the side, with the two on"

        SideBar {
            implicitHeight: 460
            quiet: true
            awake: true
        }
    }

    Variant {
        name: "The two on the bar with the least width: the volume goes away"

        BarStrip {
            implicitWidth: 560
            hidden: ["media", "tray", "numbers"]
            quiet: true
            awake: true
        }
    }

    Variant {
        name: "The keyboard focus on a time of the page"

        PanelFrame {
            QuickPanel {
                id: keyboardPanel

                page: "quiet"
                quiet: true
                quietTime: "30"

                // The second row, after the back button and the switch.
                Timer {
                    interval: 100
                    running: true
                    onTriggered: {
                        let item = keyboardPanel;
                        for (let step = 0; step < 4; ++step)
                            item = item.nextItemInFocusChain(true);
                        item.forceActiveFocus(Qt.TabFocusReason);
                    }
                }
            }
        }
    }
}
