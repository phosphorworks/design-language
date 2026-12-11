// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// Each panel has its own view of its folder: details, a list, icons, thumbnails or columns. The
// button at the right of the path shows the view of the panel, and it opens the list of views.
Story {
    id: story

    readonly property var pictures: ({
            "entries": FilesSamples.pictures,
            "path": ["nlavender", "Pictures", "Wallpapers"],
            "tabs": ["Wallpapers"],
            "cursor": 5
        })

    Variant {
        name: "The views open from the button of the panel. The check is on the view that the panel has."

        FilesWindow {
            leftSide: Object.assign({}, story.pictures, {
                "viewMenu": true
            })
        }
    }

    Variant {
        name: "List: only the names, in columns. The panel shows more files in the same space."

        FilesWindow {
            leftSide: ({
                    "view": "list",
                    "entries": FilesSamples.projects.concat(FilesSamples.pictures.slice(3)),
                    "cursor": 9,
                    "marked": ["flake.nix", "shell.qml"]
                })
        }
    }

    Variant {
        name: "Icons: the icon is the kind of the file. A marked file has the check at its icon."

        FilesWindow {
            leftSide: Object.assign({}, story.pictures, {
                "view": "icons",
                "marked": ["moss.jpg", "tide.jpg"]
            })
        }
    }

    Variant {
        name: "Thumbnails: a file with a picture shows it. The right panel keeps its own view."

        FilesWindow {
            leftSide: Object.assign({}, story.pictures, {
                "view": "thumbnails",
                "marked": ["moss.jpg", "tide.jpg"]
            })
        }
    }

    Variant {
        name: "The size of the pictures is in the list of views"

        FilesWindow {
            leftSide: Object.assign({}, story.pictures, {
                "view": "thumbnails",
                "iconSize": 0.9,
                "viewMenu": true
            })
        }
    }

    Variant {
        name: "The two panels with thumbnails, for two folders of pictures"

        FilesWindow {
            side: "right"
            leftSide: Object.assign({}, story.pictures, {
                "view": "thumbnails"
            })
            rightSide: ({
                    "view": "thumbnails",
                    "entries": FilesSamples.pictures.slice(0, 7),
                    "path": ["phosphor", "wallpapers"],
                    "cursor": 4
                })
        }
    }

    Variant {
        name: "A narrow window: the grid has fewer cells in a row"

        FilesWindow {
            implicitWidth: 460
            implicitHeight: 798
            stacked: true
            leftSide: Object.assign({}, story.pictures, {
                "view": "icons"
            })
            rightSide: ({
                    "view": "list"
                })
        }
    }

    Variant {
        name: "Columns: each column is the folder that is selected in the column before"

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
        name: "The list of commands has each action with its key. The window has no bar of keys."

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
