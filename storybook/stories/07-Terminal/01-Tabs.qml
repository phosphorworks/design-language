// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The tabs of the terminal. A tab shows the state of its task with a mark, and where the session
// runs with a chip. The tab has no number and no separator.
//
// The desktop draws the title bar, so the tabs are a row of the window below it. The right end of
// the row has the button for a new tab and the button for the list of commands. Flush top-edge
// tabs hide the title bar for top-edge pointer targeting.
Story {
    id: story

    readonly property var tabs: [
        {
            "text": "shell-design"
        },
        {
            "text": "build",
            "status": "working",
            "value": 0.6
        },
        {
            "text": "deploy",
            "status": "blocked",
            "chip": "ssh",
            "chipTone": "warning"
        },
        {
            "text": "tests",
            "status": "done"
        }
    ]

    Variant {
        name: "The tabs are a row of the window, below the title bar of the desktop. The mark is the state of the task in the tab."

        TerminalWindow {
            implicitWidth: 760
            focused: true
            tabs: story.tabs
            onTabPicked: index => tab = index
        }
    }

    Variant {
        name: "Many tabs: the row scrolls, and the current tab stays in view"

        TerminalWindow {
            implicitWidth: 760
            focused: true
            tabs: ["shell", "build", "logs", "deploy", "notes", "docs", "nvim", "htop", "git"]
            tab: 7
            onTabPicked: index => tab = index
        }
    }

    Variant {
        name: "One tab: the row stays, because it has the two buttons"

        TerminalWindow {
            tabs: ["shell-design"]
        }
    }

    Variant {
        name: "Flush top-edge tabs with hidden title bar for top-edge pointer targeting"

        TerminalWindow {
            implicitWidth: 760
            focused: true
            flushTabs: true
            tabs: story.tabs
            onTabPicked: index => tab = index
        }
    }

    Variant {
        name: "The states of a tab: a task that failed, a session as root, a session of an agent"

        TabStrip {
            width: 620
            current: 1
            model: [
                {
                    "text": "tests",
                    "status": "failed"
                },
                {
                    "text": "system",
                    "chip": "root",
                    "chipTone": "danger"
                },
                {
                    "text": "refactor",
                    "status": "working",
                    "chip": "agent",
                    "chipTone": "accent"
                }
            ]
        }
    }
}
