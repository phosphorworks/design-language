// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// The tabs of the file manager. Each panel has its own tabs, as in Total Commander and Double
// Commander. A tab is one folder of its panel.
//
// The tabs are in the row of the window, below the title bar of the desktop. The terminal has its
// tabs in the same row, and the two apps use the same tab. The row has two parts, and each part
// is above its panel. The right end of the row has the queue, the search for files and the list
// of commands.
//
// A tab has the name of its folder. The path of the panel has the full path. The tabs of the
// panel with the keyboard are bright. Tab moves the keyboard to the other panel, and Ctrl and Tab
// go to the next tab of the panel.
Story {
    Variant {
        name: "Each panel has its tabs above it. The left panel has the keyboard, so its tabs are bright."

        FilesWindow {}
    }

    Variant {
        name: "The right panel has the keyboard: its tabs are bright, and the tabs of the left panel are dim"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "tabs": ["Backup", "Archive"],
                    "cursor": 2
                })
        }
    }

    Variant {
        name: "Many tabs in one panel: the tabs get narrow, then that part of the row scrolls. The current tab stays in view."

        FilesWindow {
            leftSide: ({
                    "tabs": ["afterglow", "design-language", "lambent", "plasmazones", "Downloads", "Projects", "Pictures", "Music"],
                    "tab": 5
                })
        }
    }

    Variant {
        name: "A locked tab stays on its folder. A different folder opens in a new tab."

        FilesWindow {
            leftSide: ({
                    "tabs": ["Projects",
                        {
                            "text": "Downloads",
                            "chip": "locked"
                        },
                        "Pictures"]
                })
        }
    }

    Variant {
        name: "A task writes to the folder of a tab: the tab has the mark of the task"

        FilesWindow {
            leftSide: ({
                    "cursor": 11,
                    "marked": ["notes.txt", "screenshot-bar.png", "screenshot-dock.png"]
                })
            queue: FilesSamples.queue
        }
    }

    Variant {
        name: "A folder of a server: the chip has the name of the server"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "placeIcon": "network",
                    "path": ["nas", "share", "phosphor"],
                    "tabs": ["phosphor", "Archive"],
                    "free": "1.2 TB",
                    "freeLevel": 0.38,
                    "cursor": 3
                })
        }
    }

    Variant {
        name: "The user moves a tab to the other panel: the line shows the place that the tab gets"

        FilesWindow {
            overlay: "tabdrag"
        }
    }

    Variant {
        name: "One tab in each panel: the row stays"

        FilesWindow {
            leftSide: ({
                    "tabs": ["Projects"]
                })
        }
    }

    Variant {
        name: "A narrow window: the row has the tabs of the top panel, and the bottom panel has its tabs above its path"

        FilesWindow {
            implicitWidth: 460
            implicitHeight: 760
            stacked: true
        }
    }

    Variant {
        name: "A narrow window, and the bottom panel has the keyboard: its tabs are bright, and the row is dim"

        FilesWindow {
            implicitWidth: 460
            implicitHeight: 760
            stacked: true
            side: "right"
        }
    }
}
