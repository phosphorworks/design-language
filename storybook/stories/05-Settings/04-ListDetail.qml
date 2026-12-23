// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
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
        name: "Rules that changed on the disk during an edit"

        FacetSettings {
            page: "rules"
            variant: "disk"
            whole: true
            dirty: true
        }
    }
}
