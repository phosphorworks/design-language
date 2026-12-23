// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// What the placement modes share. A setting that differs for each mode has a column for each mode, so the same
// setting is on one page.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "New windows"

        FacetSettings {
            page: "window-behavior"
            tab: "New windows"
            whole: true
        }
    }

    Variant {
        name: "Dragging"

        FacetSettings {
            page: "window-behavior"
            tab: "Dragging"
            whole: true
        }
    }

    Variant {
        name: "Dragging, when each drag places the window"

        FacetSettings {
            page: "window-behavior"
            tab: "Dragging"
            variant: "always"
            whole: true
        }
    }

    Variant {
        name: "Drag selector"

        FacetSettings {
            page: "window-behavior"
            tab: "Drag selector"
            whole: true
        }
    }

    Variant {
        name: "Focus on Plasma"

        FacetSettings {
            page: "window-behavior"
            tab: "Focus"
            whole: true
        }
    }

    Variant {
        name: "New windows on the Phosphor desktop"

        FacetSettings {
            modules: story.desk
            page: "window-behavior"
            tab: "New windows"
            whole: true
        }
    }

    Variant {
        name: "Dragging on the Phosphor desktop"

        FacetSettings {
            modules: story.desk
            page: "window-behavior"
            tab: "Dragging"
            whole: true
        }
    }

    Variant {
        name: "Focus on the Phosphor desktop"

        FacetSettings {
            modules: story.desk
            page: "window-behavior"
            tab: "Focus"
            whole: true
        }
    }
}
