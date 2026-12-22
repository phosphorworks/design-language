// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The dock: the apps on a surface of their own. It has the same apps and the same states as the
// row of apps in the bar, with larger icons. The user selects the bar, the dock or the two.
Story {
    id: story

    readonly property var apps: [
        {
            "sample": "terminal",
            "icon": "terminal",
            "name": "Afterglow",
            "running": true,
            "focused": true,
            "windows": 2,
            "titles": ["shell-design", "build"]
        },
        {
            "sample": "browser",
            "icon": "globe",
            "name": "Firefox",
            "running": true,
            "windows": 3,
            "titles": ["Phosphor design language", "Qt Quick", "Mail"]
        },
        {
            "sample": "files",
            "icon": "folder",
            "name": "Files",
            "running": false
        },
        {
            "sample": "chat",
            "icon": "chat",
            "name": "Messages",
            "running": true,
            "attention": true
        },
        {
            "sample": "music",
            "icon": "music",
            "name": "Music",
            "running": false
        },
        {
            "sample": "editor",
            "icon": "edit",
            "name": "Kate",
            "running": true,
            "titles": ["Shell.qml"]
        }
    ]

    // The dock has three groups: the pinned apps, the other apps that run, and the places.
    readonly property var dock: apps.slice(0, 5).concat([
        {
            "separator": true
        },
        apps[5],
        {
            "separator": true
        },
        {
            "name": "Downloads",
            "iconName": "download"
        },
        {
            "name": "Trash",
            "iconName": "trash"
        }
    ])

    Component {
        id: sampleArt

        // A place has a line icon of the set, and an app has an icon with its own colors.
        Item {
            AppIconSample {
                anchors.fill: parent
                visible: parent.parent.app && parent.parent.app.sample !== undefined
                kind: parent.parent.app ? parent.parent.app.sample ?? "browser" : "browser"
                size: parent.width
            }

            Icon {
                anchors.centerIn: parent
                visible: parent.parent.app && parent.parent.app.sample === undefined
                name: parent.parent.app ? parent.parent.app.iconName ?? "" : ""
                size: parent.width * 0.7
                color: Theme.muted
            }
        }
    }

    Variant {
        name: "Three groups with a line between them: the pinned apps, the other apps that run, the places"

        Dock {
            width: 760
            model: story.dock
            art: sampleArt
        }
    }

    Variant {
        name: "The icons near the pointer are larger, and the app below the pointer shows its name"

        Dock {
            width: 760
            height: 150
            model: story.dock
            art: sampleArt
            pointer: 200
        }
    }

    Variant {
        name: "With no larger icons, for a user who turned them off"

        Dock {
            width: 760
            height: 130
            model: story.dock
            art: sampleArt
            magnify: 1
            pointer: 200
        }
    }

    Variant {
        name: "The states of an app: starts, has a task, has new items, needs the user"

        Dock {
            width: 560
            magnify: 1
            art: sampleArt
            model: [Object.assign({}, story.apps[2], {
                    "launching": true
                }), Object.assign({}, story.apps[1], {
                    "progress": 0.6
                }), Object.assign({}, story.apps[3], {
                    "attention": false,
                    "count": 4
                }), Object.assign({}, story.apps[4], {
                    "running": true,
                    "attention": true
                })]
        }
    }

    Variant {
        name: "The windows of an app open above its icon, as one shape with the dock"

        Dock {
            width: 760
            height: 310
            model: story.dock
            art: sampleArt
            open: 1
            contentWidth: windows.width
            contentHeight: windows.height

            AppWindowsPanel {
                id: windows

                app: story.apps[1]
                showCloseIndex: 1
            }
        }
    }

    Variant {
        name: "More apps than the dock holds: one button for the others"

        Dock {
            width: 340
            model: story.dock
            art: sampleArt
        }
    }

    Variant {
        name: "Dock overflow button opens the overflow drawer as one shape with the dock"

        Dock {
            id: overflowDock

            width: 440
            height: 340
            model: story.dock
            art: sampleArt
            moreOpen: true
            contentWidth: dockOverflow.width
            contentHeight: dockOverflow.height

            AppOverflowPanel {
                id: dockOverflow

                apps: overflowDock.strip.hidden.length > 0 ? overflowDock.strip.hidden : story.apps.slice(3)
                showActions: true
            }
        }
    }

    Variant {
        name: "The bar and the dock on one screen. The bar then has no row of apps."

        Rectangle {
            width: 900
            height: 480
            radius: Metrics.radiusControl
            color: Theme.desktop
            border.width: Metrics.lineWidth
            border.color: Theme.line

            BarStrip {
                width: parent.width
                app: "Afterglow"
            }

            Dock {
                anchors.bottom: parent.bottom
                width: parent.width
                model: story.dock
                art: sampleArt
            }
        }
    }

    Variant {
        name: "At the left edge: the apps are a column, and the windows open at the right"

        Dock {
            edge: "left"
            width: 600
            height: 560
            model: story.dock
            art: sampleArt
            open: 6
            contentWidth: sideWindows.width
            contentHeight: sideWindows.height

            AppWindowsPanel {
                id: sideWindows

                app: story.apps[5]
            }
        }
    }

    Variant {
        name: "At the right edge, with the pointer on an app"

        Dock {
            edge: "right"
            width: 220
            height: 600
            model: story.dock
            art: sampleArt
            pointer: 150
        }
    }

    Variant {
        name: "A dock that hides: a window covers its place, and the dock is past the edge"

        Rectangle {
            width: 560
            height: 300
            radius: Metrics.radiusControl
            color: Theme.desktop
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true

            WindowFrame {
                x: Metrics.space8
                y: Metrics.space8
                width: parent.width - 2 * Metrics.space8
                height: parent.height - 2 * Metrics.space8
                icon: "globe"
                title: "Firefox"
                focused: true
            }

            Dock {
                anchors.bottom: parent.bottom
                width: parent.width
                model: story.apps
                art: sampleArt
                hidden: true
            }
        }
    }

    Variant {
        name: "The pointer is at the edge: the dock comes back, above the window"

        Rectangle {
            width: 560
            height: 300
            radius: Metrics.radiusControl
            color: Theme.desktop
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true

            WindowFrame {
                x: Metrics.space8
                y: Metrics.space8
                width: parent.width - 2 * Metrics.space8
                height: parent.height - 2 * Metrics.space8
                icon: "globe"
                title: "Firefox"
                focused: true
            }

            Dock {
                anchors.bottom: parent.bottom
                width: parent.width
                model: story.apps
                art: sampleArt
            }
        }
    }

    Variant {
        name: "Each mark is a setting. This dock has each of them off: it shows only the icons."

        Dock {
            width: 760
            height: 130
            model: story.dock.map(app => app.name === "Messages" ? Object.assign({}, app, {
                    "count": 4
                }) : app)
            art: sampleArt
            names: false
            indicators: false
            focusPill: false
            badges: false
            counts: false
            lively: false
            lines: false
            magnify: 1
            pointer: 200
        }
    }

    Variant {
        name: "The same dock with each setting on"

        Dock {
            width: 760
            height: 150
            model: story.dock.map(app => app.name === "Messages" ? Object.assign({}, app, {
                    "count": 4
                }) : app)
            art: sampleArt
            pointer: 200
        }
    }
}
