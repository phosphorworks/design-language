// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The apps in the bar: the apps that the user pinned and the apps that run, in one row of icons.
// The row is a widget of the bar. The shell has no dock, because a dock is a second surface. A
// user who wants a dock puts the bar at the bottom edge and the apps in its center.
Story {
    id: story

    readonly property var apps: [
        {
            "icon": "terminal",
            "sample": "terminal",
            "name": "Afterglow",
            "running": true,
            "focused": true,
            "windows": 2,
            "titles": ["shell-design", "build"]
        },
        {
            "icon": "globe",
            "sample": "browser",
            "name": "Firefox",
            "running": true,
            "windows": 3,
            "titles": ["Phosphor design language", "Qt Quick", "Mail"]
        },
        {
            "icon": "folder",
            "sample": "files",
            "name": "Files",
            "running": false
        },
        {
            "icon": "chat",
            "sample": "chat",
            "name": "Messages",
            "running": true,
            "attention": true
        },
        {
            "icon": "music",
            "sample": "music",
            "name": "Music",
            "running": false
        },
        {
            "icon": "edit",
            "sample": "editor",
            "name": "Kate",
            "running": true,
            "pinned": false,
            "titles": ["Shell.qml"]
        }
    ]

    Variant {
        name: "The icons of apps have their own colors, and the bar does not tint them"

        Row {
            spacing: Metrics.gap

            Repeater {
                model: ["terminal", "browser", "files", "chat", "music", "editor"]

                AppIconSample {
                    required property string modelData

                    kind: modelData
                    size: 40
                }
            }
        }
    }

    Variant {
        name: "An icon with no dot is pinned. A dot runs. The pill has the focus. The badge needs the user."

        BarStrip {
            apps: story.apps
        }
    }

    Variant {
        name: "An app with more than one window opens its windows and its actions from its icon"

        BarStrip {
            apps: story.apps
            appOpen: "Firefox"
        }
    }

    Variant {
        name: "An app that is not pinned has Pin in the place of Unpin"

        BarStrip {
            apps: story.apps
            appOpen: "Kate"
        }
    }

    Variant {
        name: "As a dock: the bar at the bottom edge, with the apps in its center"

        BarStrip {
            edge: "bottom"
            appsCenter: true
            apps: story.apps
            appOpen: "Afterglow"
        }
    }

    Variant {
        name: "The same bar at the top edge, with the apps in its center"

        BarStrip {
            appsCenter: true
            apps: story.apps
        }
    }

    Variant {
        name: "Apps with no icon of their own: the line icons, in the color of the interface"

        BarStrip {
            apps: story.apps.map(app => Object.assign({}, app, {
                    "sample": undefined
                }))
        }
    }

    Variant {
        name: "More apps than the row holds: the last ones go behind one button. The app with the focus always shows."

        BarStrip {
            appsWidth: 130
            apps: story.apps.map((app, index) => Object.assign({}, app, {
                    "focused": index === 4,
                    "running": app.running || index === 4
                }))
        }
    }

    Variant {
        name: "The button opens the apps that do not fit, with the same states"

        BarStrip {
            appsWidth: 130
            appsMore: true
            apps: story.apps
        }
    }

    Variant {
        name: "A setting: the row shows the name of the app below the pointer"

        BarStrip {
            apps: story.apps
            appNames: true
            appsPointer: 92
        }
    }

    Variant {
        name: "A setting: no dot for an app that runs. The pill and the badge stay."

        BarStrip {
            apps: story.apps
            appDots: false
        }
    }

    Variant {
        name: "A setting: no pill for the app with the focus. Its dot keeps the accent color."

        BarStrip {
            apps: story.apps
            appFocusPill: false
        }
    }

    Variant {
        name: "A setting: no badge for an app that needs the user"

        BarStrip {
            apps: story.apps
            appBadges: false
        }
    }

    Variant {
        name: "App overflow drawer with search, pin and close actions"

        PanelFrame {
            AppOverflowPanel {
                apps: story.apps
                searchable: true
                showActions: true
            }
        }
    }

    Variant {
        name: "App overflow drawer with a filtered query and an empty match"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                AppOverflowPanel {
                    apps: story.apps
                    searchable: true
                    showActions: true
                    query: "fire"
                }
            }

            PanelFrame {
                AppOverflowPanel {
                    apps: story.apps
                    searchable: true
                    query: "calculator"
                }
            }
        }
    }

    Variant {
        name: "App windows panel: close button on hover and an unlaunched pinned app"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                AppWindowsPanel {
                    app: story.apps[1]
                    showCloseIndex: 1
                }
            }

            PanelFrame {
                AppWindowsPanel {
                    app: story.apps[2]
                }
            }
        }
    }

    Variant {
        name: "Bar with the add workspace button next to the workspace strip"

        BarStrip {
            apps: story.apps
            showWorkspaceAdd: true
        }
    }
}
