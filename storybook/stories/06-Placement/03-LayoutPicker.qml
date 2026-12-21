// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Placement
import Phosphor.Storybook.Shell

// The picker that a shortcut opens. It is in the center of the screen and it takes the pointer.
// The keyboard stays with the window, and the arrow keys and Enter go to the picker.
Story {
    Variant {
        name: "The check mark is on the layout of the screen. The cursor of the arrow keys has the focus ring."

        ScreenScene {
            shade: true

            LayoutPicker {
                anchors.centerIn: parent
            }
        }
    }

    Variant {
        name: "The layout is locked: the user cannot take a different layout"

        LayoutPicker {
            locked: true
        }
    }

    Variant {
        name: "The screen has no layout"

        LayoutPicker {
            current: ""
            cursor: "columns"
        }
    }

    Variant {
        name: "Column templates of a scrolling screen"

        LayoutPicker {
            title: "Templates"
            current: "thirds"
            cursor: "half"
            columns: 2
            layouts: [
                {
                    "id": "thirds",
                    "name": "Thirds",
                    "axis": "horizontal",
                    "zones": [[0, 0, 1 / 3, 1], [1 / 3, 0, 1 / 3, 1], [2 / 3, 0, 1 / 3, 1]]
                },
                {
                    "id": "half",
                    "name": "Half and quarters",
                    "axis": "horizontal",
                    "zones": [[0, 0, 0.5, 1], [0.5, 0, 0.25, 1], [0.75, 0, 0.25, 1]]
                },
                {
                    "id": "reader",
                    "name": "Reader",
                    "axis": "horizontal",
                    "zones": [[0, 0, 0.2, 1], [0.2, 0, 0.6, 1], [0.8, 0, 0.2, 1]]
                }
            ]
        }
    }
}
