// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    id: story

    readonly property var tabs: [
        {
            "text": "shell"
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
        name: "Tabs with the state of their task"
        surface: true

        TabStrip {
            width: 640
            model: story.tabs
            onPicked: index => current = index
        }
    }

    Variant {
        name: "The tabs do not fit: the row scrolls to the current tab"
        surface: true

        TabStrip {
            width: 420
            current: 4
            model: ["one", "two", "three", "four", "five", "six"].map(name => ({
                        "text": name
                    }))
            onPicked: index => current = index
        }
    }

    Variant {
        name: "One tab: current, with a task that failed, with a session as root"
        surface: true

        Row {
            spacing: Metrics.gap

            WindowTab {
                text: "shell"
                current: true
            }

            WindowTab {
                text: "tests"
                status: "failed"
            }

            WindowTab {
                text: "system"
                chip: "root"
                chipTone: "danger"
            }
        }
    }

    Variant {
        name: "A locked tab stays on its folder, and a tab with no close button cannot close"
        surface: true

        TabStrip {
            width: 640
            current: 1
            model: [
                {
                    "text": "Projects",
                    "locked": true
                },
                {
                    "text": "Downloads",
                    "locked": true
                },
                {
                    "text": "Log",
                    "closable": false
                }
            ]
            onPicked: index => current = index
        }
    }

    Variant {
        name: "The tabs of a panel without the keyboard are dim"
        surface: true

        TabStrip {
            width: 640
            active: false
            current: 1
            model: story.tabs
        }
    }

    Variant {
        name: "A dragged tab: the line shows the place that it gets"
        surface: true

        TabStrip {
            width: 640
            current: 0
            dropIndex: 2
            model: story.tabs
        }
    }

    Variant {
        name: "Two strips take the tabs of each other: drag a tab to the other strip"
        surface: true

        Row {
            id: pair

            property var leftTabs: ["Projects", "Downloads", "Music"].map(name => ({
                        "text": name
                    }))
            property var rightTabs: ["Backup"].map(name => ({
                        "text": name
                    }))

            // Moves a tab in one strip, or from one strip to the other.
            function move(fromLeft: bool, toLeft: bool, from: int, to: int) {
                const source = (fromLeft ? leftTabs : rightTabs).slice();
                const entry = source.splice(from, 1)[0];
                const target = fromLeft === toLeft ? source : (toLeft ? leftTabs : rightTabs).slice();
                target.splice(to, 0, entry);
                if (fromLeft)
                    leftTabs = source;
                else
                    rightTabs = source;
                if (toLeft)
                    leftTabs = target;
                else
                    rightTabs = target;
            }

            spacing: Metrics.space8

            TabStrip {
                width: 330
                group: "story"
                model: pair.leftTabs
                onMoved: (from, to) => pair.move(true, true, from, to)
                onReceived: (source, from, to) => pair.move(false, true, from, to)
            }

            TabStrip {
                width: 330
                group: "story"
                model: pair.rightTabs
                onMoved: (from, to) => pair.move(false, false, from, to)
                onReceived: (source, from, to) => pair.move(true, false, from, to)
            }
        }
    }

    Variant {
        name: "The states of a task: working, a known part, waiting for the user, done, failed"

        Row {
            spacing: Metrics.gapLoose

            StatusMark {
                status: "working"
            }

            StatusMark {
                status: "working"
                value: 0.4
            }

            StatusMark {
                status: "blocked"
            }

            StatusMark {
                status: "done"
            }

            StatusMark {
                status: "failed"
            }
        }
    }
}
