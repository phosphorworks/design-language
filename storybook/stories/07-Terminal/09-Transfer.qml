// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps
import Phosphor.Storybook.Shell

// A file transfer. A program in a pane sends a file, asks for files, or names paths on this
// computer. The terminal asks first, with the dialog of the suite. Deny has the accent, so a
// Return that the user types for the shell denies.
//
// The desktop draws the title bar, and the tabs are a row of the window.
//
// After the answer, a card in the corner of the pane shows the transfer. The card does not hold
// the pane. It shows the level, then the result. A transfer that did not work gives its cause.
//
// The terminal does not draw a file picker. Save as, Choose files and Choose a folder ask the
// desktop for a file, through `QFileDialog` and the desktop portal. With the Phosphor shell, the
// shell shows its file picker in a window of its own. With a different desktop, the file dialog of
// that desktop shows. The card tells the user that the program waits.
Story {
    id: story

    readonly property var tabs: [
        {
            "text": "shell-design"
        },
        {
            "text": "deploy",
            "chip": "ssh",
            "chipTone": "warning"
        }
    ]

    readonly property var site: [
        {
            "name": "assets",
            "kind": "folder",
            "value": "9 items"
        },
        {
            "name": "index.html",
            "kind": "file",
            "value": "4 kB"
        },
        {
            "name": "logo.svg",
            "kind": "picture",
            "value": "2 kB"
        },
        {
            "name": "style.css",
            "kind": "file",
            "value": "11 kB"
        }
    ]
    readonly property var downloads: [
        {
            "name": "invoice.pdf",
            "kind": "file",
            "value": "1.2 MB"
        },
        {
            "name": "report.pdf",
            "kind": "file",
            "value": "3.9 MB"
        }
    ]

    component Sample: TerminalWindow {
        implicitWidth: 760
        implicitHeight: 484
        focused: true
        strip: true
        tabs: story.tabs
        tab: 1
    }

    Variant {
        name: "A program sends a file: its name, its size and the folder that gets it"

        Sample {
            implicitHeight: 364
            overlay: "download"
        }
    }

    Variant {
        name: "The folder has a file with this name: the question gives the new name"

        Sample {
            implicitHeight: 444
            overlay: "download"
            overlayVariant: "clash"
        }
    }

    Variant {
        name: "The program gave no size: the question tells that"

        Sample {
            implicitHeight: 364
            overlay: "download"
            overlayVariant: "unknown"
        }
    }

    Variant {
        name: "A program asks for files: the question gives the limit"

        Sample {
            implicitHeight: 384
            overlay: "upload"
        }
    }

    Variant {
        name: "Choose files: the shell shows its file picker, and the card tells that the program waits"

        Item {
            implicitWidth: 960
            implicitHeight: 774

            Sample {
                anchors.fill: parent
                // The picker has the focus, so the window of the terminal does not.
                focused: false
                overlay: "transfer"
                overlayVariant: "picker"
            }

            FilePicker {
                // The picker is a window of the shell above the window of the terminal.
                x: 40
                y: 144
                title: "Files for ssh"
                path: ["Home", "Documents", "Site"]
                many: true
                entries: story.site
                selected: ["index.html", "style.css", "logo.svg"]
            }
        }
    }

    Variant {
        name: "Save as: the picker has the name of a file that is in the folder, and the button says Replace"

        Item {
            implicitWidth: 960
            implicitHeight: 774

            Sample {
                anchors.fill: parent
                // The picker has the focus, so the window of the terminal does not.
                focused: false
                overlay: "transfer"
                overlayVariant: "saveas"
            }

            FilePicker {
                // The picker is a window of the shell above the window of the terminal.
                x: 40
                y: 144
                mode: "save"
                title: "Save the file from ssh"
                path: ["Home", "Downloads"]
                place: "downloads"
                entries: story.downloads
                name: "report.pdf"
            }
        }
    }

    Variant {
        name: "A program writes files: each path, a file that it replaces, and where a link leads"

        Sample {
            implicitHeight: 504
            overlay: "write"
        }
    }

    Variant {
        name: "The last question for the files that wait"

        Sample {
            implicitHeight: 564
            overlay: "write"
            overlayVariant: "last"
        }
    }

    Variant {
        name: "A program reads paths: the icon shows a folder, which gives each file in it"

        Sample {
            implicitHeight: 424
            overlay: "read"
        }
    }

    Variant {
        name: "The transfer runs: the level, the amount and the speed. The button stops it."

        Sample {
            implicitHeight: 304
            overlay: "transfer"
        }
    }

    Variant {
        name: "The program gave no size: a spinner and the amount that came"

        Sample {
            implicitHeight: 304
            overlay: "transfer"
            overlayVariant: "unknown"
        }
    }

    Variant {
        name: "The file is complete: the card tells where it is, and one action shows it"

        Sample {
            implicitHeight: 304
            overlay: "transfer"
            overlayVariant: "done"
        }
    }

    Variant {
        name: "The download did not work: the card gives the cause"

        Sample {
            implicitHeight: 304
            overlay: "transfer"
            overlayVariant: "failed"
        }
    }

    Variant {
        name: "The program has the files"

        Sample {
            implicitHeight: 304
            overlay: "transfer"
            overlayVariant: "sent"
        }
    }

    Variant {
        name: "The files are too large: the cause has the size and the limit"

        Sample {
            implicitHeight: 304
            overlay: "transfer"
            overlayVariant: "refused"
        }
    }
}
