// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Category"

        Chip {
            text: "Geometry"
        }
    }

    Variant {
        name: "With an icon"

        Chip {
            text: "Yours"
            iconName: "user"
        }
    }

    Variant {
        name: "Accent"

        Chip {
            text: "Active"
            iconName: "check"
            tone: "accent"
        }
    }

    Variant {
        name: "Success"

        Chip {
            text: "Added"
            tone: "success"
        }
    }

    Variant {
        name: "Warning"

        Chip {
            text: "Not installed"
            tone: "warning"
        }
    }

    Variant {
        name: "Danger"

        Chip {
            text: "Removed"
            tone: "danger"
        }
    }
}
