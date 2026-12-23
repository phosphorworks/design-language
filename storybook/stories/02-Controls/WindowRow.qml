// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// The row of a window below the title bar. The desktop draws the title bar, so the tabs and the
// controls of the app are in this row. The row has no window buttons.
Story {
    Variant {
        name: "One strip, the button for a new tab and the controls of the app at the right end"

        WindowFrame {
            width: 720
            height: 140
            icon: "terminal"
            title: "Terminal"
            focused: true

            WindowRow {
                width: parent.width
                addVisible: true

                TabStrip {
                    addVisible: false
                    model: ["shell", "build", "logs"].map(name => ({
                                "text": name
                            }))
                }

                tools: IconButton {
                    iconName: "commands"
                    text: "Commands"
                }
            }
        }
    }

    Variant {
        name: "Two panels: each strip is above its panel, and the panel without the keyboard has dim tabs"

        WindowFrame {
            id: frame

            width: 900
            height: 220
            icon: "folder"
            title: "Files"
            focused: true

            WindowRow {
                id: row

                width: parent.width
                split: Metrics.space8 + Math.floor((width - 3 * Metrics.space8) / 2) + Metrics.space8

                TabStrip {
                    model: [
                        {
                            "text": "Projects",
                            "locked": true
                        },
                        {
                            "text": "Downloads"
                        }
                    ]
                }

                TabStrip {
                    active: false
                    model: [
                        {
                            "text": "Backup"
                        }
                    ]
                }

                tools: [
                    IconButton {
                        iconName: "search"
                        text: "Find files"
                    },
                    IconButton {
                        iconName: "commands"
                        text: "Commands"
                    }
                ]
            }

            Row {
                x: Metrics.space8
                y: row.height + Metrics.space8
                spacing: Metrics.space8

                Repeater {
                    model: 2

                    Rectangle {
                        required property int index

                        width: Math.floor((row.width - 3 * Metrics.space8) / 2)
                        height: 100
                        radius: Metrics.radiusCard
                        color: Theme.card
                        border.width: index === 0 ? Metrics.focusWidth : Metrics.lineWidth
                        border.color: index === 0 ? Theme.accent : Theme.line
                    }
                }
            }
        }
    }
}
