// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The panel that the layout chip of the bar opens. The stage and the overview fill the screen. This
// panel is for one quick step: go to a window, or change the placement.
Story {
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
        name: "A workspace with no window"

        PanelFrame {
            MapPanel {
                current: 3
            }
        }
    }
}
