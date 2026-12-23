// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages that have only rows, and the pages that use a kind of page again. With these, each
// entry of the navigation has a page.
Story {
    Variant {
        name: "Snapping, Zone overlay"

        FacetSettings {
            page: "snapping-overlay"
            whole: true
        }
    }

    Variant {
        name: "Snapping, Zone selector"

        FacetSettings {
            page: "snapping-selector"
            whole: true
        }
    }

    Variant {
        name: "Snapping, Windows"

        FacetSettings {
            page: "snapping-windows"
            whole: true
        }
    }

    Variant {
        name: "Tiling, Algorithms"

        FacetSettings {
            page: "tiling-algorithms"
            whole: true
        }
    }

    Variant {
        name: "Tiling, Windows"

        FacetSettings {
            page: "tiling-windows"
            whole: true
        }
    }

    Variant {
        name: "Scrolling, General"

        FacetSettings {
            page: "scrolling-general"
            whole: true
        }
    }

    Variant {
        name: "Scrolling, Columns"

        FacetSettings {
            page: "scrolling-columns"
            whole: true
        }
    }

    Variant {
        name: "Scrolling, Tabs"

        FacetSettings {
            page: "scrolling-tabs"
            whole: true
        }
    }

    Variant {
        name: "Scrolling, Windows"

        FacetSettings {
            page: "scrolling-windows"
            whole: true
        }
    }

    Variant {
        name: "Scrolling, Strip selector"

        FacetSettings {
            page: "scrolling-selector"
            whole: true
        }
    }

    Variant {
        name: "Scrolling, Templates"

        FacetSettings {
            page: "scrolling-templates"
            whole: true
        }
    }

    Variant {
        name: "Animations, General"

        FacetSettings {
            page: "animations-general"
            whole: true
        }
    }

    Variant {
        name: "General, with the graphics section of PlasmaZones"

        FacetSettings {
            page: "general"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Windows"

        FacetSettings {
            page: "animations-motion"
            tab: "Windows"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Dragging"

        FacetSettings {
            page: "animations-motion"
            tab: "Dragging"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Scrolling"

        FacetSettings {
            page: "animations-motion"
            tab: "Scrolling"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Side panels"

        FacetSettings {
            page: "animations-motion"
            tab: "Side panels"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Widgets"

        FacetSettings {
            page: "animations-motion"
            tab: "Widgets"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Editor"

        FacetSettings {
            page: "animations-motion"
            tab: "Editor"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Surfaces, OSDs"

        FacetSettings {
            page: "surfaces"
            tab: "OSDs"
            whole: true
        }
    }

    Variant {
        name: "Surfaces, Popups"

        FacetSettings {
            page: "surfaces"
            tab: "Popups"
            whole: true
        }
    }

    Variant {
        name: "Surfaces, Shell"

        FacetSettings {
            page: "surfaces"
            tab: "Shell"
            whole: true
        }
    }

    Variant {
        name: "Shortcuts, Quick slots"

        FacetSettings {
            page: "shortcuts"
            tab: "Quick slots"
            whole: true
        }
    }

    Variant {
        name: "Gestures, Placement"

        FacetSettings {
            page: "gestures"
            whole: true
        }
    }

    Variant {
        name: "Gestures, with a gesture that KWin also uses"

        FacetSettings {
            page: "gestures"
            variant: "conflict"
            whole: true
        }
    }

    Variant {
        name: "Surfaces, Pointer"

        FacetSettings {
            page: "surfaces"
            tab: "Pointer"
        }
    }
}
