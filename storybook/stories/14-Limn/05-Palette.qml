// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Keyboard navigation overlays in Limn: quick open, command palette, go to symbol
// and go to line. They reuse the Palette surface with shortcut Keycap pills.
Story {
    Variant {
        name: "Quick open (Ctrl+P) with fuzzy file matching, path details and recent badges"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 640
            overlay: "quickOpen"
            overlayQuery: "at"
        }
    }

    Variant {
        name: "Command palette (Ctrl+Shift+P) with grouped commands and shortcut keycaps"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 640
            overlay: "commands"
        }
    }

    Variant {
        name: "Go to symbol (Ctrl+Shift+O) listing functions and types in the current file"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 640
            overlay: "symbols"
            overlayQuery: "@"
        }
    }

    Variant {
        name: "Go to line (Ctrl+G) compact jump input over the editor surface"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 540
            overlay: "gotoLine"
            overlayQuery: ":18:48"
        }
    }
}
