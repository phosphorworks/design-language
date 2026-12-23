// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// How the pages change with the placement modes. A mode that comes from a package of its own adds a switch, a column
// and a page.
Story {
    Variant {
        name: "Three modes"

        FacetSettings {
            page: "window-behavior"
            tab: "New windows"
            whole: true
        }
    }

    Variant {
        name: "One more mode: a line or a column in the rows that it has, and a page in the list"

        FacetSettings {
            modes: ["snapping", "tiling", "scrolling", "monocle"]
            page: "window-behavior"
            tab: "New windows"
            whole: true
        }
    }

    Variant {
        name: "The switch of the new mode"

        FacetSettings {
            modes: ["snapping", "tiling", "scrolling", "monocle"]
            page: "general"
            variant: "fourth"
            whole: true
        }
    }

    Variant {
        name: "The page of the new mode"

        FacetSettings {
            modes: ["snapping", "tiling", "scrolling", "monocle"]
            page: "monocle-general"
            whole: true
        }
    }

    Variant {
        name: "A mode that is off has no column and no pages"

        FacetSettings {
            modes: ["snapping", "tiling"]
            page: "window-behavior"
            tab: "New windows"
            whole: true
        }
    }

    Variant {
        name: "One mode: a column becomes a usual row"

        FacetSettings {
            modes: ["tiling"]
            page: "window-behavior"
            tab: "New windows"
            whole: true
        }
    }

    Variant {
        name: "A mode that is not installed keeps its name"

        FacetSettings {
            page: "general"
            variant: "missing"
            whole: true
        }
    }

    Variant {
        name: "No mode: each window floats"

        FacetSettings {
            modes: []
            page: "general"
            whole: true
        }
    }
}
