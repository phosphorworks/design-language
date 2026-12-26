// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The overview covers the full screen below the bar. Each picture here is one screen.
Story {
    component Screen: Rectangle {
        id: screen

        property alias workspaces: overview.workspaces
        property alias current: overview.current
        property alias mode: overview.mode
        property alias project: overview.project
        property alias activeTags: overview.activeTags
        property alias draggingWindow: overview.draggingWindow
        property alias draggingAsTab: overview.draggingAsTab
        property alias dropTarget: overview.dropTarget
        property alias renamingWorkspace: overview.renamingWorkspace
        property alias selected: overview.selected
        property alias zoneAt: overview.zoneAt
        property alias menuOpen: overview.menuOpen
        property alias refusal: overview.refusal
        // With nothing to play, the bar has no media chip.
        property bool hasMedia: true

        width: 1280
        height: 720
        radius: Metrics.radiusControl
        color: Theme.desktop
        border.width: Metrics.lineWidth
        border.color: Theme.line
        clip: true

        OverviewScreen {
            id: overview

            anchors.fill: parent
            onPicked: index => {
                current = index;
                mode = modeOf(index);
            }
        }

        BarStrip {
            readonly property var focused: overview.workspaces[overview.current].windows[overview.selected] ?? null

            width: parent.width
            workspaces: overview.workspaces
            workspace: overview.current
            layoutMode: overview.mode
            app: focused?.app ?? ""
            appIcon: focused?.icon ?? ""
            hasMedia: screen.hasMedia
        }
    }

    // Three zones in use of four, and windows in no zone.
    readonly property var snapped: [
        {
            "name": "Develop",
            "mode": "snapping",
            "zones": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.25, 0.5], [0.75, 0.5, 0.25, 0.5]],
            "windows": [
                {
                    "icon": "edit",
                    "title": "Shell.qml",
                    "app": "Kate",
                    "focused": true,
                    "zone": 0
                },
                {
                    "icon": "globe",
                    "title": "Firefox",
                    "zone": 1
                },
                {
                    "icon": "music",
                    "title": "Halcyon",
                    "app": "Music"
                },
                {
                    "icon": "folder",
                    "title": "Documents",
                    "app": "Files"
                },
                {
                    "icon": "chat",
                    "title": "Design review",
                    "app": "Messages",
                    "urgent": true
                }
            ]
        }
    ].concat(SamplePlacement.workspaces.slice(1))

    // More cards than the row shows. The last one wants attention, so the arrow has the dot.
    readonly property var crowded: snapped.map((workspace, at) => at > 0 ? workspace : Object.assign({}, workspace, {
            "windows": workspace.windows.slice(0, 4).concat([
                {
                    "icon": "terminal",
                    "title": "Afterglow"
                },
                {
                    "icon": "tune",
                    "title": "Sound",
                    "app": "Settings"
                }
            ], workspace.windows.slice(4))
        }))

    // Two workspaces with windows in no zone only. The second one has more windows than fit in a row.
    readonly property var loose: snapped.map((workspace, at) => at !== 1 && at !== 2 ? workspace : {
            "name": workspace.name,
            "mode": "snapping",
            "zones": snapped[0].zones,
            "windows": SamplePlacement.workspaces[2].windows.concat(at === 1 ? [] : SamplePlacement.workspaces[0].windows)
        })

    // A strip with a tab that wants attention, and a window off the screen that does.
    readonly property var strip: [
        {
            "name": "Develop",
            "mode": "scrolling",
            "windows": [
                {
                    "icon": "edit",
                    "title": "Shell.qml",
                    "app": "Kate",
                    "focused": true
                },
                {
                    "icon": "globe",
                    "title": "Firefox",
                    "tabs": [
                        {
                            "title": "Notes.md",
                            "urgent": true
                        }
                    ]
                },
                {
                    "icon": "terminal",
                    "title": "Afterglow"
                },
                {
                    "icon": "chat",
                    "title": "Messages",
                    "urgent": true
                }
            ]
        }
    ].concat(asking(1))

    // The other workspaces, with a window that wants attention on the workspace at `index`.
    function asking(index: int): var {
        return SamplePlacement.workspaces.map((workspace, at) => at !== index ? workspace : Object.assign({}, workspace, {
                "windows": workspace.windows.map((window, first) => Object.assign({}, window, {
                        "urgent": first === 0
                    }))
            })).slice(1);
    }

    // Ten workspaces. A window on the first one wants attention.
    function many(): var {
        const all = SamplePlacement.sample(10);
        all[0] = Object.assign({}, all[0], {
            "windows": all[0].windows.map((window, first) => Object.assign({}, window, {
                    "urgent": first === 0
                }))
        });
        return all;
    }

    Variant {
        name: "Tiling: the selected workspace is large, and all workspaces are in the column beside it"

        Screen {}
    }

    Variant {
        name: "Scrolling: the red dots are a window on another workspace, a window behind a tab, and a window off the screen"

        Screen {
            mode: "scrolling"
            workspaces: strip
        }
    }

    Variant {
        name: "Snapping: the numbers of the empty zones, and a card for each window in no zone"

        Screen {
            mode: "snapping"
            workspaces: snapped
        }
    }

    Variant {
        name: "More cards than fit, with a card selected: the arrow beside the cards has the dot of a card out of view"

        Screen {
            mode: "snapping"
            workspaces: crowded
            selected: 3
        }
    }

    Variant {
        name: "The menu moves a window to a workspace or to a zone"

        Screen {
            mode: "snapping"
            workspaces: snapped
            menuOpen: true
        }
    }

    Variant {
        name: "One workspace"

        Screen {
            workspaces: SamplePlacement.sample(1)
            // Nothing runs on an empty workspace, so nothing plays.
            hasMedia: false
        }
    }

    Variant {
        name: "The windows of two workspaces are in no zone: each one shows their icons in a row, and a number for the rest"

        Screen {
            mode: "snapping"
            workspaces: loose
        }
    }

    Variant {
        name: "Ten workspaces: the column scrolls, and the dot on its bar is a workspace out of view"

        Screen {
            workspaces: many()
            current: 4
        }
    }

    Variant {
        name: "Placement is off: the windows float, and the workspace has no action"

        Screen {
            mode: "off"
        }
    }

    Variant {
        name: "The user chose a mode that is off for the whole screen: the reason is beside the choice"

        Screen {
            mode: "snapping"
            workspaces: snapped
            refusal: "Tiling is off for this screen"
        }
    }

    Variant {
        name: "Each workspace has its own placement, with a project and active tags"

        Screen {
            mode: "scrolling"
            project: "phosphor"
            activeTags: ["#code", "#review"]
            workspaces: [
                {
                    "name": "Code",
                    "mode": "scrolling",
                    "windows": [
                        {
                            "icon": "terminal",
                            "title": "Afterglow",
                            "focused": true
                        },
                        {
                            "icon": "code",
                            "title": "Shell.qml"
                        }
                    ]
                },
                {
                    "name": "Docs",
                    "mode": "tiling",
                    "windows": [
                        {
                            "icon": "globe",
                            "title": "Firefox"
                        },
                        {
                            "icon": "file",
                            "title": "Notes.md"
                        }
                    ]
                },
                {
                    "name": "Media",
                    "mode": "snapping",
                    "windows": [
                        {
                            "icon": "music",
                            "title": "Music"
                        }
                    ]
                }
            ]
        }
    }

    Variant {
        name: "The user moves a window to another workspace"

        Screen {
            draggingWindow: "Afterglow"
            dropTarget: 1
        }
    }

    Variant {
        name: "The user moves a window to a zone"

        Screen {
            mode: "snapping"
            workspaces: snapped
            draggingWindow: "Documents"
            zoneAt: 2
        }
    }

    Variant {
        name: "With Shift, the window becomes a tab"

        Screen {
            draggingWindow: "Notes"
            draggingAsTab: true
            dropTarget: 1
        }
    }

    Variant {
        name: "The user gives the workspace a name"

        Screen {
            renamingWorkspace: 0
        }
    }

    Variant {
        name: "An upright monitor: the workspaces are a row below the large one"

        Screen {
            width: 720
            height: 1280
        }
    }

    Variant {
        name: "An upright monitor: fewer icons fit in a small workspace"

        Screen {
            width: 720
            height: 1280
            workspaces: loose
            // The empty workspace is the large one, so its row of cards has no arrow.
            current: 3
        }
    }

    Variant {
        name: "A wide monitor"

        Screen {
            width: 1720
            height: 720
        }
    }
}
