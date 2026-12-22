// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "In the bar: the number is the default. Meters and traces are choices of the user."
        surface: true

        Row {
            spacing: Metrics.space4

            StatsChip {}
            StatsChip {
                style: "meters"
            }
            StatsChip {
                style: "traces"
            }
        }
    }

    Variant {
        name: "All resources"

        PanelFrame {
            StatsPanel {}
        }
    }

    Variant {
        name: "The processor, open: the history of 1, 5 or 15 minutes, each core, the clock and the temperature"

        Row {
            spacing: Metrics.gapLoose

            Repeater {
                model: [1, 5, 15]

                PanelFrame {
                    required property int modelData

                    StatsPanel {
                        open: "cpu"
                        minutes: parent.parent.modelData
                    }
                }
            }
        }
    }

    Variant {
        name: "The memory, open: the total and the swap"

        PanelFrame {
            StatsPanel {
                open: "memory"
            }
        }
    }

    Variant {
        name: "A resource with a level, open"

        PanelFrame {
            StatsPanel {
                open: "storage"
            }
        }
    }

    Variant {
        name: "A drive that is almost full has the danger color"

        PanelFrame {
            StatsPanel {
                patch: ({
                        "storage": {
                            "value": "806 GB",
                            "level": 0.96,
                            "alert": true
                        }
                    })
            }
        }
    }

    Variant {
        name: "A computer with no graphics card has no row for it"

        PanelFrame {
            StatsPanel {
                without: ["gpu"]
            }
        }
    }

    Variant {
        name: "No network connection"

        PanelFrame {
            StatsPanel {
                patch: ({
                        "network": {
                            "value": "0 MB/s",
                            "history": [0.3, 0.2, 0.1, 0, 0, 0, 0, 0, 0, 0, 0, 0]
                        }
                    })
            }
        }
    }
}
