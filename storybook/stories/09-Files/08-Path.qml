// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// The path bar of a panel. The bar always shows the full path, and the user can type a path at
// each moment.
//
// The bar has two forms, and the user selects one. In the first form, each part of the path is a
// button. A part goes to its folder, and the arrow after a part lists the folders in it. A press
// on the empty part of the bar opens the field. In the second form, the bar is always the field
// with the path as text. The menu of the bar and the list of commands change the form.
//
// In the field, all of the text is selected, so the first key replaces it. The field completes
// the name of a folder. Return goes to the path, and Escape closes the field. Ctrl and L open the
// field from the keyboard. A slash or a tilde that the user types in the panel does the same.
Story {
    id: story

    readonly property var deep: ["nlavender", "Projects", "design-language", "storybook", "qml", "Phosphor", "Storybook", "Files"]

    Variant {
        name: "The parts of the path: each part is a button, and the last part is the folder of the panel"

        FilesWindow {}
    }

    Variant {
        name: "A long path: the first part and the last parts stay, and the button with three dots has the parts between them"

        FilesWindow {
            leftSide: ({
                    "path": story.deep
                })
        }
    }

    Variant {
        name: "The button with three dots lists the parts that the bar does not show. Each one goes to its folder."

        FilesWindow {
            leftSide: ({
                    "path": story.deep,
                    "pathMode": "hidden"
                })
        }
    }

    Variant {
        name: "The arrow after a part lists the folders in that part. The check is on the folder of the path."

        FilesWindow {
            leftSide: ({
                    "pathMode": "folders",
                    "pathAt": 0,
                    "pathItems": ["Documents", "Downloads", "Music", "Pictures", "Projects", "Videos"]
                })
        }
    }

    Variant {
        name: "The field: a press on the empty part of the bar, or Ctrl and L. All of the path is selected."

        FilesWindow {
            leftSide: ({
                    "pathMode": "edit"
                })
        }
    }

    Variant {
        name: "The user types: the field lists the folders that complete the name"

        FilesWindow {
            leftSide: ({
                    "pathMode": "complete",
                    "pathText": "/home/nlavender/P",
                    "pathItems": ["Pictures", "Projects", "Public"]
                })
        }
    }

    Variant {
        name: "A path that does not exist: the field keeps the text, and the message tells what is true"

        FilesWindow {
            leftSide: ({
                    "pathMode": "error",
                    "pathText": "/home/nlavender/Projekts",
                    "pathMessage": "/home/nlavender has no folder Projekts"
                })
        }
    }

    Variant {
        name: "The second form: the bar is always the field with the path as text"

        FilesWindow {
            leftSide: ({
                    "pathAlways": true
                })
            rightSide: ({
                    "pathAlways": true
                })
        }
    }

    Variant {
        name: "The menu of the bar copies the path and changes the form of the bar"

        FilesWindow {
            leftSide: ({
                    "pathMode": "menu"
                })
        }
    }

    Variant {
        name: "In the second form, the menu has the check on that setting"

        FilesWindow {
            leftSide: ({
                    "pathAlways": true,
                    "pathMode": "menu"
                })
            rightSide: ({
                    "pathAlways": true
                })
        }
    }

    Variant {
        name: "The list of commands has the same actions, with their keys"

        FilesWindow {
            overlay: "commands"
            overlayVariant: "path"
        }
    }

    Variant {
        name: "A folder of a server: the chip tells how the app reaches the server"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "placeIcon": "network",
                    "path": ["nas", "share", "phosphor"],
                    "pathChip": "SFTP",
                    "free": "1.2 TB",
                    "freeLevel": 0.38
                })
        }
    }

    Variant {
        name: "The path of a server as text has the address"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "placeIcon": "network",
                    "path": ["nas", "share", "phosphor"],
                    "pathMode": "edit",
                    "free": "1.2 TB",
                    "freeLevel": 0.38
                })
        }
    }

    Variant {
        name: "An archive is a part of the path, with its icon. The path continues into it."

        FilesWindow {
            leftSide: ({
                    "entries": FilesSamples.archive,
                    "path": ["nlavender", "Projects",
                        {
                            "text": "release-3.5.tar.zst",
                            "icon": "package"
                        },
                        "docs"],
                    "freeLevel": -1,
                    "cursor": 1
                })
        }
    }

    Variant {
        name: "Files above a part: the part has a tint and an edge, and the chip tells what a drop does"

        FilesWindow {
            leftSide: ({
                    "pathMode": "drop",
                    "pathAt": 0,
                    "cursor": 11,
                    "marked": ["notes.txt", "screenshot-bar.png", "screenshot-dock.png"]
                })
        }
    }
}
