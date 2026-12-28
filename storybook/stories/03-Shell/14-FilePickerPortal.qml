// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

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
            "icon": "home",
            "path": "/home/alex"
        },
        {
            "id": "desktop",
            "text": "Desktop",
            "icon": "screen",
            "path": "/home/alex/Desktop"
        },
        {
            "id": "documents",
            "text": "Documents",
            "icon": "file",
            "path": "/home/alex/Documents"
        },
        {
            "id": "downloads",
            "text": "Downloads",
            "icon": "download",
            "path": "/home/alex/Downloads"
        },
        {
            "id": "pictures",
            "text": "Pictures",
            "icon": "image",
            "path": "/home/alex/Pictures"
        },
        {
            "id": "music",
            "text": "Music",
            "icon": "music",
            "path": "/home/alex/Music"
        },
        {
            "id": "videos",
            "text": "Videos",
            "icon": "camera",
            "path": "/home/alex/Videos"
        },
        {
            "heading": true,
            "text": "Bookmarks"
        },
        {
            "id": "projects",
            "text": "Projects",
            "icon": "folder",
            "path": "/home/alex/Projects"
        },
        {
            "id": "layouts",
            "text": "Layouts",
            "icon": "folder",
            "path": "/home/alex/Documents/Layouts"
        },
        {
            "heading": true,
            "text": "Devices"
        },
        {
            "id": "backup",
            "text": "Backup SSD",
            "icon": "disk",
            "path": "/run/media/alex/Backup",
            "detail": "1.2 TB",
            "ejectable": true
        },
        {
            "id": "usb",
            "text": "USB Drive",
            "icon": "disk",
            "path": "/run/media/alex/USB",
            "detail": "32 GB",
            "ejectable": true
        }
    ]

    readonly property var archiveEntries: [
        {
            "name": "2026",
            "path": "/run/media/alex/Backup/Archives/2026",
            "isDir": true,
            "size": "8 items",
            "selectable": true
        },
        {
            "name": "Configs",
            "path": "/run/media/alex/Backup/Archives/Configs",
            "isDir": true,
            "size": "4 items",
            "selectable": true
        },
        {
            "name": "home-2026-12-10.tar.zst",
            "path": "/run/media/alex/Backup/Archives/home-2026-12-10.tar.zst",
            "isDir": false,
            "size": "420 MB",
            "selectable": true
        },
        {
            "name": "layouts-2026-12-14.tar.zst",
            "path": "/run/media/alex/Backup/Archives/layouts-2026-12-14.tar.zst",
            "isDir": false,
            "size": "14 MB",
            "selectable": true
        },
        {
            "name": "notes-backup.txt",
            "path": "/run/media/alex/Backup/Archives/notes-backup.txt",
            "isDir": false,
            "size": "12 kB",
            "selectable": false
        }
    ]

    readonly property var documentEntries: [
        {
            "name": "Drafts",
            "path": "/home/alex/Documents/Notes/Drafts",
            "isDir": true,
            "size": "5 items",
            "selectable": true
        },
        {
            "name": "architecture.md",
            "path": "/home/alex/Documents/Notes/architecture.md",
            "isDir": false,
            "size": "18 kB",
            "selectable": true
        },
        {
            "name": "release-plan.md",
            "path": "/home/alex/Documents/Notes/release-plan.md",
            "isDir": false,
            "size": "9 kB",
            "selectable": true
        },
        {
            "name": "shortcuts.md",
            "path": "/home/alex/Documents/Notes/shortcuts.md",
            "isDir": false,
            "size": "4 kB",
            "selectable": true
        },
        {
            "name": "diagram.png",
            "path": "/home/alex/Documents/Notes/diagram.png",
            "isDir": false,
            "isImage": true,
            "size": "140 kB",
            "selectable": false
        }
    ]

    readonly property var exportEntries: [
        {
            "name": "Archive",
            "path": "/home/alex/Documents/Exports/Archive",
            "isDir": true,
            "size": "6 items",
            "selectable": true
        },
        {
            "name": "2026",
            "path": "/home/alex/Documents/Exports/2026",
            "isDir": true,
            "size": "14 items",
            "selectable": true
        },
        {
            "name": "readme.md",
            "path": "/home/alex/Documents/Exports/readme.md",
            "isDir": false,
            "size": "1 kB",
            "selectable": true
        }
    ]

    readonly property var layoutEntries: [
        {
            "name": "Archive",
            "path": "/home/alex/Documents/Layouts/Archive",
            "isDir": true,
            "size": "12 items",
            "selectable": true
        },
        {
            "name": "Shared",
            "path": "/home/alex/Documents/Layouts/Shared",
            "isDir": true,
            "size": "3 items",
            "selectable": true
        },
        {
            "name": "coding.json",
            "path": "/home/alex/Documents/Layouts/coding.json",
            "isDir": false,
            "size": "2 kB",
            "selectable": true
        },
        {
            "name": "priority.json",
            "path": "/home/alex/Documents/Layouts/priority.json",
            "isDir": false,
            "size": "1 kB",
            "selectable": true
        },
        {
            "name": "ultrawide.json",
            "path": "/home/alex/Documents/Layouts/ultrawide.json",
            "isDir": false,
            "size": "3 kB",
            "selectable": true
        },
        {
            "name": "notes.txt",
            "path": "/home/alex/Documents/Layouts/notes.txt",
            "isDir": false,
            "size": "640 B",
            "selectable": true
        }
    ]

    Variant {
        name: "Places sidebar: XDG folders, bookmarks and mounted devices with eject"

        FilePicker {
            title: "Restore an archive"
            places: story.portalPlaces
            currentPath: "/run/media/alex/Backup"
            breadcrumbs: [
                {
                    "name": "Backup SSD",
                    "path": "/run/media/alex/Backup"
                },
                {
                    "name": "Archives",
                    "path": "/run/media/alex/Backup/Archives"
                }
            ]
            entries: story.archiveEntries
            selectedPaths: ["/run/media/alex/Backup/Archives/layouts-2026-12-14.tar.zst"]
            filters: ["Archives", "All files"]
        }
    }

    Variant {
        name: "Portal choices on open: encoding menu and read-only check above the footer"

        FilePicker {
            title: "Open a document"
            places: story.portalPlaces
            currentPath: "/home/alex/Documents"
            breadcrumbs: [
                {
                    "name": "Home",
                    "path": "/home/alex"
                },
                {
                    "name": "Documents",
                    "path": "/home/alex/Documents"
                },
                {
                    "name": "Notes",
                    "path": "/home/alex/Documents/Notes"
                }
            ]
            entries: story.documentEntries
            selectedPaths: ["/home/alex/Documents/Notes/release-plan.md"]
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
            currentPath: "/home/alex/Pictures"
            breadcrumbs: [
                {
                    "name": "Home",
                    "path": "/home/alex"
                },
                {
                    "name": "Pictures",
                    "path": "/home/alex/Pictures"
                },
                {
                    "name": "Exports",
                    "path": "/home/alex/Pictures/Exports"
                }
            ]
            entries: [
                {
                    "name": "Wallpapers",
                    "path": "/home/alex/Pictures/Exports/Wallpapers",
                    "isDir": true,
                    "size": "24 items",
                    "selectable": true
                },
                {
                    "name": "overview.png",
                    "path": "/home/alex/Pictures/Exports/overview.png",
                    "isDir": false,
                    "isImage": true,
                    "size": "410 kB",
                    "selectable": true
                },
                {
                    "name": "panel-dark.png",
                    "path": "/home/alex/Pictures/Exports/panel-dark.png",
                    "isDir": false,
                    "isImage": true,
                    "size": "280 kB",
                    "selectable": true
                }
            ]
            viewMode: "list"
            fileName: "desktop-shot.png"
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
            currentPath: "/home/alex/Documents/Exports"
            breadcrumbs: [
                {
                    "name": "Home",
                    "path": "/home/alex"
                },
                {
                    "name": "Documents",
                    "path": "/home/alex/Documents"
                },
                {
                    "name": "Exports",
                    "path": "/home/alex/Documents/Exports"
                }
            ]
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
            currentPath: "/home/alex/Documents/Layouts"
            breadcrumbs: [
                {
                    "name": "Home",
                    "path": "/home/alex"
                },
                {
                    "name": "Documents",
                    "path": "/home/alex/Documents"
                },
                {
                    "name": "Layouts",
                    "path": "/home/alex/Documents/Layouts"
                }
            ]
            entries: story.layoutEntries
            saveFiles: ["coding.json", "priority.json", "studio.json", "focus.json"]
            conflictingFiles: ["coding.json", "priority.json"]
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
                        font.pixelSize: Metrics.textSize("textBody", 1)
                        font.weight: Metrics.weightBody
                    }
                }
            }

            Scrim {
                anchors.fill: parent
                shown: true
                bottomLeftRadius: Math.max(0, Metrics.radiusSurface - Metrics.lineWidth)
                bottomRightRadius: bottomLeftRadius

                FilePicker {
                    anchors.centerIn: parent
                    width: 820
                    height: 540
                    title: "Upload files"
                    places: story.portalPlaces
                    currentPath: "/home/alex/Documents"
                    breadcrumbs: [
                        {
                            "name": "Home",
                            "path": "/home/alex"
                        },
                        {
                            "name": "Documents",
                            "path": "/home/alex/Documents"
                        },
                        {
                            "name": "Notes",
                            "path": "/home/alex/Documents/Notes"
                        }
                    ]
                    entries: story.documentEntries
                    selectedPaths: ["/home/alex/Documents/Notes/release-plan.md"]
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
