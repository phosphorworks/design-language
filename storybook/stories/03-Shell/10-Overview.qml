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
        // With nothing to play, the bar has no media chip.
        property bool hasMedia: true

        width: 1120
        height: 440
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
                mode = workspaces[index].mode ?? mode;
            }
        }

        BarStrip {
            readonly property var focused: overview.workspaces[overview.current].windows.find(window => window.focused === true) ?? null

            width: parent.width
            workspaces: overview.workspaces
            workspace: overview.current
            layoutMode: overview.mode
            app: focused?.app ?? ""
            appIcon: focused?.icon ?? ""
            hasMedia: screen.hasMedia
        }
    }

    Variant {
        name: "Tiling, the first workspace is current"

        Screen {}
    }

    Variant {
        name: "Scrolling"

        Screen {
            mode: "scrolling"
        }
    }

    Variant {
        name: "Snapping, a different workspace is current"

        Screen {
            current: 1
            mode: "snapping"
        }
    }

    Variant {
        name: "One workspace, 6 and 12 workspaces: one row that scrolls. Only a name of the user shows. With nothing playing, the bar has no media chip."

        Column {
            spacing: Metrics.gap

            Repeater {
                model: [1, 6, 12]

                Screen {
                    required property int modelData

                    workspaces: SamplePlacement.sample(modelData)
                    current: modelData === 12 ? 5 : 0
                    // Nothing runs on an empty workspace, so nothing plays.
                    hasMedia: modelData > 1
                }
            }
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
                            "focused": true
                        },
                        {
                            "icon": "code"
                        }
                    ]
                },
                {
                    "name": "Docs",
                    "mode": "tiling",
                    "windows": [
                        {
                            "icon": "globe"
                        },
                        {
                            "icon": "file"
                        }
                    ]
                },
                {
                    "name": "Media",
                    "mode": "snapping",
                    "windows": [
                        {
                            "icon": "music"
                        }
                    ]
                }
            ]
        }
    }

    Variant {
        name: "Overview drag and drop moves a window card to another workspace"

        Screen {
            current: 0
            draggingWindow: "Terminal"
            dropTarget: 1
        }
    }

    Variant {
        name: "Shift-drop tabbing adds a dragged window as a tab"

        Screen {
            current: 0
            draggingWindow: "Notes"
            draggingAsTab: true
            dropTarget: 1
        }
    }

    Variant {
        name: "The user gives the workspace a name"

        Screen {
            current: 0
            renamingWorkspace: 0
        }
    }

    Variant {
        name: "Placement is off: the windows float, and the workspace has no action"

        Screen {
            mode: "off"
        }
    }
}
