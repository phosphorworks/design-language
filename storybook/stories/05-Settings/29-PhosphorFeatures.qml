// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The tabs that are a plan for Phosphor. Each planned section has a mark, and its rows are off.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Planned. Workspaces, Tags and scratchpads"

        FacetSettings {
            modules: story.desk
            page: "workspaces"
            tab: "Tags and scratchpads"
            whole: true
        }
    }

    Variant {
        name: "Planned. Windows, Groups"

        FacetSettings {
            modules: story.desk
            page: "windows"
            tab: "Groups"
            whole: true
        }
    }
}
