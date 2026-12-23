// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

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
            whole: true
            page: "snapping-general"
            variant: "changed"
            dirty: true
        }
    }

    Variant {
        name: "A message about the state of the page"

        FacetSettings {
            whole: true
            page: "snapping-general"
            variant: "message"
        }
    }
}
