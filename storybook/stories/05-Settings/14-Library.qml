// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "The packs of one kind, in groups"

        FacetSettings {
            page: "library"
        }
    }

    Variant {
        name: "One pack: what it is, its parameters and the preview"

        FacetSettings {
            page: "library"
            dialog: "pack"
        }
    }

    Variant {
        name: "A preview that the app cannot show"

        FacetSettings {
            page: "library"
            dialog: "pack"
            dialogVariant: "error"
        }
    }

    Variant {
        name: "A search with no result"

        FacetSettings {
            page: "library"
            tab: "Overlays"
            variant: "empty"
        }
    }

    Variant {
        name: "The curves. A curve of the user has a delete button."

        FacetSettings {
            page: "library"
            tab: "Curves"
        }
    }

    Variant {
        name: "The sets"

        FacetSettings {
            page: "library"
            tab: "Sets"
        }
    }

    Variant {
        name: "The menu of a set"

        FacetSettings {
            page: "library"
            tab: "Sets"
            variant: "menu"
        }
    }

    Variant {
        name: "The decorations"

        FacetSettings {
            page: "library"
            tab: "Decorations"
        }
    }
}
