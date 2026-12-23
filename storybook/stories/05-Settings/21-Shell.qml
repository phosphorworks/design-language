// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The settings of the shell, as pages of the Lambent module in Facet. They replace the workspace
// for the appearance that the shell had as a surface of its own. The shell keeps only the quick
// settings.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow"]

    Variant {
        name: "Planned. Wallpaper: the user selects a screen, then a picture"

        FacetSettings {
            modules: story.desk
            page: "wallpaper"
        }
    }

    Variant {
        name: "Planned. Wallpaper: the same picture on each screen"

        FacetSettings {
            modules: story.desk
            page: "wallpaper"
            variant: "all"
        }
    }

    Variant {
        name: "Planned. Style: a palette is a picture of its colors"

        FacetSettings {
            modules: story.desk
            page: "style"
        }
    }

    Variant {
        name: "Planned. Style, Presets: a preset is a small picture of the desktop"

        FacetSettings {
            modules: story.desk
            page: "style"
            tab: "Presets"
        }
    }

    Variant {
        name: "Planned. Style, Presets: a preset of the user has its two actions"

        FacetSettings {
            modules: story.desk
            page: "style"
            tab: "Presets"
            variant: "mine"
        }
    }

    Variant {
        name: "Planned. Bar: the widgets of the left part, in their order"

        FacetSettings {
            implicitHeight: 860
            modules: story.desk
            page: "bar"
        }
    }

    Variant {
        name: "Planned. Bar: the right part, with the tray and the system numbers"

        FacetSettings {
            modules: story.desk
            page: "bar"
            variant: "right"
        }
    }

    Variant {
        name: "Planned. Dock and apps: the dock, the apps that show and the pinned apps"

        FacetSettings {
            modules: story.desk
            page: "dock"
        }
    }

    Variant {
        name: "Planned. The dock is off. The apps of the bar keep their settings."

        FacetSettings {
            modules: story.desk
            page: "dock"
            variant: "off"
        }
    }
}
