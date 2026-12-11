// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// One task or file transfer. A queue has one row for each task, and a transfer in the corner of a
// pane is the same row as a card.
Story {
    Variant {
        name: "A queue: a task that runs, a task that is paused and a task that waits"
        surface: true

        Column {
            width: 420
            spacing: Metrics.space12

            TaskRow {
                width: parent.width
                iconName: "copy"
                text: "Copy 3 items to Backup"
                status: "working"
                value: 0.62
                detail: "screenshot-dock.png"
                rate: "48 MB/s"
                pausable: true
            }

            TaskRow {
                width: parent.width
                iconName: "arrowRight"
                text: "Move release-3.5.tar.zst to nas"
                status: "paused"
                value: 0.3
                detail: "1.2 of 4.1 GB"
                pausable: true
            }

            TaskRow {
                width: parent.width
                iconName: "package"
                text: "Pack 2 folders into layouts.zip"
                status: "waiting"
                pausable: true
            }
        }
    }

    Variant {
        name: "A card: a transfer with a size, and a transfer with no size"

        Column {
            spacing: Metrics.space12

            TaskRow {
                width: 400
                card: true
                text: "report.pdf"
                status: "working"
                value: 0.5
                detail: "2.1 of 4.2 MiB"
                rate: "1.4 MiB/s"
            }

            TaskRow {
                width: 400
                card: true
                text: "report.pdf"
                status: "working"
                detail: "2.1 MiB"
                rate: "1.4 MiB/s"
            }
        }
    }

    Variant {
        name: "A task that waits for the user, a task that is done and a task that failed"

        Column {
            spacing: Metrics.space12

            TaskRow {
                width: 400
                card: true
                iconName: "upload"
                text: "Files for ssh"
                status: "blocked"
                detail: "Choose the files in the file picker."
            }

            TaskRow {
                width: 400
                card: true
                text: "report.pdf"
                status: "done"
                detail: "The file is in Downloads."
                actionText: "Show in folder"
            }

            TaskRow {
                width: 400
                card: true
                iconName: "upload"
                text: "3 files"
                status: "failed"
                detail: "The files are 31 MiB after compression, and the limit is 16 MiB."
                actionText: "Try again"
            }
        }
    }
}
