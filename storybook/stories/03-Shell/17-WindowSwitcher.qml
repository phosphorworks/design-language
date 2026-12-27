// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The window switcher of Alt+Tab. The last used window is first, and the first Tab selects the
// window before the current one.
Story {
    id: story

    readonly property var many: [["editor", "Shell.qml"], ["browser", "Phosphor design language"], ["terminal", "ctest --preset standalone"], ["files", "Pictures"], ["chat", "Maya"], ["music", "Halcyon"], ["browser", "Qt Quick documentation"], ["terminal", "git log"], ["editor", "Theme.qml"], ["files", "Projects"], ["browser", "Weather"], ["terminal", "htop"]].map((window, index) => ({
                "kind": window[0],
                "title": window[1],
                "look": index % 5
            }))

    Variant {
        name: "Two windows of one app have the same icon. The red dot is a window that needs the user."

        WindowSwitcher {}
    }

    Variant {
        name: "12 windows: one row that scrolls to the selected window"

        WindowSwitcher {
            windows: story.many
            current: 6
        }
    }

    Variant {
        name: "1 window"

        WindowSwitcher {
            windows: story.many.slice(0, 1)
            current: 0
        }
    }

    Variant {
        name: "2 windows"

        WindowSwitcher {
            windows: story.many.slice(0, 2)
        }
    }

    Variant {
        name: "A title that is too long for the row"

        WindowSwitcher {
            windows: [story.many[0], Object.assign({}, story.many[1], {
                    "title": "Notes of the design review: the window switcher, the overview and the window map"
                })]
        }
    }

    Variant {
        name: "The third window is minimized: its last picture is dim"

        WindowSwitcher {
            windows: story.many.slice(0, 4).map((window, index) => Object.assign({}, window, {
                    "minimized": index === 2
                }))
        }
    }
}
