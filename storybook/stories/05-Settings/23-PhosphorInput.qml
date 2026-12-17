// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Pointer, touchpad, tablet, and focus pages for Phosphor in Facet.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow"]

    Variant {
        name: "Pointer, Mouse: speed, acceleration, scrolling, and per-device selection"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Mouse"
        }
    }

    Variant {
        name: "Pointer, Touchpad: tap, off while you type, click method, and scrolling"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Touchpad"
        }
    }

    Variant {
        name: "Pointer, Tablet and touch: screen mapping and calibration"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Tablet and touch"
        }
    }

    Variant {
        name: "Pointer, Look and focus: theme, focus policy and directional edge handoff"

        FacetSettings {
            implicitHeight: 860
            modules: story.desk
            page: "pointer"
            tab: "Look and focus"
        }
    }
}
