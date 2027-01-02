// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "A bezier curve. The user moves the two handles."

        FacetSettings {
            page: "animations-transitions"
            dialog: "curve"
        }
    }

    Variant {
        name: "A spring. The graph has no handles, and the two sliders change it."

        FacetSettings {
            page: "animations-transitions"
            dialog: "curve"
            dialogVariant: "spring"
        }
    }

    Variant {
        name: "An elastic curve"

        FacetSettings {
            page: "animations-transitions"
            dialog: "curve"
            dialogVariant: "elastic"
            height: 860
        }
    }
}
