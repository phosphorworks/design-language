// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The settings tabs that are a plan for Phosphor in Workspaces and Windows. Only the list of
// apps that a screencast does not show is in the app now. The tabs cover workspace modes, tags,
// sessions, scratchpads, window groups, picture-in-picture (PiP) portals and capture privacy.
Story {
    id: story

    readonly property var desk: ["placement", "phosphor", "lambent", "afterglow", "mullion"]

    Variant {
        name: "Planned. Workspaces, Tags and sessions: per-workspace modes, tags and project sessions"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "workspaces"
            tab: "Tags and sessions"
        }
    }

    Variant {
        name: "Planned. Workspaces, Scratchpads: scope precedence, dropdown size and named bindings"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "workspaces"
            tab: "Scratchpads"
        }
    }

    Variant {
        name: "Planned. Windows, Groups and portals: universal window groups and live picture-in-picture portals"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "windows"
            tab: "Groups and portals"
        }
    }

    Variant {
        name: "Windows, Privacy: apps that a screencast does not show. Planned: screen capture redaction"

        FacetSettings {
            modules: story.desk
            whole: true
            page: "windows"
            tab: "Privacy"
        }
    }
}
