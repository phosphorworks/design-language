// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "Tiling, the first workspace is current"

        PanelFrame {
            OverviewPanel {
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "Scrolling"

        PanelFrame {
            OverviewPanel {
                mode: "scrolling"
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "Snapping, a different workspace is current"

        PanelFrame {
            OverviewPanel {
                current: 1
                mode: "snapping"
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "Workspaces with no names"

        PanelFrame {
            OverviewPanel {
                workspaces: [
                    {
                        "name": "",
                        "windows": [
                            {
                                "icon": "globe",
                                "focused": true
                            }
                        ]
                    },
                    {
                        "name": "",
                        "windows": []
                    }
                ]
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "The actions of a mode are next to the mode. Snapping has two."

        PanelFrame {
            OverviewPanel {
                mode: "snapping"
            }
        }
    }

    Variant {
        name: "Mixed per-workspace layout modes with project session and active tags"

        PanelFrame {
            OverviewPanel {
                mode: "scrolling"
                project: "phosphor"
                activeTags: ["#code", "#review"]
                showWorkspaceModes: true
                workspaces: [
                    {
                        "name": "Code",
                        "mode": "scrolling",
                        "modeLabel": "Scrolling",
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
                        "modeLabel": "Tiling",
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
                        "modeLabel": "Snapping",
                        "windows": [
                            {
                                "icon": "music"
                            }
                        ]
                    }
                ]
                onPicked: index => {
                    current = index;
                    if (workspaces[index] && workspaces[index].mode)
                        mode = workspaces[index].mode;
                }
            }
        }
    }

    Variant {
        name: "Overview drag and drop moves a window card to another workspace"

        PanelFrame {
            OverviewPanel {
                current: 0
                draggingWindow: "Terminal"
                dropTarget: 1
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "Shift-drop tabbing adds a dragged window as a tab"

        PanelFrame {
            OverviewPanel {
                current: 0
                draggingWindow: "Notes"
                draggingAsTab: true
                dropTarget: 1
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "Workspace management: add, remove and inline rename"

        PanelFrame {
            OverviewPanel {
                current: 0
                showWorkspaceControls: true
                hoverWorkspace: 1
                renamingWorkspace: 0
                onPicked: index => current = index
            }
        }
    }

    Variant {
        name: "Placement is off: the workspace has no action"

        PanelFrame {
            OverviewPanel {
                mode: "off"
            }
        }
    }
}
