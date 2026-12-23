// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// How the module of one app adds to the page of a different app, and the states of a module.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Workspaces on the Phosphor desktop has the rows of Phosphor, and no section for KWin"

        FacetSettings {
            modules: story.desk
            page: "workspaces"
            whole: true
        }
    }

    Variant {
        name: "Workspaces with a fixed number"

        FacetSettings {
            modules: story.desk
            page: "workspaces"
            variant: "fixed"
            whole: true
        }
    }

    Variant {
        name: "A tab from a different app: Phosphor adds the size and the position of a screen"

        FacetSettings {
            modules: story.desk
            page: "screens"
            tab: "Size and position"
            whole: true
        }
    }

    Variant {
        name: "PlasmaZones does not run. The module changes the settings file."

        FacetSettings {
            page: "snapping-general"
            host: "stopped"
            whole: true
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
            modules: story.desk
            page: "about"
            whole: true
        }
    }

    Variant {
        name: "About shows the module that has a problem"

        FacetSettings {
            modules: story.desk
            page: "about"
            variant: "stopped"
            whole: true
        }
    }
}
