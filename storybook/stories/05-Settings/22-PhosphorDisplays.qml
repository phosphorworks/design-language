// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The screen arrangement, screen profiles and HDR pages for Phosphor in Facet.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Screens, Size and position: arrangement map, profiles, mode, scale, and variable refresh rate"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "screens"
            tab: "Size and position"
        }
    }

    Variant {
        name: "Screens, Color and HDR: HDR output and SDR brightness. Planned: bit depth and color profile"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "screens"
            tab: "Color and HDR"
        }
    }
}
