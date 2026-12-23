// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Pointer, touchpad, tablet, and focus pages for Phosphor in Facet.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Pointer, Mouse: speed, acceleration, scrolling, and per-device selection"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "pointer"
            tab: "Mouse"
        }
    }

    Variant {
        name: "Pointer, Touchpad: tap, off while you type, click method, and scrolling"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "pointer"
            tab: "Touchpad"
        }
    }

    Variant {
        name: "Pointer, Tablet and touch: screen mapping and calibration"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "pointer"
            tab: "Tablet and touch"
        }
    }

    Variant {
        name: "Pointer, Look and focus: theme and focus policy. Planned: directional focus"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "pointer"
            tab: "Look and focus"
        }
    }
}
