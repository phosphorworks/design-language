// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages of Phosphor for the size, the position and the color of a screen.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Screens, Size and position: the map, the rows of one screen, and the saved arrangements"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Size and position"
            whole: true
        }
    }

    Variant {
        name: "Screens, Size and position, with five screens"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Size and position"
            variant: "many"
        }
    }

    Variant {
        name: "Screens, after a new resolution. The old one comes back by itself."

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Size and position"
            dialog: "confirm"
            dialogVariant: "resolution"
        }
    }

    Variant {
        name: "Screens, Color. Planned: the bit depth and the color profile"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Color"
            whole: true
        }
    }

    Variant {
        name: "Screens, Color, with HDR"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Color"
            variant: "hdr"
            whole: true
        }
    }

    Variant {
        name: "Size and position: values that are not the default"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Size and position"
            variant: "changed"
            whole: true
        }
    }
}
