// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// The comparison of the folders of the two panels. A mark between two files is what the
// synchronization does with them.
Story {
    Variant {
        name: "An arrow goes to the side that gets the file. One pair changed at the two sides, so the button waits."

        FilesWindow {
            mode: "compare"
        }
    }

    Variant {
        name: "Only the rows that are different"

        FilesWindow {
            mode: "compare"
            overlayVariant: "different"
        }
    }

    Variant {
        name: "Each pair has a direction: the button has the accent color"

        FilesWindow {
            mode: "compare"
            overlayVariant: "ready"
        }
    }
}
