// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The panes of one tab. The pane that takes the keys has the accent edge and the other panes are dim. A
// line is between two panes.
Story {
    Variant {
        name: "Two panes. The left pane takes the keys and has the accent edge."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            panes: "two"
        }
    }

    Variant {
        name: "Two panes at the right edge. Moving focus right hands off to Phosphor."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            panes: "two"
            pane: 1
            paneTitles: true
        }
    }

    Variant {
        name: "Three panes with their names. The pane that takes the keys has the accent edge, and so has its name."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 444
            focused: true
            panes: "three"
            pane: 1
            paneTitles: true
        }
    }
}
