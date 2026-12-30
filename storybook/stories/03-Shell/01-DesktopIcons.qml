// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The icons of the desktop, in each state. The first two variants have the same icons on a dark and
// on a light wallpaper, because the wallpaper does not follow the color scheme.
//
// The desktops take the pointer and the keys: a click, a frame, a right-click and the arrow keys work.
Story {
    id: story

    readonly property var _states: [
        {
            "name": "Normal.txt",
            "kind": "text"
        },
        {
            "name": "Hover",
            "kind": "folder"
        },
        {
            "name": "Selected",
            "kind": "folder"
        },
        {
            "name": "Focus.txt",
            "kind": "text"
        },
        {
            "name": "Cut.png",
            "kind": "picture",
            "look": DesktopSamples.coastLook
        },
        {
            "name": "Rename.txt",
            "kind": "text"
        },
        {
            "name": DesktopSamples.longName,
            "kind": "text"
        }
    ]
    readonly property var _links: [
        {
            "name": "Afterglow",
            "kind": "app",
            "app": "terminal"
        },
        {
            "name": "Studio server",
            "kind": "location",
            "link": true
        },
        {
            "name": "Archive",
            "kind": "folder",
            "link": true
        },
        {
            "name": "New game",
            "kind": "app",
            "app": "music",
            "blocked": true
        }
    ]

    // One row of icons.
    component Strip: DesktopIcons {
        width: (DesktopSamples.pictureSize(settings.size) + Metrics.space48 + Metrics.space4) * entries.length + 2 * inset
        height: 150
        radius: Metrics.radiusSurface
        inset: Metrics.space20
    }

    component States: Strip {
        entries: story._states
        hot: "Hover"
        selected: ["Selected"]
        keys: true
        current: 3
        cut: ["Cut.png"]
        renaming: "Rename.txt"
    }

    // Files that the user drags. The text tells what a release does.
    component Dragged: Strip {
        width: 660
        entries: DesktopSamples.entries.slice(1, 4).concat([DesktopSamples.entries[0]])
    }

    component Content: Strip {
        width: DesktopSamples.entries.length * 100 + 2 * inset
    }

    Variant {
        name: "Folder, text file, picture, app, link and trash, on a dark wallpaper"

        Content {
            look: DesktopSamples.darkLook
        }
    }

    Variant {
        name: "The same icons on a light wallpaper"

        Content {
            look: DesktopSamples.lightLook
        }
    }

    Variant {
        name: "Normal, hover, selected, keyboard focus, cut, rename and a long name, on a dark wallpaper"

        States {
            look: DesktopSamples.darkLook
        }
    }

    Variant {
        name: "The same states on a light wallpaper. Only one icon at a time has the field of a rename."

        States {
            entries: story._states.filter(entry => entry.name !== "Rename.txt")
            renaming: ""
            look: DesktopSamples.lightLook
        }
    }

    Variant {
        name: "Several selected, with the selection frame"

        Strip {
            entries: DesktopSamples.entries
            selected: ["Notes.txt", "North coast.png", "Browser"]
            frame: Qt.rect(136, 12, 268, 112)
        }
    }

    Variant {
        name: "A selected icon shows its full name"

        Strip {
            width: 140
            height: 230
            entries: [story._states[6]]
            selected: [DesktopSamples.longName]
        }
    }

    Variant {
        name: "An app, a link to a location, a link to a folder and an app that cannot start yet"

        Strip {
            entries: story._links
        }
    }

    Variant {
        name: "Drop target: a release moves the files into the folder"

        Dragged {
            dropOn: "Projects"
            drag: ({
                    "count": 3,
                    "x": 386,
                    "y": 52,
                    "text": "Move 3 items to Projects"
                })
        }
    }

    Variant {
        name: "One file: the text has its name"

        Dragged {
            dropOn: "Projects"
            drag: ({
                    "count": 1,
                    "x": 386,
                    "y": 52,
                    "text": "Move Notes.txt to Projects"
                })
        }
    }

    Variant {
        name: "Files from a different window, or with Ctrl: a release copies them into the folder"

        Dragged {
            dropOn: "Projects"
            drag: ({
                    "count": 3,
                    "x": 386,
                    "y": 52,
                    "text": "Copy 3 items to Projects"
                })
        }
    }

    Variant {
        name: "Files from a different window above a free place. That window gives the picture at the pointer."

        Dragged {
            drag: ({
                    "count": 3,
                    "x": 420,
                    "y": 52,
                    "text": "Copy 3 items to the desktop"
                })
        }
    }

    Variant {
        name: "Above the trash: a release moves the files to the trash"

        Dragged {
            entries: DesktopSamples.entries.slice(1, 3).concat([DesktopSamples.entries[0], DesktopSamples.entries[5]])
            dropOn: "Trash"
            drag: ({
                    "count": 2,
                    "x": 386,
                    "y": 52,
                    "text": "Move 2 items to the trash"
                })
        }
    }

    Variant {
        name: "No text: a release copies or moves nothing, and only changes the place of the icons"

        Dragged {
            drag: ({
                    "count": 3,
                    "x": 420,
                    "y": 52,
                    "text": ""
                })
        }
    }

    Repeater {
        model: [["small", "Small icons", 132], ["medium", "Medium icons, the default", 150], ["large", "Large icons", 168]]

        Variant {
            id: sized

            required property var modelData

            name: modelData[1]

            Strip {
                height: sized.modelData[2]
                entries: DesktopSamples.entries
                settings: Object.assign({}, DesktopSamples.settings, {
                    "size": sized.modelData[0]
                })
            }
        }
    }
}
