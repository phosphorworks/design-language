// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Parameters"

        SettingGroup {
            width: 440

            ParamRow {
                text: "Width"

                Slider {
                    from: 0
                    to: 48
                    value: 18
                    suffix: "px"
                }
            }

            ParamRow {
                text: "Softness"
                locked: true

                Slider {
                    from: 0
                    to: 1
                    stepSize: 0.01
                    value: 0.62
                    decimals: 2
                }
            }

            ParamRow {
                text: "Color"

                ColorButton {
                    color: Theme.accent
                }
            }

            ParamRow {
                text: "Texture"
                lockable: false

                Button {
                    text: "Choose an image"
                }
            }
        }
    }

    Variant {
        name: "In a narrow dialog. Each row keeps the place of the reset button, so a name stays the same after a change."

        SettingGroup {
            width: 412

            ParamRow {
                text: "Audio Reactivity"
                reservesReset: true

                Slider {
                    implicitWidth: 130 + leftInset + rightInset
                    from: 0
                    to: 1
                    stepSize: 0.001
                    value: 0.139
                    decimals: 3
                }
            }

            ParamRow {
                text: "Terrain Scale"
                modified: true
                reservesReset: true

                Slider {
                    implicitWidth: 130 + leftInset + rightInset
                    from: 0
                    to: 1
                    stepSize: 0.001
                    value: 0.139
                    decimals: 3
                }
            }

            ParamRow {
                text: "Blocks"
                modified: true
                reservesReset: true

                SpinBox {
                    from: 2
                    to: 64
                    value: 24
                }
            }

            ParamRow {
                text: "Shape"
                modified: true
                reservesReset: true

                ComboBox {
                    width: 180
                    model: ["Cube", "Sphere"]
                }
            }

            ParamRow {
                text: "Follow the beat"
                modified: true
                reservesReset: true

                Switch {
                    checked: true
                }
            }

            ParamRow {
                text: "Glow color"
                modified: true
                reservesReset: true

                ColorButton {
                    color: Theme.accent
                }
            }

            ParamRow {
                text: "Texture"
                lockable: false
                modified: true
                reservesReset: true

                Button {
                    text: "star.png"
                }
            }
        }
    }
}
