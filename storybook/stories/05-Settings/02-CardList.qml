// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// A row for each event of one kind. An event has the values of its parent until the user changes one.
Story {
    Variant {
        name: "Windows. One row is open."

        FacetSettings {
            page: "animations-transitions"
            whole: true
        }
    }

    Variant {
        name: "On-screen displays, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "On-screen displays"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Overlays, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "Overlays"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Workspaces, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "Workspaces"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Shell, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "Shell"
            variant: "closed"
            whole: true
        }
    }
}
