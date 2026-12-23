// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// A list at the left and the editor of the selected item at the right. The menus have all conditions and all actions.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "The list, and the editor of the selected rule"

        FacetSettings {
            page: "rules"
        }
    }

    Variant {
        name: "A question before a rule goes away"

        FacetSettings {
            page: "rules"
            variant: "delete"
        }
    }

    Variant {
        name: "No rules"

        FacetSettings {
            page: "rules"
            variant: "empty"
        }
    }

    Variant {
        name: "Rules that changed in the file during an edit"

        FacetSettings {
            page: "rules"
            variant: "disk"
            dirty: true
            whole: true
        }
    }

    Variant {
        name: "On the Phosphor desktop: rules for the surfaces of the shell"

        FacetSettings {
            modules: story.desk
            page: "rules"
            whole: true
        }
    }

    Variant {
        name: "All conditions, by subject"

        FacetSettings {
            page: "rules"
            variant: "conditions"
            whole: true
        }
    }

    Variant {
        name: "All actions, by subject"

        FacetSettings {
            page: "rules"
            variant: "actions"
            whole: true
        }
    }
}
