// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The page of Mullion, the layout editor. Layouts stay on the pages of each placement mode.
Story {
    Variant {
        name: "Mullion: grid, snapping, background, labels and shortcuts"

        FacetSettings {
            page: "editor"
            whole: true
        }
    }

    Variant {
        name: "Values that are not the default, and a change to apply"

        FacetSettings {
            whole: true
            page: "editor"
            variant: "changed"
            dirty: true
        }
    }
}
