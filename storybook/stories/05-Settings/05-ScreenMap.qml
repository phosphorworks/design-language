// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The map of the screens. Each screen has a mode and a layout of its own.
Story {
    Variant {
        name: "The map shows the layout of each screen. The rows below are for the selected screen."

        FacetSettings {
            page: "screens"
        }
    }

    Variant {
        name: "A screen with tiling has an algorithm"

        FacetSettings {
            page: "screens"
            variant: "tiling"
        }
    }

    Variant {
        name: "A screen with scrolling has a template"

        FacetSettings {
            page: "screens"
            variant: "scrolling"
        }
    }

    Variant {
        name: "A layout that is not installed keeps its name"

        FacetSettings {
            page: "screens"
            variant: "missing"
        }
    }

    Variant {
        name: "PlasmaZones does not give the state of the screens"

        FacetSettings {
            page: "screens"
            variant: "stopped"
        }
    }
}
