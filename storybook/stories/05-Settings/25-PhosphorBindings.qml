// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Compositor shortcuts, command bindings with lock screen flags, mouse triggers, and hardware switches.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Shortcuts, Commands: a new binding, and the bindings that the user has"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "shortcuts"
            tab: "Commands"
        }
    }

    Variant {
        name: "Planned. Shortcuts, Mouse and switches: drag modifiers and lid or tablet triggers"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "shortcuts"
            tab: "Mouse and switches"
        }
    }

    Variant {
        name: "Shortcuts, Commands: a compositor action, and an active submap"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "shortcuts"
            tab: "Commands"
            variant: "action"
        }
    }

    Variant {
        name: "Shortcuts, Commands: the trigger waits for keys"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "shortcuts"
            tab: "Commands"
            variant: "record"
        }
    }
}
