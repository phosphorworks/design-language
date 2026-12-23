// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The one table of shortcuts, for all apps. The filter shows the shortcuts of one subject.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "On Plasma: placement, Mullion and the terminal in one table"

        FacetSettings {
            page: "shortcuts"
        }
    }

    Variant {
        name: "On the Phosphor desktop: the shell, commands and the mouse are in the same table"

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
        }
    }

    Variant {
        name: "A capture, a changed shortcut and a change to apply"

        FacetSettings {
            page: "shortcuts"
            variant: "capture"
            dirty: true
        }
    }

    Variant {
        name: "Two actions with the same shortcut"

        FacetSettings {
            page: "shortcuts"
            variant: "conflict"
        }
    }

    Variant {
        name: "A new shortcut that starts a command"

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
            variant: "new"
        }
    }

    Variant {
        name: "A search with no result"

        FacetSettings {
            page: "shortcuts"
            variant: "none"
        }
    }

    Variant {
        name: "The subject Commands. A command opens to its settings."

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
            variant: "commands"
            whole: true
        }
    }

    Variant {
        name: "The subject Mouse and switches"

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
            variant: "mouse and switches"
            whole: true
        }
    }

    Variant {
        name: "The subject Shell"

        FacetSettings {
            modules: story.desk
            page: "shortcuts"
            variant: "shell"
            whole: true
        }
    }

    Variant {
        name: "The subject Windows"

        FacetSettings {
            page: "shortcuts"
            variant: "windows"
            whole: true
        }
    }

    Variant {
        name: "The subject Tiling"

        FacetSettings {
            page: "shortcuts"
            variant: "tiling"
            whole: true
        }
    }

    Variant {
        name: "The subject Scrolling"

        FacetSettings {
            page: "shortcuts"
            variant: "scrolling"
            whole: true
        }
    }

    Variant {
        name: "The subject Workspaces"

        FacetSettings {
            page: "shortcuts"
            variant: "workspaces"
            whole: true
        }
    }

    Variant {
        name: "The subject Terminal. The leader is above its shortcuts."

        FacetSettings {
            page: "shortcuts"
            variant: "terminal"
            whole: true
        }
    }

    Variant {
        name: "Quick slots: one row for each slot, with a column for each mode"

        FacetSettings {
            page: "shortcuts"
            tab: "Quick slots"
            whole: true
        }
    }
}
