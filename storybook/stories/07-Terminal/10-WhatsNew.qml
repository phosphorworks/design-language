// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Release notes in a standalone app. Facet is optional, so the first start of a new version shows
// one quiet toast that does not take the keyboard. The command keeps a New detail until the user
// reads the notes in the dialog.
Story {
    Variant {
        name: "First start after an update, with one tab and no tab bar"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 420
            focused: true
            tabBarVisible: false
            unseenUpdate: true
            overlay: "update"
        }
    }

    Variant {
        name: "In the command palette while the new release is unread"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 420
            focused: true
            unseenUpdate: true
            overlay: "palette"
            overlayVariant: "update"
        }
    }

    Variant {
        name: "The release notes dialog, opened from the toast or the command palette"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 540
            focused: true
            unseenUpdate: true
            overlay: "whatsnew"
        }
    }
}
