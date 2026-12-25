// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "Tiling"

        Stage {
            width: 900
            height: 520
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Scrolling: the strip is wider than the screen"

        Stage {
            width: 900
            height: 520
            onPicked: index => current = index
            current: 2
            selected: 2
            mode: "scrolling"
        }
    }

    Variant {
        name: "Snapping"

        Stage {
            width: 900
            height: 520
            onPicked: index => current = index
            current: 2
            mode: "snapping"
        }
    }

    Variant {
        name: "A window over the picture of a workspace goes to that workspace"

        Stage {
            width: 900
            height: 520
            moveTo: 1
        }
    }

    Variant {
        name: "Snapping: a window over a zone goes to that zone"

        Stage {
            width: 900
            height: 520
            mode: "snapping"
            zoneAt: 1
        }
    }

    Variant {
        name: "The user gives a workspace a name in the strip"

        Stage {
            width: 920
            height: 560
            renamingWorkspace: 0
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Shift-drop tabbing: dragging a window onto another adds it as a tab"

        Stage {
            width: 900
            height: 520
            mode: "scrolling"
            selected: 0
            tabTarget: 1
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Scrolling: a column with two tabs"

        Stage {
            width: 900
            height: 520
            mode: "scrolling"
            tabbedIndex: 0
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Scrolling: the red dot on the bar is a window out of view that needs the user"

        Stage {
            width: 900
            height: 520
            mode: "scrolling"
            current: 2
            attention: [4]
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Scrolling: the red dot on a tab is a window behind it that needs the user"

        Stage {
            width: 900
            height: 520
            mode: "scrolling"
            tabbedIndex: 0
            tabAttention: true
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Snapping: a press on an empty zone puts the selected window there"

        Stage {
            width: 900
            height: 520
            mode: "snapping"
            zones: [0, 1, -1, 2, -1, -1]
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Snapping: a window in no zone has a card"

        Stage {
            width: 900
            height: 520
            mode: "snapping"
            zones: [0, 1, -1, -1, -1, -1]
            loose: [2]
            onPicked: index => current = index
        }
    }

    Variant {
        name: "The context menu of a window moves it with no drag"

        Stage {
            width: 900
            height: 520
            mode: "snapping"
            zones: [0, 1, -1, 2, -1, -1]
            menuOpen: true
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Fixed workspaces: the compositor lets the user add one, and remove the one below the pointer"

        Stage {
            width: 900
            height: 520
            fixedWorkspaces: true
            pointerOn: 1
            onPicked: index => current = index
        }
    }

    Variant {
        name: "The compositor gives no list of its workspaces"

        Stage {
            width: 900
            height: 520
            workspaceList: false
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Placement off: each window has a card"

        Stage {
            width: 900
            height: 520
            mode: "off"
            onPicked: index => current = index
        }
    }
}
