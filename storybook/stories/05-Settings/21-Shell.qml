// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The settings of the shell, as pages of the Lambent module in Facet.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Wallpaper: the user selects a screen, then a picture"

        FacetSettings {
            modules: story.desk
            page: "wallpaper"
            whole: true
        }
    }

    Variant {
        name: "Wallpaper: the same picture on all screens, with the colors of the desktop from it"

        FacetSettings {
            modules: story.desk
            page: "wallpaper"
            variant: "colors"
            whole: true
        }
    }

    Variant {
        name: "Style: a palette is a picture of its colors"

        FacetSettings {
            modules: story.desk
            page: "style"
            whole: true
        }
    }

    Variant {
        name: "Style, Presets: a preset is a small picture of the desktop"

        FacetSettings {
            modules: story.desk
            page: "style"
            tab: "Presets"
        }
    }

    Variant {
        name: "Style, Presets: a preset of the user has its two actions"

        FacetSettings {
            modules: story.desk
            page: "style"
            tab: "Presets"
            variant: "mine"
        }
    }

    Variant {
        name: "Bar: the widgets of the left part, in their order"

        FacetSettings {
            modules: story.desk
            page: "bar"
            whole: true
        }
    }

    Variant {
        name: "Bar: the widget of the center"

        FacetSettings {
            modules: story.desk
            page: "bar"
            variant: "center"
            whole: true
        }
    }

    Variant {
        name: "Bar: the widgets of the right part"

        FacetSettings {
            modules: story.desk
            page: "bar"
            variant: "right"
            whole: true
        }
    }

    Variant {
        name: "Bar, Tray and status"

        FacetSettings {
            modules: story.desk
            page: "bar"
            tab: "Tray and status"
            whole: true
        }
    }

    Variant {
        name: "Bar, System numbers"

        FacetSettings {
            modules: story.desk
            page: "bar"
            tab: "System numbers"
            whole: true
        }
    }

    Variant {
        name: "Bar, Media"

        FacetSettings {
            modules: story.desk
            page: "bar"
            tab: "Media"
            whole: true
        }
    }

    Variant {
        name: "Dock and apps. The dock is off until the user turns it on."

        FacetSettings {
            modules: story.desk
            page: "dock"
            whole: true
        }
    }

    Variant {
        name: "Dock and apps, with the dock on"

        FacetSettings {
            modules: story.desk
            page: "dock"
            variant: "on"
            whole: true
        }
    }

    Variant {
        name: "Notifications"

        FacetSettings {
            modules: story.desk
            page: "notifications"
            whole: true
        }
    }

    Variant {
        name: "Notifications, with no rules for apps"

        FacetSettings {
            modules: story.desk
            page: "notifications"
            variant: "empty"
            whole: true
        }
    }

    Variant {
        name: "Notifications, Bell"

        FacetSettings {
            modules: story.desk
            page: "notifications"
            tab: "Bell"
            whole: true
        }
    }

    Variant {
        name: "Lock screen"

        FacetSettings {
            modules: story.desk
            page: "lock-screen"
            whole: true
        }
    }

    Variant {
        name: "Night light"

        FacetSettings {
            modules: story.desk
            page: "night-light"
            whole: true
        }
    }

    Variant {
        name: "Night light from sunset to sunrise needs a place"

        FacetSettings {
            modules: story.desk
            page: "night-light"
            variant: "sunset"
            whole: true
        }
    }
}
