// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Accessibility, session idle timers, startup commands, and session environment pages.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Accessibility: screen zoom, color filters, and reduced motion"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "accessibility"
        }
    }

    Variant {
        name: "Session and power, Idle and lock: idle timers, sleep, and lock command"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "session-power"
            tab: "Idle and lock"
        }
    }

    Variant {
        name: "Session and power, Startup: commands on start and XDG autostart"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "session-power"
            tab: "Startup"
        }
    }

    Variant {
        name: "Session and power, Environment: session variables for started apps"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "session-power"
            tab: "Environment"
        }
    }
}
