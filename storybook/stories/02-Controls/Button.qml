// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// PushButton is the Phosphor.Design button that Phosphor.Style.Button mirrors. Components inside
// Phosphor.Design use PushButton directly so the module does not import QtQuick.Controls.
Story {
    Variant {
        name: "Default"

        Button {
            text: "Discard"
        }
    }

    Variant {
        name: "Accent fill"

        Button {
            text: "Apply"
            highlighted: true
        }
    }

    Variant {
        name: "Quiet"

        Button {
            text: "Cancel"
            flat: true
        }
    }

    Variant {
        name: "Disabled"

        Button {
            text: "Apply"
            highlighted: true
            enabled: false
        }
    }

    Variant {
        name: "PushButton: default, accent fill, quiet and disabled"
        surface: true

        Row {
            spacing: Metrics.gap

            PushButton {
                text: "Discard"
            }

            PushButton {
                text: "&Save"
                highlighted: true
            }

            PushButton {
                text: "Cancel"
                flat: true
            }

            PushButton {
                text: "Apply"
                highlighted: true
                enabled: false
            }
        }
    }
}
