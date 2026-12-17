// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The compositor surfaces that Phosphor adds beyond window placement: universal window groups,
// live picture-in-picture (PiP) corner portals, screen capture privacy redaction and dropdown
// scratchpads.
Story {
    Variant {
        name: "Universal window group: tabbed bar over a shared tile frame"

        CompositorViews {
            view: "groups"
        }
    }

    Variant {
        name: "Live picture-in-picture corner portal: pinned zero-copy surface over tiled windows"

        CompositorViews {
            view: "portal"
        }
    }

    Variant {
        name: "Capture privacy redaction: private windows stay masked during capture"

        CompositorViews {
            view: "privacy"
        }
    }

    Variant {
        name: "Dropdown scratchpad: scoped terminal sliding from the top edge"

        CompositorViews {
            view: "scratchpad"
        }
    }
}
