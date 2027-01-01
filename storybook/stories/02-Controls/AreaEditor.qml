// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "A part of a tablet"

        AreaEditor {
            label: "Active area"
            area: Qt.rect(0.1, 0.1, 0.8, 0.8)
            onEdited: next => area = next
        }
    }

    Variant {
        name: "The full tablet"

        AreaEditor {
            label: "Active area"
            onEdited: next => area = next
        }
    }

    Variant {
        name: "The smallest area"

        AreaEditor {
            label: "Active area"
            area: Qt.rect(0.45, 0.45, 0.1, 0.1)
            onEdited: next => area = next
        }
    }

    Variant {
        name: "A value past the edge"

        AreaEditor {
            label: "Active area"
            area: Qt.rect(0.7, 0.6, 0.6, 0.6)
            onEdited: next => area = next
        }
    }

    Variant {
        name: "Disabled"

        AreaEditor {
            enabled: false
            label: "Active area"
            area: Qt.rect(0.1, 0.1, 0.8, 0.8)
        }
    }
}
