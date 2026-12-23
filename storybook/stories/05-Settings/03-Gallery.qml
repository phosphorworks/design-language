// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "The items, a search, a filter and the two actions"

        FacetSettings {
            page: "snapping-layouts"
        }
    }

    Variant {
        name: "A search with no result"

        FacetSettings {
            page: "snapping-layouts"
            variant: "empty"
        }
    }

    Variant {
        name: "An import"

        FacetSettings {
            page: "snapping-layouts"
            variant: "import"
        }
    }

    Variant {
        name: "The menu of a layout"

        FacetSettings {
            page: "snapping-layouts"
            variant: "menu"
        }
    }

    Variant {
        name: "The filter of the layouts"

        FacetSettings {
            page: "snapping-layouts"
            variant: "filter"
        }
    }
}
