// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// Each panel has its own view. The list is the default.
Story {
    Variant {
        name: "Folders in columns in the left panel: each column is the folder that is selected in the column before"

        FilesWindow {
            leftSide: ({
                    "view": "columns",
                    "path": ["nlavender", "Projects", "design-language"],
                    "trail": [
                        {
                            "current": 1,
                            "items": FilesSamples.projects.slice(1, 5)
                        },
                        {
                            "current": 2,
                            "items": [
                                {
                                    "name": "cmake",
                                    "kind": "folder"
                                },
                                {
                                    "name": "docs",
                                    "kind": "folder"
                                },
                                {
                                    "name": "storybook",
                                    "kind": "folder"
                                },
                                {
                                    "name": "CMakeLists.txt",
                                    "kind": "code"
                                },
                                {
                                    "name": "README.md",
                                    "kind": "text"
                                }
                            ]
                        },
                        {
                            "current": 0,
                            "items": [
                                {
                                    "name": "qml",
                                    "kind": "folder"
                                },
                                {
                                    "name": "stories",
                                    "kind": "folder"
                                },
                                {
                                    "name": "main.cpp",
                                    "kind": "code"
                                }
                            ]
                        }
                    ]
                })
        }
    }

    Variant {
        name: "The other panel shows the file below the cursor: its picture and its facts"

        FilesWindow {
            leftSide: ({
                    "cursor": 10
                })
            rightSide: ({
                    "view": "preview",
                    "tabs": [],
                    "path": ["Projects", "screenshot-bar.png"],
                    "placeIcon": "eye",
                    "freeLevel": -1,
                    "preview": ({
                            "name": "screenshot-bar.png",
                            "kind": "picture",
                            "facts": [["Size", "1.4 MB"], ["Changed", "2026-12-07 14:02"], ["Picture", "2560 × 1440"], ["Kind", "PNG"]]
                        })
                })
        }
    }

    Variant {
        name: "With no hidden files"

        FilesWindow {
            leftSide: ({
                    "showHidden": false,
                    "cursor": 4
                })
        }
    }

    Variant {
        name: "The list of commands has each action that has no key in the bar"

        FilesWindow {
            overlay: "commands"
        }
    }

    Variant {
        name: "A search in the commands"

        FilesWindow {
            overlay: "commands"
            overlayVariant: "search"
        }
    }
}
