// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Information"

        InlineMessage {
            width: 560
            text: "Scrolling applies to the screens that have no layout."
        }
    }

    Variant {
        name: "A warning with its one action"

        InlineMessage {
            width: 560
            kind: "warning"
            text: "PlasmaZones does not run. The changes apply when it starts."

            Button {
                text: "Start"
            }
        }
    }

    Variant {
        name: "An error that the user can close"

        InlineMessage {
            width: 560
            kind: "error"
            dismissable: true
            text: "The pack Aurora did not compile. Line 42 uses a uniform that the pack does not declare."
        }
    }

    Variant {
        name: "A success"

        InlineMessage {
            width: 560
            kind: "success"
            text: "Imported 3 layouts."
        }
    }
}
