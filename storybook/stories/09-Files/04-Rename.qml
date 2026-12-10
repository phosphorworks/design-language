// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// The tool that changes the names of the marked files in one step.
Story {
    id: story

    readonly property var marks: ({
            "cursor": 11,
            "marked": ["screenshot-bar.png", "screenshot-dock.png"]
        })

    Variant {
        name: "The rule is at the left. The list at the right shows each name before and after."

        FilesWindow {
            leftSide: story.marks
            overlay: "rename"
        }
    }

    Variant {
        name: "Two files get the same name: the names have the danger color, and the button is off"

        RenameTool {
            clash: true
        }
    }
}
