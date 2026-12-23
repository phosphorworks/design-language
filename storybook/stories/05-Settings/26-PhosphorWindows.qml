// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Window title bar decorations, decoration themes, backdrop blur, wobbly windows, and fonts and icons.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Windows, Title bars: decoration theme picker, button side, actions, and shadows"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "windows"
            tab: "Title bars"
        }
    }

    Variant {
        name: "Windows, Effects: backdrop blur, wobbly windows and durations"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "windows"
            tab: "Effects"
        }
    }

    Variant {
        name: "Style, Fonts and icons: interface and fixed-width fonts, icon theme, and portal color scheme"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "style"
            tab: "Fonts and icons"
        }
    }
}
