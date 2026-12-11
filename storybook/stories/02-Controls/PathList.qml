// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// A list of paths that the user reads before an answer.
Story {
    Variant {
        name: "Files and a folder, a file that the action replaces, a link and the other paths"
        surface: true

        PathList {
            width: 480
            more: 10
            moreText: "10 more files"
            model: [
                {
                    "path": "/home/sam/site/index.html",
                    "chip": "Replaces a file",
                    "chipTone": "warning"
                },
                {
                    "path": "/home/sam/.config/afterglow/",
                    "folder": true
                },
                {
                    "path": "/home/sam/site/media/intro.webm",
                    "target": "/mnt/data/media/intro.webm"
                }
            ]
        }
    }

    Variant {
        name: "All of the paths show"
        surface: true

        PathList {
            width: 480
            model: [
                {
                    "path": "/home/sam/notes.txt"
                },
                {
                    "path": "/home/sam/Pictures/",
                    "folder": true
                }
            ]
        }
    }
}
