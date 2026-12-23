// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The gestures of the touchpad and the edges of the screen, for Phosphor and for each placement mode.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Gestures, Touchpad: the gestures of all modes"

        FacetSettings {
            modules: story.desk
            page: "gestures"
            whole: true
        }
    }

    Variant {
        name: "Gestures, Touchpad, with the gestures of each mode"

        FacetSettings {
            modules: story.desk
            page: "gestures"
            variant: "modes"
            whole: true
        }
    }

    Variant {
        name: "Gestures, Screen edges"

        FacetSettings {
            modules: story.desk
            page: "gestures"
            tab: "Screen edges"
            whole: true
        }
    }
}
