// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Screen arrangement, screen profiles, HDR, and color profile pages for Phosphor in Facet.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow"]

    Variant {
        name: "Screens, Size and position: arrangement map, profiles, mode, scale, and variable refresh rate"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Size and position"
        }
    }

    Variant {
        name: "Screens, Color and HDR: HDR output, SDR brightness, bit depth, and ICC profile"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Color and HDR"
        }
    }
}
