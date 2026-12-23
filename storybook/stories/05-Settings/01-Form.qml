// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// A page with only rows. The states of a row are the same on each page.
Story {
    Variant {
        name: "Sections of settings. The sidebar shows the list of Snapping."

        FacetSettings {
            page: "snapping-general"
            whole: true
        }
    }

    Variant {
        name: "Values that are not the default, and a change to apply"

        FacetSettings {
            page: "window-behavior"
            tab: "New windows"
            variant: "changed"
            dirty: true
            whole: true
        }
    }

    Variant {
        name: "The values of one screen"

        FacetSettings {
            page: "scrolling-columns"
            variant: "screen"
            whole: true
        }
    }
}
