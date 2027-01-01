// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The list of a parameter whose values have names, in the dialog "Effect parameters" of Afterglow. The open list is a
// popup in the window, so this story has only one variant, at the top.
Story {
    Variant {
        name: "The open list of the style of the tab effect"

        TerminalEffectDialog {
            variant: "list"
        }
    }
}
