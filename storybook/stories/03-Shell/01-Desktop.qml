// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Shell

// The shell as one scene, on a computer that the user works with.
DesktopScene {
    property bool fill: true

    // In a capture, no user presses a chip, so the story opens the quick settings.
    panel: Session.capture ? "quick" : ""
}
