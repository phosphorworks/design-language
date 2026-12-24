// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "One mode"

        ShortcutsSheet {}
    }

    Variant {
        name: "The actions of no mode, one with no key"

        ShortcutsSheet {
            mode: "general"
        }
    }

    Variant {
        name: "Only the actions that have a key"

        ShortcutsSheet {
            mode: "general"
            assignedOnly: true
        }
    }

    Variant {
        name: "A search in all modes"

        ShortcutsSheet {
            query: "focus"
        }
    }

    Variant {
        name: "No match"

        ShortcutsSheet {
            query: "zed"
        }
    }

    Variant {
        name: "The shortcuts load"

        ShortcutsSheet {
            status: "loading"
        }
    }

    Variant {
        name: "The list did not load"

        ShortcutsSheet {
            status: "unavailable"
        }
    }
}
