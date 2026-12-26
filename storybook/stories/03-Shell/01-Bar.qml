// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The bar in the states that the desktop scene does not show. The bar is at the bottom edge. It
// has a chip for the app that has the focus. It is not wide. It has more widgets than it holds.
Story {
    id: story

    // Windows that float, each with its position as a part of the screen. The first one has the focus.
    readonly property var _floating: [
        {
            "title": "Calculator",
            "focused": true,
            "x": 0.04,
            "y": 0.06,
            "w": 0.3,
            "h": 0.55
        },
        {
            "title": "Files",
            "x": 0.15,
            "y": 0.24,
            "w": 0.32,
            "h": 0.55
        },
        {
            "title": "Settings",
            "x": 0.62,
            "y": 0.34,
            "w": 0.3,
            "h": 0.5
        }
    ]

    // A workspace with `tiles` windows in the layout and `floats` windows over them.
    function _workspace(tiles: int, floats: int): var {
        return [
            {
                "name": "",
                "windows": SamplePlacement.focusAt(SamplePlacement.workspaces[0].windows, -1).slice(0, tiles).concat(_floating.slice(0, floats).map(window => Object.assign({
                        "floating": true
                    }, window)))
            },
            {
                "name": "",
                "windows": []
            }
        ];
    }

    Variant {
        name: "At the bottom edge: a panel opens above the bar"

        BarStrip {
            edge: "bottom"
            panel: true
        }
    }

    Variant {
        name: "At the top edge, for the same panel"

        BarStrip {
            panel: true
        }
    }

    Variant {
        name: "The app that has the focus has a chip with its icon and its name"

        BarStrip {
            app: "Afterglow"
        }
    }

    Variant {
        name: "A bar that is not wide hides the name of the app, and widgets go into one chip"

        BarStrip {
            implicitWidth: 750
            app: "Afterglow"
        }
    }

    Variant {
        name: "More widgets than the bar holds: the ones that do not fit go into one chip"

        BarStrip {
            implicitWidth: 560
            hidden: ["media", "tray", "numbers"]
        }
    }

    Variant {
        name: "The chip opens the widgets that do not fit, each with its name"

        BarStrip {
            implicitWidth: 560
            implicitHeight: 260
            hidden: ["media", "tray", "numbers"]
            panel: true
        }
    }

    Variant {
        name: "One workspace, 6 and 12 workspaces: one row of dots, and the last workspace is empty"

        Column {
            spacing: Metrics.gap

            Repeater {
                model: [1, 6, 12]

                BarStrip {
                    required property int modelData

                    implicitWidth: 1120
                    workspaces: SamplePlacement.sample(modelData)
                    app: modelData > 1 ? "Afterglow" : ""
                    // Nothing runs on an empty workspace, so nothing plays.
                    hasMedia: modelData > 1
                }
            }
        }
    }

    Variant {
        name: "The media chip has the cover and small bars of the sound. The bars are low while the track is paused."

        Column {
            spacing: Metrics.gap

            BarStrip {
                implicitWidth: 1120
            }

            BarStrip {
                implicitWidth: 1120
                playing: false
            }
        }
    }

    Variant {
        name: "With less space, the small bars go away first, and then the media chip goes behind the overflow chip"

        Column {
            spacing: Metrics.gap

            BarStrip {
                implicitWidth: 860
            }

            BarStrip {
                implicitWidth: 720
            }
        }
    }

    Variant {
        name: "Nothing plays: the bar has no media chip"

        BarStrip {
            implicitWidth: 1120
            hasMedia: false
        }
    }

    Variant {
        name: "12 workspaces in a bar that is not wide: the clock moves, and the space between the parts stays"

        BarStrip {
            workspaces: SamplePlacement.sample(12)
            app: "Afterglow"
        }
    }

    Variant {
        name: "Live Phosphor indicators: active tags, tab groups and portals. The layout chip is a picture."

        BarStrip {
            implicitWidth: 1080
            layoutMode: "scrolling"
            tags: ["#code", "#review"]
            tabGroups: 2
            portals: 1
        }
    }

    Variant {
        name: "The window map with 1, 2 and 3 windows that float over the layout. A dot shows that a window wants attention."

        Column {
            spacing: Metrics.gap

            Repeater {
                model: [1, 2, 3]

                BarStrip {
                    required property int modelData

                    workspaces: story._workspace(3, modelData)
                    layoutAlert: modelData === 3
                }
            }
        }
    }

    Variant {
        name: "The window map when each window floats: the windows are inside the outline of the screen"

        Column {
            spacing: Metrics.gap

            Repeater {
                model: [1, 2, 3]

                BarStrip {
                    required property int modelData

                    layoutMode: "off"
                    workspaces: story._workspace(0, modelData)
                    layoutAlert: modelData === 3
                }
            }
        }
    }

    Variant {
        name: "At the left edge: the controls are in a column, and a panel opens at the right of the bar"

        SideBar {
            panel: true
            apps: [
                {
                    "name": "Afterglow",
                    "iconName": "terminal",
                    "running": true,
                    "focused": true
                },
                {
                    "name": "Firefox",
                    "iconName": "globe",
                    "running": true,
                    "windows": 3
                },
                {
                    "name": "Files",
                    "iconName": "folder"
                }
            ]
        }
    }

    Variant {
        name: "At the right edge: the panel opens at the left of the bar"

        SideBar {
            edge: "right"
            panel: true
        }
    }

    Variant {
        name: "A bar at the side with no panel"

        SideBar {
            implicitHeight: 420
        }
    }
}
