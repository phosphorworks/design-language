// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The list of commands. It is the same surface as the launcher of the shell: one field, and the
// items that match. It has no title, no count and no line of key hints. Each action of the
// terminal is in this list, with its shortcut. The author of a script can tell what its command
// does. The description of the current command is on one quiet line below the list, and a screen
// reader gets it with the command.
Story {
    Variant {
        name: "Each command has an icon, its name and its keys"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 484
            focused: true
            overlay: "palette"
        }
    }

    Variant {
        name: "A search. The command of a script has the word Script."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 484
            focused: true
            overlay: "palette"
            overlayVariant: "search"
        }
    }

    Variant {
        name: "The current command has a description: one line below the list"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 372
            focused: true
            overlay: "palette"
            overlayVariant: "described"
        }
    }

    Variant {
        name: "A long description ends with an ellipsis"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 372
            focused: true
            overlay: "palette"
            overlayVariant: "describedLong"
        }
    }

    Variant {
        name: "A command with no description: the line stays empty, so the list does not move"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 372
            focused: true
            overlay: "palette"
            overlayVariant: "describedNone"
        }
    }

    Variant {
        name: "No command matches"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 344
            focused: true
            overlay: "palette"
            overlayVariant: "none"
        }
    }

    Variant {
        name: "A script lets the user select: the same surface"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 384
            focused: true
            overlay: "select"
        }
    }
}
