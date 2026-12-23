// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages below Appearance and Workspaces.
Story {
    Variant {
        name: "Windows, Borders and gaps"

        FacetSettings {
            page: "windows"
            whole: true
        }
    }

    Variant {
        name: "Windows, Borders and gaps, with a custom gap for each edge"

        FacetSettings {
            page: "windows"
            variant: "edges"
            whole: true
        }
    }

    Variant {
        name: "Windows, Title bars on Plasma"

        FacetSettings {
            page: "windows"
            tab: "Title bars"
            whole: true
        }
    }

    Variant {
        name: "Windows, Effects on Plasma"

        FacetSettings {
            page: "windows"
            tab: "Effects"
            whole: true
        }
    }

    Variant {
        name: "Overlays: a picture above the rows that change it"

        FacetSettings {
            page: "overlays"
            whole: true
        }
    }

    Variant {
        name: "Overlays, Layouts: a layout with a pack of its own"

        FacetSettings {
            page: "overlays"
            tab: "Layouts"
            dirty: true
            whole: true
        }
    }

    Variant {
        name: "Overlays, On-screen displays"

        FacetSettings {
            page: "overlays"
            tab: "On-screen displays"
            whole: true
        }
    }

    Variant {
        name: "Fonts and icons on Plasma"

        FacetSettings {
            page: "fonts"
            whole: true
        }
    }

    Variant {
        name: "Shaders"

        FacetSettings {
            page: "shaders"
            whole: true
        }
    }

    Variant {
        name: "Shaders that react to audio"

        FacetSettings {
            page: "shaders"
            variant: "on"
            whole: true
        }
    }

    Variant {
        name: "Workspaces, Behavior on Plasma"

        FacetSettings {
            page: "workspaces"
            whole: true
        }
    }

    Variant {
        name: "Workspaces, Behavior on Plasma, before the user accepts the change of KWin"

        FacetSettings {
            page: "workspaces"
            variant: "consent"
            whole: true
        }
    }

    Variant {
        name: "Workspaces, Named workspaces"

        FacetSettings {
            page: "workspaces"
            tab: "Named workspaces"
            whole: true
        }
    }

    Variant {
        name: "No workspace with a name"

        FacetSettings {
            page: "workspaces"
            tab: "Named workspaces"
            variant: "empty"
            whole: true
        }
    }

    Variant {
        name: "A name that a different workspace has"

        FacetSettings {
            page: "workspaces"
            tab: "Named workspaces"
            variant: "taken"
            whole: true
        }
    }

    Variant {
        name: "About the app"

        FacetSettings {
            page: "about"
            variant: "update"
            whole: true
        }
    }
}
