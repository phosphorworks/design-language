// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The panes of one tab. The pane that takes the keys has the accent edge and the other panes are
// dim. A thin line separates two panes. Optional compact headers show the title, working directory,
// shell and pane actions. A maximized pane fills the pane area while keeping its split tree.
// Drag previews show tab-to-pane docking and pane-to-tab promotion.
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
        },
        {
            "text": "deploy",
            "chip": "ssh",
            "chipTone": "warning"
        }
    ]

    Variant {
        name: "Two panes. The left pane takes the keys and has the accent edge."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            panes: "two"
        }
    }

    Variant {
        name: "Two panes at the right edge. Moving focus right hands off to Phosphor."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            panes: "two"
            pane: 1
            paneTitles: true
        }
    }

    Variant {
        name: "Three panes with their names. The pane that takes the keys has the accent edge, and so has its name."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            panes: "three"
            pane: 1
            paneTitles: true
        }
    }

    Variant {
        name: "Three panes with compact headers showing title, path, shell and pane actions"

        TerminalWindow {
            implicitWidth: 960
            implicitHeight: 480
            focused: true
            panes: "three"
            pane: 1
            paneHeaders: true
            tabs: story.splitTabs
        }
    }

    Variant {
        name: "Minimal three-pane split with hidden headers and thin split borders"

        TerminalWindow {
            implicitWidth: 960
            implicitHeight: 444
            focused: true
            panes: "three"
            pane: 1
            paneHeaders: false
            paneTitles: false
            tabs: story.splitTabs
        }
    }

    Variant {
        name: "Maximized pane keeping the three-pane split tree with a tab chip and restore control"

        TerminalWindow {
            implicitWidth: 960
            implicitHeight: 444
            focused: true
            panes: "three"
            pane: 1
            paneHeaders: true
            paneMaximized: true
            tabs: story.splitTabs
        }
    }

    Variant {
        name: "Tab-to-pane directional drop target preview when docking a tab onto the right edge"

        TerminalWindow {
            implicitWidth: 960
            implicitHeight: 444
            focused: true
            panes: "two"
            pane: 0
            paneHeaders: true
            dropZone: "right"
            dropPane: 0
            dropLabel: "Dock logs right"
        }
    }

    Variant {
        name: "Pane-to-tab-strip promotion preview with drop line, ghost pill and detach affordance"

        TerminalWindow {
            implicitWidth: 960
            implicitHeight: 444
            focused: true
            panes: "two"
            pane: 0
            paneHeaders: true
            promoteDrop: true
        }
    }
}
