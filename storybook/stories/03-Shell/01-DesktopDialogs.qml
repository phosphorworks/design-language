// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell
import Phosphor.Storybook.Wallpaper

// The dialogs of the desktop. A dialog is in the middle of the monitor on which the user started the
// action. It has no shade, because the windows continue to work. The keys go to the dialog.
//
// Escape never changes a file. Return takes the answer with the accent, and that answer never deletes a
// file.
Story {
    id: story

    readonly property var _copy: ({
            "icon": "copy",
            "text": "Copy 12 items to the desktop",
            "status": "working",
            "value": 0.42,
            "detail": "North coast.mov",
            "rate": "118 MB/s"
        })

    component Board: WallpaperPicture {
        default property alias card: middle.data

        width: 520
        height: middle.childrenRect.height + 2 * Metrics.space32
        radius: Metrics.radiusSurface
        look: Theme.dark ? DesktopSamples.darkLook : DesktopSamples.lightLook

        Item {
            id: middle

            x: Math.round((parent.width - childrenRect.width) / 2)
            y: Metrics.space32
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    component Question: DialogCard {
        width: 420
        color: Theme.shellSurface
        defaultAnswer: "reject"
    }

    component Note: DialogCard {
        width: 420
        color: Theme.shellSurface
        acceptText: "Close"
        rejectText: ""
    }

    // Escape is "Skip" and Return is "Keep both". The two change no file that is there.
    component Conflict: DialogCard {
        id: conflict

        property var files: []
        property string next

        width: 460
        color: Theme.shellSurface
        extraText: "Replace"
        rejectText: "Skip"
        acceptText: "Keep both"

        FileConflict {
            width: parent.width
            files: conflict.files
        }

        SettingGroup {
            width: parent.width
            visible: conflict.next !== ""

            SettingRow {
                text: conflict.next

                Switch {
                    Accessible.name: conflict.next
                }
            }
        }
    }

    component Location: DialogCard {
        id: location

        property alias address: addressField.text
        property alias errorText: addressField.errorText

        width: 460
        color: Theme.shellSurface
        title: "Link to a location"
        extraText: "Select a folder"
        acceptText: "Add"

        InputField {
            width: parent.width
            text: "Studio server"
            placeholderText: "Name"
            Accessible.name: placeholderText
        }

        InputField {
            id: addressField

            width: parent.width
            placeholderText: "Web address or folder"
            Accessible.name: placeholderText
        }

        // The cause of an error shows below the field, and must not cover the buttons.
        Item {
            width: parent.width
            height: Metrics.controlHeight - Metrics.space8
            visible: location.errorText !== ""
        }
    }

    Variant {
        name: "A dialog and a copy that runs, on the desktop"

        DesktopIcons {
            width: 1064
            height: 600
            radius: Metrics.radiusSurface
            selected: ["Trash"]

            Question {
                anchors.centerIn: parent
                title: "Empty the trash?"
                text: "This deletes 3 items (48 MB). You cannot undo this."
                acceptText: "Empty the trash"
            }

            DesktopTasks {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Metrics.space16
                tasks: [story._copy]
            }
        }
    }

    Variant {
        name: "A file with the same name. Replace moves the old file to the trash."

        Board {
            Conflict {
                title: "Notes.txt is already on the desktop"
                files: [
                    {
                        "place": "Desktop",
                        "size": "640 B",
                        "time": "2026-12-10 08:31"
                    },
                    {
                        "place": "Documents",
                        "size": "702 B",
                        "time": "2026-12-10 09:15",
                        "newer": true
                    }
                ]
                next: "The same for the next 2 files"
            }
        }
    }

    Variant {
        name: "A folder and a link, in another folder than the desktop"

        Board {
            Conflict {
                title: "Notes.txt is already in Work"
                files: [
                    {
                        "place": "Work",
                        "size": "Folder",
                        "time": "2026-12-10 08:31"
                    },
                    {
                        "place": "Documents",
                        "size": "Link",
                        "time": "2026-12-10 09:15",
                        "newer": true
                    }
                ]
                next: "The same for the next file"
            }
        }
    }

    Variant {
        name: "Only one file, on a disk where nothing can replace it"

        Board {
            Conflict {
                extraText: ""
                title: "Notes.txt is already on the desktop"
                files: [
                    {
                        "place": "Desktop",
                        "size": "640 B",
                        "time": "2026-12-10 08:31"
                    },
                    {
                        "place": "Documents",
                        "size": "2.4 MB",
                        "time": "2026-12-10 09:15",
                        "newer": true
                    }
                ]
            }
        }
    }

    Variant {
        name: "Replace, on a disk that has no trash"

        Board {
            Question {
                title: "Delete the old Notes.txt?"
                text: "This disk has no trash, so the old file cannot come back."
                acceptText: "Delete and replace"
            }
        }
    }

    Variant {
        name: "Replace a folder, on a disk that has no trash"

        Board {
            Question {
                title: "Delete the old Projects?"
                text: "This disk has no trash, so the old folder cannot come back."
                acceptText: "Delete and replace"
            }
        }
    }

    Variant {
        name: "One item in the trash, and its size is not known"

        Board {
            Question {
                title: "Empty the trash?"
                text: "This deletes 1 item. You cannot undo this."
                acceptText: "Empty the trash"
            }
        }
    }

    Variant {
        name: "Move to the trash, on a disk that has no trash. The file stays."

        Board {
            Note {
                title: "Notes.txt cannot go to the trash"
                text: "This disk has no trash. The file is still on the desktop."
            }
        }
    }

    Variant {
        name: "The same for a folder"

        Board {
            Note {
                title: "Projects cannot go to the trash"
                text: "This disk has no trash. The folder is still on the desktop."
            }
        }
    }

    Variant {
        name: "The same for several icons"

        Board {
            Note {
                title: "3 items cannot go to the trash"
                text: "This disk has no trash. The items are still on the desktop."
            }
        }
    }

    Variant {
        name: "Tasks: a copy that runs, a copy with no known size and a copy that failed"

        Board {
            DesktopTasks {
                tasks: [story._copy,
                    {
                        "icon": "copy",
                        "text": "Copy Projects to the desktop",
                        "status": "working",
                        "detail": "Counting the files"
                    },
                    {
                        "icon": "copy",
                        "text": "Copy 9 items to the desktop",
                        "status": "failed",
                        "detail": "The disk is full. 4 of 9 items are on the desktop.",
                        "action": "Try again"
                    }
                ]
            }
        }
    }

    Variant {
        name: "Properties of a picture"

        Board {
            DesktopProperties {
                title: "North coast.png"
                look: DesktopSamples.coastLook
                facts: [["Kind", "PNG picture"], ["Folder", "/home/maya/Desktop", true], ["Size", "2.4 MB"], ["Dimensions", "3840 × 2160"], ["Changed", "2026-12-10 08:31"], ["Access", "Read and change"]]
            }
        }
    }

    Variant {
        name: "Properties of several icons"

        Board {
            DesktopProperties {
                title: "3 selected"
                facts: [["Content", "1 folder, 2 files"], ["Folder", "/home/maya/Desktop", true], ["Size", "148 MB"]]
            }
        }
    }

    Variant {
        name: "Properties of an app"

        Board {
            DesktopProperties {
                title: "Browser"
                launch: "allowed"
                facts: [["Kind", "Link to an app"], ["Command", "browser --new-window", true], ["File", "/home/maya/Desktop/browser.desktop", true]]
            }
        }
    }

    Variant {
        name: "An app that is not allowed to start"

        Board {
            Question {
                width: 460
                title: "Allow \"New game\" to start?"
                text: "This file can run a command on your computer. Allow it only if you trust its source."
                acceptText: "Allow and start"

                // The full command. The user cannot judge a command that the dialog cuts.
                SettingGroup {
                    width: parent.width

                    SettingRow {
                        text: "Command"

                        Text {
                            width: Math.min(implicitWidth, 290)
                            text: "/home/maya/Downloads/new-game/start.sh"
                            textFormat: Text.PlainText
                            wrapMode: Text.WrapAnywhere
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "New, Link to an app"

        Board {
            DesktopAppPicker {
                title: "Link to an app"
                acceptText: "Add"
            }
        }
    }

    Variant {
        name: "Open with, Other app"

        Board {
            DesktopAppPicker {
                title: "Open Notes.txt with"
                acceptText: "Open"
                query: "e"
                current: 1
                always: "Always use this app for text files"
            }
        }
    }

    Variant {
        name: "Open with, for a file of another type"

        Board {
            DesktopAppPicker {
                title: "Open Plan.pdf with"
                acceptText: "Open"
                always: "Always use this app for the type \"PDF document\""
            }
        }
    }

    Variant {
        name: "A file of an unknown type, and no app is there. The button is dim."

        Board {
            DesktopAppPicker {
                title: "Open Notes with"
                acceptText: "Open"
                apps: []
            }
        }
    }

    Variant {
        name: "New, Link to a location"

        Board {
            Location {
                address: "https://studio.example/files"
            }
        }
    }

    Variant {
        name: "An address that is not valid"

        Board {
            Location {
                address: "studio"
                errorText: "Type a web address or a folder"
            }
        }
    }

    Variant {
        name: "The desktop folder does not exist"

        DesktopIcons {
            width: 520
            height: 180
            radius: Metrics.radiusSurface
            problem: "missing"
        }
    }

    Variant {
        name: "The desktop folder cannot be read"

        DesktopIcons {
            width: 520
            height: 180
            radius: Metrics.radiusSurface
            problem: "denied"
        }
    }
}
