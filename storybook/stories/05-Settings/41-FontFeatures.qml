// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The codes of the font features of the terminal, below the switch of the ligatures. The codes "calt" and "liga" make
// the ligatures, so they come and go with the switch.
Story {
    id: story

    component Page: FacetSettings {
        page: "terminal-font"
        height: 460
    }

    Variant {
        name: "Ligatures are on"

        Page {}
    }

    Variant {
        name: "More codes. \"Add\" takes one more."

        Page {
            variant: "features"
        }
    }

    Variant {
        name: "A code that is not valid"

        Page {
            variant: "feature-problem"
        }
    }

    Variant {
        name: "Ligatures are off, and one more code still works"

        Page {
            variant: "feature-left"
        }
    }

    Variant {
        name: "Ligatures are off, and there is no other code"

        Page {
            variant: "ligatures-off"
        }
    }
}
