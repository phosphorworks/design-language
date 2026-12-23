// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The sidebar of Facet. Each app adds its pages as a module, and the list is in the order of
// subjects, not of apps. A heading names each subject.
Story {
    Variant {
        name: "On Plasma: the placement pages and the pages of PlasmaZones"

        FacetSettings {
            page: "library"
        }
    }

    Variant {
        name: "On the Phosphor desktop: Phosphor, Lambent and the terminal add their pages. Planned: the Look tab of Style"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "style"
        }
    }

    Variant {
        name: "The list scrolls to the current page"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "pointer"
        }
    }

    Variant {
        name: "An app that is one subject has one row, and a list of its own. Planned: the page Font"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-font"
        }
    }

    Variant {
        name: "The list of Animations. Transitions has a tab for each surface."

        FacetSettings {
            page: "animations-transitions"
            tab: "Desktop"
            variant: "closed"
        }
    }

    Variant {
        name: "A search shows the pages of each list, below the heading of their subject"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "snapping-general"
            filter: "windows"
        }
    }
}
