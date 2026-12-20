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
}
