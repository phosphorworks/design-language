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
            current: 3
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
            current: 3
            mode: "snapping"
        }
    }

    Variant {
        name: "A window over the picture of a workspace goes to that workspace"

        Stage {
            moveTo: 1
        }
    }

    Variant {
        name: "Snapping: a window over a zone goes to that zone"

        Stage {
            mode: "snapping"
            zoneAt: 1
        }
    }

    Variant {
        name: "Workspace controls: add, remove and inline rename in the filmstrip"

        Stage {
            width: 920
            height: 560
            showWorkspaceControls: true
            hoverWorkspace: 1
            renamingWorkspace: 0
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Shift-drop tabbing: dragging a window onto another adds it as a tab"

        Stage {
            width: 920
            height: 580
            selected: 0
            tabTarget: 1
            showMapCards: true
            onPicked: index => current = index
        }
    }

    Variant {
        name: "Window map cards with a tabbed window group"

        Stage {
            width: 920
            height: 580
            tabbedIndex: 0
            showWorkspaceControls: true
            showMapCards: true
            onPicked: index => current = index
        }
    }
}
