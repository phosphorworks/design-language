// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// XWayland scaling, GPU selection, Luau compositor plugins, and live configuration controls for Phosphor.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Compatibility, XWayland and GPU: scaling, primary GPU and direct scanout"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "compatibility"
            tab: "XWayland and GPU"
        }
    }

    Variant {
        name: "Compatibility, Plugins: Luau compositor plugins. Planned: the switches for the API v2 hooks"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "compatibility"
            tab: "Plugins"
        }
    }

    Variant {
        name: "Compatibility, Configuration: live reload and validation. Planned: JSON Schema export"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "compatibility"
            tab: "Configuration"
        }
    }
}
