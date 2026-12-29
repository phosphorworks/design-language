// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The rename of several icons. The field is at the first icon in the order of the desktop.
// These two are pictures: a rename in the page changes one icon only.
Story {
    id: story

    component Desk: DesktopIcons {
        width: 640
        height: 150
        radius: Metrics.radiusSurface
        inset: Metrics.space20
    }

    readonly property var rest: [
        {
            "name": "Notes.txt",
            "kind": "text"
        },
        {
            "name": "Trash",
            "kind": "trash"
        }
    ]

    Variant {
        name: "F2 with three icons: the field opens at the first one"

        Desk {
            entries: [
                {
                    "name": "Harbor.png",
                    "kind": "picture",
                    "look": DesktopSamples.coastLook
                },
                {
                    "name": "Old town.png",
                    "kind": "picture",
                    "look": DesktopSamples.lightLook
                },
                {
                    "name": "Recordings",
                    "kind": "folder"
                }
            ].concat(story.rest)
            selected: ["Harbor.png", "Old town.png", "Recordings"]
            renaming: "Harbor.png"
        }
    }

    Variant {
        name: "After the user typed Trip: the same name with a number, and each file keeps its ending"

        Desk {
            entries: [
                {
                    "name": "Trip 1.png",
                    "kind": "picture",
                    "look": DesktopSamples.coastLook
                },
                {
                    "name": "Trip 2.png",
                    "kind": "picture",
                    "look": DesktopSamples.lightLook
                },
                {
                    "name": "Trip 3",
                    "kind": "folder"
                }
            ].concat(story.rest)
            selected: ["Trip 1.png", "Trip 2.png", "Trip 3"]
        }
    }
}
