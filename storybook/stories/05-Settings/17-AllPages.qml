// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages that have only rows, and the pages that use a kind of page again. With these, each entry of the
// navigation has a page.
Story {
    Variant {
        name: "General"

        FacetSettings {
            page: "general"
            whole: true
        }
    }

    Variant {
        name: "General, Windows to leave alone"

        FacetSettings {
            page: "general"
            tab: "Windows to leave alone"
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
        name: "Animations, Motion, Controls"

        FacetSettings {
            page: "animations-motion"
            tab: "Controls"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Animations, Motion, Mullion"

        FacetSettings {
            page: "animations-motion"
            tab: "Mullion"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Surfaces, On-screen displays"

        FacetSettings {
            page: "surfaces"
            tab: "On-screen displays"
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
        name: "Surfaces, Pointer"

        FacetSettings {
            page: "surfaces"
            tab: "Pointer"
            whole: true
        }
    }

    Variant {
        name: "Gestures on Plasma"

        FacetSettings {
            page: "gestures"
            whole: true
        }
    }

    Variant {
        name: "Gestures on Plasma, with the gestures of the modes and a conflict with KWin"

        FacetSettings {
            page: "gestures"
            variant: "modes"
            whole: true
        }
    }

    Variant {
        name: "Gestures that KWin also uses"

        FacetSettings {
            page: "gestures"
            variant: "conflict"
            whole: true
        }
    }

    Variant {
        name: "Compatibility on Plasma"

        FacetSettings {
            page: "compatibility"
            whole: true
        }
    }

    Variant {
        name: "Compatibility, Configuration on Plasma"

        FacetSettings {
            page: "compatibility"
            tab: "Configuration"
            whole: true
        }
    }
}
