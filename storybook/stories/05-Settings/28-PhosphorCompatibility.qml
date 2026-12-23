// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// X11 apps, the graphics card, the plugins and the configuration files.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Compatibility, X11 and graphics"

        FacetSettings {
            modules: story.desk
            page: "compatibility"
            tab: "X11 and graphics"
            whole: true
        }
    }

    Variant {
        name: "Compatibility, Plugins"

        FacetSettings {
            modules: story.desk
            page: "compatibility"
            tab: "Plugins"
            whole: true
        }
    }

    Variant {
        name: "Compatibility, Configuration"

        FacetSettings {
            modules: story.desk
            page: "compatibility"
            tab: "Configuration"
            whole: true
        }
    }

    Variant {
        name: "Compatibility, Configuration, with an error in a file"

        FacetSettings {
            modules: story.desk
            page: "compatibility"
            tab: "Configuration"
            variant: "error"
            whole: true
        }
    }
}
