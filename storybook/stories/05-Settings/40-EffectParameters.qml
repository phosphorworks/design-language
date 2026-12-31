// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The dialog of "Effect parameters" on the Effects page of Afterglow. The page behind the last one keeps its sample values.
Story {
    Variant {
        name: "Two changed values of an effect"

        FacetSettings {
            page: "terminal-effects"
            variant: "changed"
            dialog: "effects"
        }
    }

    Variant {
        name: "An effect with a switch and colors"

        FacetSettings {
            page: "terminal-effects"
            dialog: "effects"
            variant: "changed"
            dialogVariant: "tabs"
        }
    }

    Variant {
        name: "No effect with parameters"

        FacetSettings {
            page: "terminal-effects"
            dialog: "effects"
            dialogVariant: "empty"
        }
    }
}
