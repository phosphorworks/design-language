// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// A copy, a move or a delete is a task. A task does not hold the window: it goes to the queue, and
// the user continues to work in the panels.
Story {
    id: story

    readonly property var marks: ({
            "cursor": 11,
            "marked": ["notes.txt", "screenshot-bar.png", "screenshot-dock.png"]
        })

    Variant {
        name: "Copy: the question has the target and what to do with a file that is there"

        FilesWindow {
            leftSide: story.marks
            overlay: "copy"
        }
    }

    Variant {
        name: "A task runs: the row has its level and the number of tasks, and the tab of the target folder has its mark"

        FilesWindow {
            leftSide: story.marks
            queue: FilesSamples.queue
        }
    }

    Variant {
        name: "The queue opens from its mark. A task that waits is dim."

        FilesWindow {
            queue: FilesSamples.queue
            overlay: "queue"
        }
    }

    Variant {
        name: "A task that did not work has its cause and one action"

        FilesWindow {
            queue: [
                {
                    "icon": "copy",
                    "text": "Copy 3 items to Backup",
                    "detail": "The disk Backup is full",
                    "status": "failed"
                }
            ].concat(FilesSamples.queue.slice(1))
            overlay: "queue"
        }
    }

    Variant {
        name: "A file with the same name is in the target: the two files, with what is different"

        FilesWindow {
            leftSide: story.marks
            queue: FilesSamples.queue
            overlay: "conflict"
        }
    }

    Variant {
        name: "Delete: the files go to the trash"

        FilesWindow {
            leftSide: story.marks
            overlay: "delete"
        }
    }

    Variant {
        name: "Delete on a place with no trash"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "cursor": 7
                })
            overlay: "delete"
            overlayVariant: "forever"
        }
    }

    Variant {
        name: "A new folder"

        FilesWindow {
            overlay: "folder"
        }
    }
}
