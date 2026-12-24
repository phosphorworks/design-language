// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Placement
import Phosphor.Storybook.Shell

// The list of shortcuts that a key opens. It is the same sheet as in the shell. When the shell
// runs, the shell shows it. When no shell runs, the engine shows it.
//
// The list at the left gives the mode, so the sheet has no line that names the mode. It has no
// footer: Escape closes each surface. An action that has no key says so.
Story {
    Variant {
        name: "In the center of the screen, above the shade"

        ScreenScene {
            implicitHeight: 620
            shade: true

            ShortcutsSheet {
                anchors.centerIn: parent
                mode: "snapping"
            }
        }
    }

    Variant {
        name: "A search in all modes"

        ShortcutsSheet {
            query: "focus"
        }
    }
}
