// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The questions that the terminal asks. Each one is the dialog of the suite: a title that is the
// question, one sentence, and two buttons. The button with the accent is the safe answer or the
// answer that the user asked for. Close confirmations separate closing one pane from closing a
// whole multi-pane tab.
Story {
    id: story

    readonly property var splitTabs: [
        {
            "text": "build",
            "chip": "3 panes",
            "chipTone": "accent",
            "status": "working"
        },
        {
            "text": "logs"
        }
    ]

    Variant {
        name: "A tab that runs a program closes"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            overlay: "confirm"
        }
    }

    Variant {
        name: "Scoped close confirmation for one pane while sibling panes stay open"

        TerminalWindow {
            implicitWidth: 900
            implicitHeight: 460
            focused: true
            panes: "three"
            pane: 1
            paneHeaders: true
            tabs: story.splitTabs
            overlay: "confirm"
            overlayVariant: "pane"
        }
    }

    Variant {
        name: "Scoped close confirmation for a three-pane tab listing active commands across panes"

        TerminalWindow {
            implicitWidth: 900
            implicitHeight: 480
            focused: true
            panes: "three"
            pane: 1
            paneHeaders: true
            tabs: story.splitTabs
            overlay: "confirm"
            overlayVariant: "tab"
        }
    }

    Variant {
        name: "A paste with more than one line"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 484
            focused: true
            overlay: "paste"
        }
    }

    Variant {
        name: "A program wants the clipboard. Deny is the button with the accent."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            overlay: "clipboard"
        }
    }

    Variant {
        name: "A link that opens a different app"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            overlay: "link"
        }
    }

    Variant {
        name: "The name of a tab"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            overlay: "title"
        }
    }
}
