// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// A file transfer. A program in a pane sends a file, asks for files, or names paths on this
// computer. The terminal asks first, with the dialog of the suite. Deny has the accent, so a
// Return that the user types for the shell denies.
//
// After the answer, a card in the corner of the pane shows the transfer. The card does not hold
// the pane. It shows the level, then the result. A transfer that did not work gives its cause.
//
// The terminal does not draw a file picker. Save as, Choose files and Choose a folder open the
// file dialog of the desktop, through the desktop portal. The card tells the user that the
// program waits.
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

    component Sample: TerminalWindow {
        implicitWidth: 760
        implicitHeight: 440
        focused: true
        tabs: story.tabs
        tab: 1
    }

    Variant {
        name: "A program sends a file: its name, its size and the folder that gets it"

        Sample {
            implicitHeight: 320
            overlay: "download"
        }
    }

    Variant {
        name: "The folder has a file with this name: the question gives the new name"

        Sample {
            implicitHeight: 400
            overlay: "download"
            overlayVariant: "clash"
        }
    }

    Variant {
        name: "The program gave no size: the question tells that"

        Sample {
            implicitHeight: 320
            overlay: "download"
            overlayVariant: "unknown"
        }
    }

    Variant {
        name: "A program asks for files: the question gives the limit"

        Sample {
            implicitHeight: 340
            overlay: "upload"
        }
    }

    Variant {
        name: "The file dialog of the desktop is open: the card tells that the program waits"

        Sample {
            implicitHeight: 260
            overlay: "transfer"
            overlayVariant: "picker"
        }
    }

    Variant {
        name: "A program writes files: each path, a file that it replaces, and where a link leads"

        Sample {
            implicitHeight: 460
            overlay: "write"
        }
    }

    Variant {
        name: "The last question for the files that wait"

        Sample {
            implicitHeight: 520
            overlay: "write"
            overlayVariant: "last"
        }
    }

    Variant {
        name: "A program reads paths: the icon shows a folder, which gives each file in it"

        Sample {
            implicitHeight: 380
            overlay: "read"
        }
    }

    Variant {
        name: "The transfer runs: the level, the amount and the speed. The button stops it."

        Sample {
            implicitHeight: 260
            overlay: "transfer"
        }
    }

    Variant {
        name: "The program gave no size: a spinner and the amount that came"

        Sample {
            implicitHeight: 260
            overlay: "transfer"
            overlayVariant: "unknown"
        }
    }

    Variant {
        name: "The file is complete: the card tells where it is, and one action shows it"

        Sample {
            implicitHeight: 260
            overlay: "transfer"
            overlayVariant: "done"
        }
    }

    Variant {
        name: "The download did not work: the card gives the cause"

        Sample {
            implicitHeight: 260
            overlay: "transfer"
            overlayVariant: "failed"
        }
    }

    Variant {
        name: "The program has the files"

        Sample {
            implicitHeight: 260
            overlay: "transfer"
            overlayVariant: "sent"
        }
    }

    Variant {
        name: "The files are too large: the cause has the size and the limit"

        Sample {
            implicitHeight: 260
            overlay: "transfer"
            overlayVariant: "refused"
        }
    }
}
