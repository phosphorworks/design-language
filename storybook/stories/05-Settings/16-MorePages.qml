// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "The look of windows, and sections that are off"

        FacetSettings {
            page: "windows"
            whole: true
        }
    }

    Variant {
        name: "A picture above the group that changes it"

        FacetSettings {
            page: "overlays"
            whole: true
        }
    }

    Variant {
        name: "A layout with an effect of its own"

        FacetSettings {
            whole: true
            page: "overlays"
            tab: "Layouts"
            dirty: true
        }
    }

    Variant {
        name: "A list of workspaces with names"

        FacetSettings {
            page: "workspaces"
            tab: "Named workspaces"
            whole: true
        }
    }

    Variant {
        name: "No workspace with a name"

        FacetSettings {
            whole: true
            page: "workspaces"
            tab: "Named workspaces"
            variant: "empty"
        }
    }

    Variant {
        name: "The first tab of Workspaces"

        FacetSettings {
            page: "workspaces"
            whole: true
        }
    }

    Variant {
        name: "About the app"

        FacetSettings {
            whole: true
            page: "about"
            variant: "update"
        }
    }

    Variant {
        name: "The look of windows, with each section on"

        FacetSettings {
            page: "windows"
            variant: "on"
            whole: true
        }
    }

    Variant {
        name: "A name that another workspace has"

        FacetSettings {
            page: "workspaces"
            tab: "Named workspaces"
            variant: "taken"
            whole: true
        }
    }

    Variant {
        name: "The limit of workspaces"

        FacetSettings {
            page: "workspaces"
            variant: "limit"
            whole: true
        }
    }
}
