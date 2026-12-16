// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Compositor shortcuts, command bindings with lock screen flags, mouse triggers, and hardware switches.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow"]

    Variant {
        name: "Shortcuts, Commands: shell commands with key recorder, lock screen, and repeat flags"

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
            tab: "Commands"
        }
    }

    Variant {
        name: "Shortcuts, Mouse and switches: drag modifiers and lid or tablet triggers"

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
            tab: "Mouse and switches"
        }
    }
}
