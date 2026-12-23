// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Screen corners, touchpad swipes, edge drag switch, and keyboard layout pages for Phosphor in Facet.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Gestures: screen corners, touchpad swipes, and edge drag switch"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "gestures"
            tab: "Swipes and corners"
        }
    }

    Variant {
        name: "Keyboard: layouts, options, per-window layout, Num Lock, and repeat"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "keyboard"
        }
    }
}
