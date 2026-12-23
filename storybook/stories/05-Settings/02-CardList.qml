// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "A row for each event. One row is open."

        FacetSettings {
            page: "animations-transitions"
            whole: true
        }
    }

    Variant {
        name: "OSDs, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "OSDs"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Overlays, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "Overlays"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Desktop, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "Desktop"
            variant: "closed"
            whole: true
        }
    }

    Variant {
        name: "Shell, with each row closed"

        FacetSettings {
            page: "animations-transitions"
            tab: "Shell"
            variant: "closed"
            whole: true
        }
    }
}
