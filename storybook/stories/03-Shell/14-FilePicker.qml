// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// An app asks the shell for a file, and the shell shows this picker. Each app then has the same
// picker: the layout editor for an import, the settings for a wallpaper or a pack.
Story {
    id: story

    readonly property var places: [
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
        }
    ]
    readonly property var layouts: [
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
            "selectable": false
        },
        {
            "name": "preview.png",
            "path": "/home/alex/Documents/Layouts/preview.png",
            "isDir": false,
            "isImage": true,
            "size": "84 kB",
            "selectable": false
        }
    ]
    readonly property var pictures: [
        {
            "name": "Seasons",
            "path": "/home/alex/Pictures/Wallpapers/Seasons",
            "isDir": true,
            "selectable": true
        },
        {
            "name": "after-hours.jpg",
            "path": "/home/alex/Pictures/Wallpapers/after-hours.jpg",
            "isDir": false,
            "isImage": true,
            "thumbnail": Qt.resolvedUrl("../../assets/cover-awake.jpg"),
            "selectable": true
        },
        {
            "name": "first-light.jpg",
            "path": "/home/alex/Pictures/Wallpapers/first-light.jpg",
            "isDir": false,
            "isImage": true,
            "thumbnail": Qt.resolvedUrl("../../assets/cover-a-walk.jpg"),
            "selectable": true
        },
        {
            "name": "glacier.jpg",
            "path": "/home/alex/Pictures/Wallpapers/glacier.jpg",
            "isDir": false,
            "isImage": true,
            "thumbnail": Qt.resolvedUrl("../../assets/cover-awake.jpg"),
            "selectable": true
        },
        {
            "name": "moss.jpg",
            "path": "/home/alex/Pictures/Wallpapers/moss.jpg",
            "isDir": false,
            "isImage": true,
            "selectable": true
        },
        {
            "name": "signal.png",
            "path": "/home/alex/Pictures/Wallpapers/signal.png",
            "isDir": false,
            "isImage": true,
            "selectable": true
        },
        {
            "name": "tide.jpg",
            "path": "/home/alex/Pictures/Wallpapers/tide.jpg",
            "isDir": false,
            "isImage": true,
            "thumbnail": Qt.resolvedUrl("../../assets/cover-a-walk.jpg"),
            "selectable": true
        }
    ]

    Variant {
        name: "Open: the check is on the file. A file that the app cannot take is dim."

        FilePicker {
            title: "Import a layout"
            places: story.places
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
            entries: story.layouts
            selectedPaths: ["/home/alex/Documents/Layouts/priority.json"]
            filters: ["Layouts", "All files"]
            activeFilterIndex: 0
        }
    }

    Variant {
        name: "Save: the field has the name of the file"

        FilePicker {
            mode: "save"
            title: "Export the layout"
            places: story.places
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
            entries: story.layouts
            fileName: "focus.json"
            canCreateFolder: true
        }
    }

    Variant {
        name: "Save, with the name of a file that is in the folder: the button says Replace"

        FilePicker {
            mode: "save"
            title: "Export the layout"
            places: story.places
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
            entries: story.layouts
            fileName: "priority.json"
            fileExists: true
        }
    }

    Variant {
        name: "More than one file: the button has the number"

        FilePicker {
            title: "Add shader packs"
            places: story.places
            currentPath: "/home/alex/Downloads"
            breadcrumbs: [
                {
                    "name": "Home",
                    "path": "/home/alex"
                },
                {
                    "name": "Downloads",
                    "path": "/home/alex/Downloads"
                }
            ]
            multiple: true
            entries: [
                {
                    "name": "aurora.pack",
                    "path": "/home/alex/Downloads/aurora.pack",
                    "isDir": false,
                    "size": "210 kB",
                    "selectable": true
                },
                {
                    "name": "ember.pack",
                    "path": "/home/alex/Downloads/ember.pack",
                    "isDir": false,
                    "size": "96 kB",
                    "selectable": true
                },
                {
                    "name": "glass.pack",
                    "path": "/home/alex/Downloads/glass.pack",
                    "isDir": false,
                    "size": "148 kB",
                    "selectable": true
                },
                {
                    "name": "invoice.pdf",
                    "path": "/home/alex/Downloads/invoice.pdf",
                    "isDir": false,
                    "size": "1.2 MB",
                    "selectable": false
                }
            ]
            selectedPaths: ["/home/alex/Downloads/aurora.pack", "/home/alex/Downloads/glass.pack"]
        }
    }

    Variant {
        name: "A folder of pictures shows the pictures"

        FilePicker {
            title: "Wallpaper"
            places: story.places
            currentPath: "/home/alex/Pictures/Wallpapers"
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
                    "name": "Wallpapers",
                    "path": "/home/alex/Pictures/Wallpapers"
                }
            ]
            viewMode: "grid"
            entries: story.pictures
            selectedPaths: ["/home/alex/Pictures/Wallpapers/glacier.jpg"]
        }
    }

    Variant {
        name: "A folder: the button takes the open folder"

        FilePicker {
            mode: "folder"
            title: "Folder for the screenshots"
            places: story.places
            currentPath: "/home/alex/Pictures/Screenshots"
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
                    "name": "Screenshots",
                    "path": "/home/alex/Pictures/Screenshots"
                }
            ]
            entries: [
                {
                    "name": "2026",
                    "path": "/home/alex/Pictures/Screenshots/2026",
                    "isDir": true,
                    "size": "148 items",
                    "selectable": true
                },
                {
                    "name": "Work",
                    "path": "/home/alex/Pictures/Screenshots/Work",
                    "isDir": true,
                    "size": "31 items",
                    "selectable": true
                }
            ]
        }
    }

    Variant {
        name: "A folder with no files"

        FilePicker {
            title: "Import a layout"
            places: story.places
            currentPath: "/home/alex/Documents/New folder"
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
                    "name": "New folder",
                    "path": "/home/alex/Documents/New folder"
                }
            ]
        }
    }

    Variant {
        name: "A search with no match"

        FilePicker {
            title: "Import a layout"
            places: story.places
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
            entries: story.layouts
            searchQuery: "wide screen"
        }
    }
}
