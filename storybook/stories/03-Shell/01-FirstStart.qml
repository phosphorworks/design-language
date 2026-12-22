// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Shell

// The shell the first time that it starts. The wallpaper has no text on it, and there is one empty
// workspace. Nothing is pinned, and there are no notifications, no player and no adapters.
DesktopScene {
    property bool fill: true

    firstStart: true
    // In a capture, no user presses a chip, so the story opens the empty launcher.
    panel: Session.capture ? "launcher" : ""
}
