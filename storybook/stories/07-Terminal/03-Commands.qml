// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The list of commands. It is the same surface as the launcher of the shell: one field, and the
// items that match. It has no title, no count and no line of key hints. Each action of the
// terminal is in this list, with its shortcut.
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
