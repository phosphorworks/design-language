// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages of Phosphor for the keyboard and the pointer devices.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Pointer, Devices: one row for each setting, with a column for each kind of device"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Devices"
            whole: true
        }
    }

    Variant {
        name: "Pointer, Devices, with no device"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Devices"
            variant: "none"
            whole: true
        }
    }

    Variant {
        name: "Pointer, Tablet and touch"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Tablet and touch"
            whole: true
        }
    }

    Variant {
        name: "Pointer, Look"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Look"
            whole: true
        }
    }

    Variant {
        name: "Keyboard"

        FacetSettings {
            modules: story.desk
            page: "keyboard"
            whole: true
        }
    }

    Variant {
        name: "Pointer, Look: a theme that is not installed"

        FacetSettings {
            modules: story.desk
            page: "pointer"
            tab: "Look"
            variant: "missing"
            whole: true
        }
    }
}
