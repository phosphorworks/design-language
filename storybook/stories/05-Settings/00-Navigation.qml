// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The sidebar of Facet. Each app adds its pages as a module, and the list is in the order of the subjects. A page
// that no app of the desktop has does not show.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "On Plasma: the placement pages, the pages of PlasmaZones, the terminal and Mullion"

        FacetSettings {
            page: "window-behavior"
        }
    }

    Variant {
        name: "On the Phosphor desktop: Phosphor and Lambent add their pages"

        FacetSettings {
            modules: story.desk
            page: "window-behavior"
        }
    }

    Variant {
        name: "The list scrolls to the current page"

        FacetSettings {
            modules: story.desk
            page: "pointer"
        }
    }

    Variant {
        name: "Mullion is below Apps, beside the terminal"

        FacetSettings {
            page: "editor"
        }
    }

    Variant {
        name: "Mullion on the Phosphor desktop"

        FacetSettings {
            modules: story.desk
            page: "editor"
        }
    }

    Variant {
        name: "An app that is one subject has one row, and a list of its own"

        FacetSettings {
            modules: story.desk
            page: "terminal-font"
        }
    }

    Variant {
        name: "The list of Animations. Transitions has a tab for each surface."

        FacetSettings {
            page: "animations-transitions"
            tab: "Workspaces"
            variant: "closed"
        }
    }

    Variant {
        name: "A search shows the pages of each list, below the heading of their subject"

        FacetSettings {
            modules: story.desk
            page: "snapping-general"
            filter: "windows"
        }
    }

    Variant {
        name: "All pages on Plasma, with their tabs"

        SettingsTree {
            title: "Settings on Plasma"
        }
    }

    Variant {
        name: "All pages on the Phosphor desktop, with their tabs"

        SettingsTree {
            title: "Settings on the Phosphor desktop"
            modules: story.desk
        }
    }
}
