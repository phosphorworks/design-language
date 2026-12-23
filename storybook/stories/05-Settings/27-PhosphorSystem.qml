// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages of Phosphor below System.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Accessibility"

        FacetSettings {
            modules: story.desk
            page: "accessibility"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Idle and lock"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Idle and lock"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Idle and lock, on a computer with no battery"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Idle and lock"
            variant: "none"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Battery"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Battery"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Battery, on a computer with no battery"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Battery"
            variant: "none"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Startup"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Startup"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Startup, with no commands"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Startup"
            variant: "empty"
            whole: true
        }
    }

    Variant {
        name: "Session and power, Environment"

        FacetSettings {
            modules: story.desk
            page: "session-power"
            tab: "Environment"
            whole: true
        }
    }
}
