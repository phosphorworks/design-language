// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The question before a file transfer, as the dialog of the suite. A program in a pane asks for
// the transfer, so Deny has the accent: a Return that the user types for the shell denies.
//
// `kind` is "download" (a program sends one file), "upload" (a program asks for files), "write"
// or "read" (a program names paths on this computer). `variant` selects a state: "clash" and
// "unknown" for a download, "last" for "write".
PzDialog {
    id: root

    property string kind: "download"
    property string variant

    readonly property bool _paths: kind === "write" || kind === "read"
    readonly property var _written: [
        {
            "path": "/home/sam/site/index.html",
            "replaces": true
        },
        {
            "path": "/home/sam/site/style.css",
            "replaces": true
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

    title: ({
            "download": "Save report.pdf?",
            "upload": "Send files to ssh?",
            "write": "Let aglow write 14 files?",
            "read": "Let aglow read 2 paths?"
        })[kind] ?? ""
    acceptText: "Deny"
    cancelText: ({
            "download": "Save to Downloads",
            "upload": "Choose files"
        })[kind] ?? "Allow"

    extra: Button {
        visible: !root._paths
        flat: true
        text: root.kind === "download" ? "Save as" : "Choose a folder"
    }

    Sentence {
        text: ({
                "download": "ssh in the tab deploy sends this file.",
                "upload": "ssh in the tab deploy asks for files. The files that you choose go to it as typed input.",
                "write": "aglow in the tab deploy writes these files on this computer.",
                "read": "aglow in the tab deploy reads these paths on this computer."
            })[root.kind] ?? ""
    }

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
    Rectangle {
        width: parent.width
        height: paths.height + 2 * Metrics.space8
        visible: root._paths
        radius: Metrics.radiusControl
        color: Theme.field

        Column {
            id: paths

            x: Metrics.space12
            y: Metrics.space8
            width: parent.width - 2 * Metrics.space12

            Repeater {
                model: root.kind === "write" ? root._written : root._read

                Column {
                    id: entry

                    required property var modelData

                    width: parent.width

                    Item {
                        width: parent.width
                        height: Metrics.controlHeight

                        Icon {
                            id: pathIcon

                            anchors.verticalCenter: parent.verticalCenter
                            name: entry.modelData.folder === true ? "folder" : "file"
                            size: Metrics.iconSmall
                            color: Theme.muted
                        }

                        Text {
                            anchors.left: pathIcon.right
                            anchors.leftMargin: Metrics.space8
                            anchors.right: mark.visible ? mark.left : parent.right
                            anchors.rightMargin: mark.visible ? Metrics.space8 : 0
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideMiddle
                            text: entry.modelData.path
                            color: Theme.text
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                        }

                        Chip {
                            id: mark

                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            visible: entry.modelData.replaces === true
                            text: "Replaces a file"
                            tone: "warning"
                        }
                    }

                    // Where a link in the path leads.
                    Row {
                        x: Metrics.iconSmall + Metrics.space8
                        height: Metrics.space20
                        visible: entry.modelData.target !== undefined
                        spacing: Metrics.space6

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "arrowRight"
                            size: Metrics.iconSmall
                            color: Theme.muted
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.modelData.target ?? ""
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                        }
                    }
                }
            }

            Item {
                width: parent.width
                height: Metrics.controlHeight
                visible: root.kind === "write"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "10 more files"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                }

                Button {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    flat: true
                    text: "Show all"
                }
            }
        }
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
