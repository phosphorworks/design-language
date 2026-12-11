// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// A file manager with two panels, as Total Commander has. The two panels are the same. An action
// takes the files of the panel with the keyboard, and the other panel is the target.
Story {
    Variant {
        name: "The two panels. The left panel has the keyboard: its edge has the focus color, and its cursor has the plate."

        FilesWindow {}
    }

    Variant {
        name: "Marked files have a check and the accent color. The foot of the panel has their number and their size."

        FilesWindow {
            leftSide: ({
                    "cursor": 11,
                    "marked": ["notes.txt", "screenshot-bar.png", "screenshot-dock.png"]
                })
        }
    }

    Variant {
        name: "The right panel has the keyboard. The cursor of the left panel is a frame."

        FilesWindow {
            side: "right"
            rightSide: ({
                    "cursor": 6
                })
        }
    }

    Variant {
        name: "A filter: the user types, and the panel shows the names that match"

        FilesWindow {
            leftSide: ({
                    "filter": "screen",
                    "cursor": 1
                })
        }
    }

    Variant {
        name: "A filter with no match, and a folder with no files"

        FilesWindow {
            leftSide: ({
                    "filter": "zzz"
                })
            rightSide: ({
                    "entries": [],
                    "path": ["phosphor", "empty"]
                })
        }
    }

    Variant {
        name: "A narrow window has the panels one above the other. The foot has the date of the file below the cursor."

        FilesWindow {
            implicitWidth: 460
            implicitHeight: 798
            stacked: true
            leftSide: ({
                    "tabs": ["Projects"]
                })
        }
    }
}
