// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The panel that the layout chip of the bar opens. The overview fills the screen. This
// panel is for one quick step: go to a window, or change the placement.
Story {
    id: story

    // The workspaces with a change to some windows of one workspace: `changes` has the position of a
    // window as its key.
    function changed(workspace: int, changes: var): var {
        return SamplePlacement.workspaces.map((entry, at) => at !== workspace ? entry : Object.assign({}, entry, {
                "windows": entry.windows.map((window, index) => Object.assign({}, window, changes[index]))
            }));
    }

    Variant {
        name: "Tiling: the selected window has the edge of the focused window"

        PanelFrame {
            MapPanel {}
        }
    }

    Variant {
        name: "The cursor of the arrow keys"

        PanelFrame {
            MapPanel {
                selected: 1
                cursor: true
            }
        }
    }

    Variant {
        name: "Snapping: an empty zone takes the selected window"

        PanelFrame {
            MapPanel {
                mode: "snapping"
                emptyZones: 3
            }
        }
    }

    Variant {
        name: "Scrolling: the strip is wider than the panel"

        PanelFrame {
            MapPanel {
                mode: "scrolling"
                current: 2
            }
        }
    }

    Variant {
        name: "The layouts and the actions of the mode"

        PanelFrame {
            MapPanel {
                mode: "snapping"
                page: "menu"
            }
        }
    }

    Variant {
        name: "Placement off: the windows have no zones, and no mode is on"

        PanelFrame {
            MapPanel {
                mode: "off"
            }
        }
    }

    Variant {
        name: "The user chose a mode that is off for the whole screen: the reason is below the choice"

        PanelFrame {
            MapPanel {
                mode: "snapping"
                refusal: "Tiling is off for this screen"
            }
        }
    }

    Variant {
        name: "Each reason why the workspace does not get a mode"

        Column {
            spacing: Metrics.gap

            Repeater {
                model: ["Tiling is off in the settings", "Tiling is off for this screen", "Tiling is off for this activity", "A rule sets the mode", "No layout for this mode", "Could not save the mode"]

                InlineMessage {
                    required property string modelData

                    width: 320
                    kind: "error"
                    text: modelData
                    dismissable: true
                }
            }
        }
    }

    Variant {
        name: "A workspace with no window"

        PanelFrame {
            MapPanel {
                current: 3
            }
        }
    }

    Variant {
        name: "The red dot: a window that needs the user, here in the current workspace"

        PanelFrame {
            MapPanel {
                workspaces: story.changed(0, {
                    "1": {
                        "urgent": true
                    }
                })
            }
        }
    }

    Variant {
        name: "The red dot on a workspace: a window there needs the user"

        PanelFrame {
            MapPanel {
                workspaces: story.changed(1, {
                    "1": {
                        "urgent": true
                    }
                })
            }
        }
    }

    Variant {
        name: "The red dot of a tab group: Files is a tab behind Music, and it needs the user"

        PanelFrame {
            MapPanel {
                mode: "scrolling"
                current: 2
                workspaces: story.changed(2, {
                    "1": {
                        "tabOf": 0,
                        "urgent": true
                    }
                })
            }
        }
    }

    Variant {
        name: "The third window is minimized: it has no place in the map, and its row has the minimize icon"

        PanelFrame {
            MapPanel {
                workspaces: story.changed(0, {
                    "2": {
                        "minimized": true
                    }
                })
            }
        }
    }

    Variant {
        name: "Each window is minimized"

        PanelFrame {
            MapPanel {
                workspaces: story.changed(1, {
                    "0": {
                        "minimized": true
                    },
                    "1": {
                        "minimized": true
                    }
                })
                current: 1
            }
        }
    }

    Variant {
        name: "Windows off the screen: the arrow shows their side, and one of them needs the user"

        PanelFrame {
            MapPanel {
                mode: "scrolling"
                current: 2
                screenAt: 0.84
                selected: 2
                workspaces: story.changed(2, {
                    "5": {
                        "urgent": true
                    }
                })
            }
        }
    }

    Variant {
        name: "The user moved the strip: the frame is the screen, and the windows outside it are dim"

        PanelFrame {
            MapPanel {
                mode: "scrolling"
                current: 2
                selected: 3
            }
        }
    }

    Variant {
        name: "A strip that goes down the screen: the arrows show up and down"

        PanelFrame {
            MapPanel {
                mode: "scrolling"
                vertical: true
                current: 2
                screenAt: 0.84
                selected: 2
            }
        }
    }

    Variant {
        name: "Windows with no live picture show the icon of their app"

        PanelFrame {
            MapPanel {
                workspaces: story.changed(0, {
                    "0": {
                        "picture": false
                    },
                    "2": {
                        "picture": false
                    }
                })
            }
        }
    }

    Variant {
        name: "Drag to a zone: the zones show their numbers, and the target has the accent color"

        PanelFrame {
            MapPanel {
                mode: "snapping"
                emptyZones: 3
                dragged: 0
                dropAt: 4
            }
        }
    }

    Variant {
        name: "Drag to the place of another window: the two windows change places"

        PanelFrame {
            MapPanel {
                dragged: 0
                dropAt: 2
            }
        }
    }

    Variant {
        name: "Drag with Shift to a column: the window becomes a tab"

        PanelFrame {
            MapPanel {
                mode: "scrolling"
                current: 2
                dragged: 0
                dropAt: 1
                dropAsTab: true
            }
        }
    }

    Variant {
        name: "Drag to a workspace"

        PanelFrame {
            MapPanel {
                dragged: 0
                dropWorkspace: 1
            }
        }
    }

    Variant {
        name: "A new name for the workspace: Enter saves it, and Escape keeps the old one"

        PanelFrame {
            MapPanel {
                renaming: true
            }
        }
    }

    Variant {
        name: "The compositor has not answered: the spinner comes after 300 ms, and the field is read-only"

        PanelFrame {
            MapPanel {
                renaming: true
                renameWaits: true
                renamedText: "Reviews"
            }
        }
    }

    Variant {
        name: "The compositor refuses the name: the text stays, and the reason is below the workspaces"

        PanelFrame {
            MapPanel {
                renaming: true
                renamedText: "7"
                renameFault: "A name cannot be only a number."
            }
        }
    }

    Variant {
        name: "Placement off: the page has no layouts and no actions"

        PanelFrame {
            MapPanel {
                mode: "off"
                page: "menu"
            }
        }
    }

    Variant {
        name: "Snapping with no layouts: the actions stay"

        PanelFrame {
            MapPanel {
                mode: "snapping"
                page: "menu"
                layoutNames: []
            }
        }
    }

    Variant {
        name: "12 windows: the list scrolls, and its bar is in the margin"

        PanelFrame {
            MapPanel {
                selected: 1
                workspaces: [Object.assign({}, SamplePlacement.workspaces[0], {
                        "windows": SamplePlacement.workspaces[2].windows.concat(SamplePlacement.workspaces[2].windows)
                    })].concat(SamplePlacement.workspaces.slice(1))
                mode: "snapping"
            }
        }
    }

    Variant {
        name: "12 layouts: the list scrolls, and the actions stay"

        PanelFrame {
            MapPanel {
                mode: "snapping"
                page: "menu"
                layoutNames: ["Main and stack", "Columns", "Grid", "Rows", "Wide center", "Focus", "Two by two", "Priority", "Side by side", "Reading", "Review", "Stream"]
            }
        }
    }
}
