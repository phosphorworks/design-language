// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// The path of a folder. Each part is a button. The arrow before a part lists the folders in the
// part before it. A press on the empty part of the bar opens the field with the path as text.
Story {
    id: story

    readonly property var parts: ["sam", "Projects", "phosphor", "design-language", "storybook"]
    readonly property string path: "/home/sam/Projects/phosphor/design-language/storybook"

    Variant {
        name: "Each part goes to its folder. Press the empty part of the bar to type a path."
        surface: true

        PathBar {
            width: 640
            parts: story.parts.slice(0, 3)
            text: "/home/sam/Projects/phosphor"
            limit: 6
            onFoldersRequested: index => folders = ["Documents", "Projects", "Videos"]
            onPicked: index => {
                parts = parts.slice(0, index + 1);
                text = "/home/" + parts.join("/");
            }
            onFolderPicked: (index, name) => {
                parts = parts.slice(0, index + 1).concat([name]);
                text = "/home/" + parts.join("/");
            }
            onAccepted: editing = false
        }
    }

    Variant {
        name: "A long path: the parts in the middle are in the list of the three dots"
        surface: true

        Item {
            width: 640
            height: 150

            PathBar {
                width: parent.width
                parts: story.parts
                text: story.path
                foldOpen: true
            }
        }
    }

    Variant {
        name: "The arrow lists the folders in the part before it, with a check on the folder of the path"
        surface: true

        Item {
            width: 640
            height: 200

            PathBar {
                width: parent.width
                parts: story.parts.slice(0, 3)
                limit: 6
                foldersOf: 0
                folders: ["Documents", "Downloads", "Projects", "Videos"]
            }
        }
    }

    Variant {
        name: "The field completes the name of a folder"
        surface: true

        Item {
            width: 640
            height: 170

            PathBar {
                width: parent.width
                parts: story.parts.slice(0, 2)
                text: "/home/sam/P"
                editing: true
                completions: ["Pictures", "Projects", "Public"].map(name => ({
                            "text": name,
                            "icon": "folder"
                        }))
                completionIndex: 0
            }
        }
    }

    Variant {
        name: "A path that does not exist: the field keeps the text and tells the cause"
        surface: true

        Item {
            width: 640
            height: 90

            PathBar {
                width: parent.width
                parts: story.parts.slice(0, 2)
                text: "/home/sam/Projekts"
                editing: true
                errorText: "/home/sam has no folder Projekts"
            }
        }
    }

    Variant {
        name: "The setting that always shows the path as text, and a folder on a server"
        surface: true

        Column {
            spacing: Metrics.gap

            PathBar {
                width: 640
                parts: story.parts.slice(0, 2)
                text: "/home/sam/Projects"
                alwaysText: true
            }

            PathBar {
                width: 640
                placeIcon: "network"
                parts: ["share", "phosphor"]
                text: "sftp://nas/share/phosphor"
                chip: "nas"
            }
        }
    }

    Variant {
        name: "Files above a part: the part has a tint and an edge, and the chip tells what a drop does"
        surface: true

        PathBar {
            width: 640
            parts: story.parts.slice(0, 3)
            limit: 6
            dropIndex: 1
            dropText: "Copy 3 items to Projects"
        }
    }
}
