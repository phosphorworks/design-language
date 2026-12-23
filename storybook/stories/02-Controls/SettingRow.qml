// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "A group of settings"

        SettingGroup {
            width: 560

            SettingRow {
                text: "Algorithm"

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
                        }
                    ]
                    value: "main"
                }
            }
            SettingRow {
                text: "Size of the main area"

                Slider {
                    from: 50
                    to: 66
                    value: 58
                    suffix: "%"
                }
            }
            SettingRow {
                text: "Smart gaps"

                Switch {
                    Accessible.name: "Smart gaps"
                }
            }
        }
    }

    Variant {
        name: "Sliders with values of different lengths: the tracks have the same two ends"

        SettingGroup {
            width: 560

            SettingRow {
                text: "Release grace period"

                Slider {
                    from: 0
                    to: 5000
                    value: 150
                    suffix: "ms"
                    Accessible.name: "Release grace period"
                }
            }
            SettingRow {
                text: "Edge threshold"

                Slider {
                    from: 0
                    to: 80
                    value: 20
                    suffix: "px"
                    Accessible.name: "Edge threshold"
                }
            }
        }
    }

    Variant {
        name: "One setting"

        SettingGroup {
            width: 560

            SettingRow {
                text: "Accent"

                SwatchPicker {
                    value: "blue"
                }
            }
        }
    }

    Variant {
        name: "A value that is not the default, with its reset"

        SettingGroup {
            width: 560

            SettingRow {
                text: "Gap between windows"
                modified: true

                Slider {
                    from: 0
                    to: 24
                    value: 16
                    suffix: "px"
                }
            }

            SettingRow {
                text: "Smart gaps"
                enabled: false

                Switch {
                    Accessible.name: "Smart gaps"
                }
            }
        }
    }

    Variant {
        name: "A long name gives way to its control"

        SettingGroup {
            width: 380

            SettingRow {
                text: "Restore the size that a window had before the snap"

                Switch {
                    checked: true
                    Accessible.name: "Restore size"
                }
            }
        }
    }
}
