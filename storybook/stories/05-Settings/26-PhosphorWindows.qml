// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The look of windows on the Phosphor desktop.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Windows, Borders and gaps"

        FacetSettings {
            modules: story.desk
            page: "windows"
            whole: true
        }
    }

    Variant {
        name: "Windows, Title bars: the themes, the buttons and the mouse"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Title bars"
            whole: true
        }
    }

    Variant {
        name: "Windows, Effects: blur, shadows and wobbly windows"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Effects"
            whole: true
        }
    }

    Variant {
        name: "Windows, Effects, with each section on"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Effects"
            variant: "on"
            whole: true
        }
    }

    Variant {
        name: "Windows, Privacy: apps that screen capture does not show. Planned: private windows"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Privacy"
            whole: true
        }
    }

    Variant {
        name: "Windows, Privacy: no apps"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Privacy"
            variant: "empty"
            whole: true
        }
    }

    Variant {
        name: "Fonts and icons"

        FacetSettings {
            modules: story.desk
            page: "fonts"
            whole: true
        }
    }

    Variant {
        name: "Borders and gaps: values that are not the default"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Borders and gaps"
            variant: "changed"
            whole: true
        }
    }
}
