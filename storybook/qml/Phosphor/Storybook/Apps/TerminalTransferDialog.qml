// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The question before a file transfer, as the dialog of the suite. A program in a pane asks for
// the transfer, so the safe answer is Deny. Deny has the accent. A Return that the user types
// for the shell denies.
//
// `kind` is "download" (a program sends one file), "upload" (a program asks for files), "write"
// or "read" (a program names paths on this computer). `variant` selects a state: "clash" and
// "unknown" for a download, "last" for "write".
DialogCard {
    id: root

    property string kind: "download"
    property string variant

    // A line of text below the sentence of the card, in the same style.
    component Sentence: Text {
        width: parent.width
        wrapMode: Text.Wrap
        color: Theme.muted
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textBody
        font.weight: Metrics.weightBody
        lineHeight: Metrics.lineBody
        lineHeightMode: Text.FixedHeight
    }

    readonly property bool _paths: kind === "write" || kind === "read"
    readonly property var _written: [
        {
            "path": "/home/sam/site/index.html",
            "chip": "Replaces a file",
            "chipTone": "warning"
        },
        {
            "path": "/home/sam/site/style.css",
            "chip": "Replaces a file",
            "chipTone": "warning"
        },
        {
            "path": "/home/sam/site/assets/logo.svg"
        },
        {
            "path": "/home/sam/site/media/intro.webm",
            "target": "/mnt/data/media/intro.webm"
        }
    ]
    readonly property var _read: [
        {
            "path": "/home/sam/.config/afterglow/",
            "folder": true
        },
        {
            "path": "/home/sam/notes.txt"
        }
    ]

    title: ({
            "download": "Save report.pdf?",
            "upload": "Send files to ssh?",
            "write": "Let aglow write 14 files?",
            "read": "Let aglow read 2 paths?"
        })[kind] ?? ""
    text: ({
            "download": "ssh in the tab deploy sends this file.",
            "upload": "ssh in the tab deploy asks for files. The files that you choose go to it as typed input.",
            "write": "aglow in the tab deploy writes these files on this computer.",
            "read": "aglow in the tab deploy reads these paths on this computer."
        })[kind] ?? ""
    defaultAnswer: "reject"
    rejectText: "Deny"
    acceptText: ({
            "download": "Save to Downloads",
            "upload": "Choose files"
        })[kind] ?? "Allow"
    extraText: _paths ? "" : kind === "download" ? "Save as" : "Choose a folder"

    // The file of a download: its name and its size.
    Rectangle {
        width: parent.width
        height: Metrics.listRowHeight
        visible: root.kind === "download"
        radius: Metrics.radiusControl
        color: Theme.field

        Icon {
            id: fileIcon

            x: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            name: "file"
            size: Metrics.iconSmall
            color: Theme.muted
        }

        Text {
            anchors.left: fileIcon.right
            anchors.leftMargin: Metrics.space8
            anchors.right: fileSize.left
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideMiddle
            text: "report.pdf"
            color: Theme.text
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }

        Text {
            id: fileSize

            anchors.right: parent.right
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            text: root.variant === "unknown" ? "Size not known" : "4.2 MiB"
            color: Theme.muted
            font.family: root.variant === "unknown" ? Metrics.fontUi : Metrics.fontMono
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }
    }

    InlineMessage {
        width: parent.width
        visible: root.kind === "download" && root.variant === "clash"
        text: "Downloads has a file with this name. The new file gets the name report (1).pdf."
    }

    Sentence {
        visible: root.kind === "upload"
        text: "The limit is 16 MiB after compression."
    }

    // The paths that the program named. The answer applies to these paths only.
    PathList {
        width: parent.width
        visible: root._paths
        model: root.kind === "write" ? root._written : root._read
        more: root.kind === "write" ? 10 : 0
        moreText: "10 more files"
    }

    Sentence {
        visible: root.kind === "read"
        text: "The program can read each file in a folder."
    }

    InlineMessage {
        width: parent.width
        visible: root.kind === "write" && root.variant === "last"
        kind: "warning"
        text: "Afterglow refuses each file that is not in this list."
    }
}
