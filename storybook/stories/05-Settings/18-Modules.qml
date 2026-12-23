// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// How the module of one app adds to the page of a different app, and the states of a module.
Story {
    Variant {
        name: "A section from a different app shows the name of that app"

        FacetSettings {
            whole: true
            page: "workspaces"
        }
    }

    Variant {
        name: "The same page on the Phosphor desktop does not have the section for KWin"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent"]
            whole: true
            page: "workspaces"
        }
    }

    Variant {
        name: "A section that did not load. The other sections work."

        FacetSettings {
            whole: true
            page: "workspaces"
            variant: "broken"
        }
    }

    Variant {
        name: "A tab from a different app: Phosphor adds the size and the position of a screen"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent"]
            whole: true
            page: "screens"
            tab: "Size and position"
        }
    }

    Variant {
        name: "The host does not run. The module changes the settings file."

        FacetSettings {
            whole: true
            page: "snapping-general"
            host: "stopped"
        }
    }

    Variant {
        name: "A module loads when the user opens one of its pages"

        FacetSettings {
            modules: ["placement", "plasmazones", "afterglow"]
            page: "terminal-colors"
            moduleState: "loading"
        }
    }

    Variant {
        name: "A module that stopped Facet at the last start"

        FacetSettings {
            modules: ["placement", "plasmazones", "afterglow"]
            page: "terminal-colors"
            moduleState: "stopped"
        }
    }

    Variant {
        name: "A module for a different version of Facet"

        FacetSettings {
            modules: ["placement", "plasmazones", "afterglow"]
            page: "terminal-colors"
            moduleState: "refused"
        }
    }

    Variant {
        name: "About has one row for each module"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow", "mullion"]
            whole: true
            page: "about"
        }
    }

    Variant {
        name: "About shows the module that has a problem"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow", "mullion"]
            whole: true
            page: "about"
            variant: "stopped"
        }
    }
}
