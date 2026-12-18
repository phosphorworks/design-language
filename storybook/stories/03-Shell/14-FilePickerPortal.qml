// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The portal states of the shell file picker (org.freedesktop.impl.portal.FileChooser). The
// sidebar lists XDG folders, bookmarks and mounted devices. Portal requests add choices above the
// footer, save multiple files into one folder, and open as a modal surface above the parent window.
Story {
    id: story

    readonly property var portalPlaces: [
        {
            "heading": true,
            "text": "Places"
        },
        {
            "id": "home",
            "text": "Home",
            "icon": "home"
        },
        {
            "id": "desktop",
            "text": "Desktop",
            "icon": "screen"
        },
        {
            "id": "documents",
            "text": "Documents",
            "icon": "file"
        },
        {
            "id": "downloads",
            "text": "Downloads",
            "icon": "download"
        },
        {
            "id": "pictures",
            "text": "Pictures",
            "icon": "image"
        },
        {
            "id": "music",
            "text": "Music",
            "icon": "music"
        },
        {
            "id": "videos",
            "text": "Videos",
            "icon": "camera"
        },
        {
            "heading": true,
            "text": "Bookmarks"
        },
        {
            "id": "projects",
            "text": "Projects",
            "icon": "folder"
        },
        {
            "id": "layouts",
            "text": "Layouts",
            "icon": "folder"
        },
        {
            "heading": true,
            "text": "Devices"
        },
        {
            "id": "backup",
            "text": "Backup SSD",
            "icon": "disk",
            "detail": "1.2 TB",
            "ejectable": true
        },
        {
            "id": "usb",
            "text": "USB Drive",
            "icon": "disk",
            "detail": "32 GB",
            "ejectable": true
        }
    ]

    readonly property var archiveEntries: [
        {
            "name": "2026",
            "kind": "folder",
            "value": "8 items"
        },
        {
            "name": "Configs",
            "kind": "folder",
            "value": "4 items"
        },
        {
            "name": "home-2026-12-10.tar.zst",
            "kind": "file",
            "value": "420 MB"
        },
        {
            "name": "layouts-2026-12-14.tar.zst",
            "kind": "file",
            "value": "14 MB"
        },
        {
            "name": "notes-backup.txt",
            "kind": "file",
            "value": "12 kB",
            "off": true
        }
    ]

    readonly property var documentEntries: [
        {
            "name": "Drafts",
            "kind": "folder",
            "value": "5 items"
        },
        {
            "name": "architecture.md",
            "kind": "file",
            "value": "18 kB"
        },
        {
            "name": "release-plan.md",
            "kind": "file",
            "value": "9 kB"
        },
        {
            "name": "shortcuts.md",
            "kind": "file",
            "value": "4 kB"
        },
        {
            "name": "diagram.png",
            "kind": "picture",
            "value": "140 kB",
            "off": true
        }
    ]

    readonly property var exportEntries: [
        {
            "name": "Archive",
            "kind": "folder",
            "value": "6 items"
        },
        {
            "name": "2026",
            "kind": "folder",
            "value": "14 items"
        },
        {
            "name": "readme.md",
            "kind": "file",
            "value": "1 kB"
        }
    ]

    readonly property var layoutEntries: [
        {
            "name": "Archive",
            "kind": "folder",
            "value": "12 items"
        },
        {
            "name": "Shared",
            "kind": "folder",
            "value": "3 items"
        },
        {
            "name": "coding.json",
            "kind": "file",
            "value": "2 kB"
        },
        {
            "name": "priority.json",
            "kind": "file",
            "value": "1 kB"
        },
        {
            "name": "ultrawide.json",
            "kind": "file",
            "value": "3 kB"
        },
        {
            "name": "notes.txt",
            "kind": "file",
            "value": "640 B"
        }
    ]

    Variant {
        name: "Places sidebar: XDG folders, bookmarks and mounted devices with eject"

        FilePicker {
            title: "Restore an archive"
            places: story.portalPlaces
            place: "backup"
            path: ["Backup SSD", "Archives"]
            entries: story.archiveEntries
            selected: ["layouts-2026-12-14.tar.zst"]
            filters: ["Archives", "All files"]
        }
    }

    Variant {
        name: "Portal choices on open: encoding menu and read-only check above the footer"

        FilePicker {
            title: "Open a document"
            places: story.portalPlaces
            place: "documents"
            path: ["Home", "Documents", "Notes"]
            entries: story.documentEntries
            selected: ["release-plan.md"]
            filters: ["Markdown", "Plain text", "All files"]
            choices: [
                {
                    "id": "encoding",
                    "label": "Encoding",
                    "options": ["UTF-8", "UTF-16", "ISO-8859-1"],
                    "value": "UTF-8"
                },
                {
                    "id": "read_only",
                    "label": "Open read-only",
                    "value": true
                }
            ]
        }
    }

    Variant {
        name: "Portal choices on save: format menu and two checks above the file name"

        FilePicker {
            mode: "save"
            title: "Export image"
            places: story.portalPlaces
            place: "pictures"
            path: ["Home", "Pictures", "Exports"]
            entries: [
                {
                    "name": "Wallpapers",
                    "kind": "folder",
                    "value": "24 items"
                },
                {
                    "name": "overview.png",
                    "kind": "picture",
                    "value": "410 kB"
                },
                {
                    "name": "panel-dark.png",
                    "kind": "picture",
                    "value": "280 kB"
                }
            ]
            name: "desktop-shot.png"
            choices: [
                {
                    "id": "format",
                    "label": "Format",
                    "options": ["PNG (lossless)", "WebP", "JPEG"],
                    "value": "PNG (lossless)"
                },
                {
                    "id": "metadata",
                    "label": "Include metadata",
                    "value": true
                },
                {
                    "id": "profile",
                    "label": "Embed color profile",
                    "value": false
                }
            ]
        }
    }

    Variant {
        name: "SaveFiles folder mode: choose a destination folder for four files"

        FilePicker {
            mode: "saveFiles"
            title: "Save 4 files to folder"
            places: story.portalPlaces
            place: "documents"
            path: ["Home", "Documents", "Exports"]
            entries: story.exportEntries
            saveFiles: ["coding.json", "priority.json", "studio.json", "focus.json"]
        }
    }

    Variant {
        name: "SaveFiles with conflicts: matching files show Replace and the primary button counts them"

        FilePicker {
            mode: "saveFiles"
            title: "Save 4 files to folder"
            places: story.portalPlaces
            place: "layouts"
            path: ["Home", "Documents", "Layouts"]
            entries: story.layoutEntries
            saveFiles: ["coding.json", "priority.json", "studio.json", "focus.json"]
        }
    }

    Variant {
        name: "Portal modal above the parent window: the shell owns the picker surface"

        WindowFrame {
            width: 960
            height: 640
            icon: "afterglow"
            title: "Afterglow"
            focused: false

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space20
                spacing: Metrics.space8

                Repeater {
                    model: ["~/work/demo $ git status", "On branch main", "nothing to commit, working tree clean", "~/work/demo $ "]

                    Text {
                        required property string modelData
                        required property int index

                        text: modelData
                        color: index === 0 || index === 3 ? Theme.text : Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textBody
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                bottomLeftRadius: Math.max(0, Metrics.radiusSurface - Metrics.lineWidth)
                bottomRightRadius: bottomLeftRadius
                color: Theme.shade

                FilePicker {
                    anchors.centerIn: parent
                    width: 820
                    height: 540
                    title: "Upload files"
                    places: story.portalPlaces
                    place: "documents"
                    path: ["Home", "Documents", "Notes"]
                    entries: story.documentEntries
                    selected: ["release-plan.md"]
                    filters: ["Markdown", "All files"]
                    choices: [
                        {
                            "id": "encoding",
                            "label": "Encoding",
                            "options": ["UTF-8", "UTF-16", "ISO-8859-1"],
                            "value": "UTF-8"
                        },
                        {
                            "id": "read_only",
                            "label": "Open read-only",
                            "value": true
                        }
                    ]
                }
            }
        }
    }
}
