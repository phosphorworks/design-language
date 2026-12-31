// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell
import Phosphor.Storybook.Wallpaper

// "Pack into an archive" in the menu of the desktop icons. It makes a zip file on the desktop. One item gives the
// archive its name, and several items go into Archive.zip. The card shows only while the work needs time, and after a
// failure. A failure leaves no archive.
Story {
    component Card: WallpaperPicture {
        id: board

        required property var task

        width: 520
        height: tasks.height + 2 * Metrics.space32
        radius: Metrics.radiusSurface
        look: Theme.dark ? DesktopSamples.darkLook : DesktopSamples.lightLook

        DesktopTasks {
            id: tasks

            x: Math.round((parent.width - width) / 2)
            y: Metrics.space32
            tasks: [Object.assign({
                    "icon": "package",
                    "status": "working"
                }, board.task)]
        }
    }

    Variant {
        name: "One folder, while it runs: the file that the work is at, the progress and the button that stops it"

        Card {
            task: ({
                    "text": "Pack Projects into Projects.zip",
                    "value": 0.62,
                    "detail": "screenshot-dock.png",
                    "rate": "48 MB/s"
                })
        }
    }

    Variant {
        name: "Several icons go into one archive"

        Card {
            task: ({
                    "text": "Pack 3 items into Archive.zip",
                    "value": 0.27,
                    "detail": "North coast.png",
                    "rate": "48 MB/s"
                })
        }
    }

    Variant {
        name: "It failed. All of it or nothing: no part of the archive stays."

        Card {
            task: ({
                    "text": "Pack 3 items into Archive.zip",
                    "status": "failed",
                    "detail": "The disk is full. Archive.zip is not made.",
                    "action": "Try again"
                })
        }
    }

    Variant {
        name: "After it: the card goes away, and Projects.zip is at the nearest free place to the folder"

        // The grid has four rows here, so the nearest free place is beside the folder.
        DesktopIcons {
            width: 660
            height: 500
            radius: Metrics.radiusSurface
            inset: Metrics.space20
            entries: ["Projects", "Notes.txt", "North coast.png", "Trash"].map(name => DesktopSamples.entries.find(entry => entry.name === name)).concat([
                {
                    "name": "Projects.zip",
                    "kind": "archive"
                }
            ])
        }
    }
}
