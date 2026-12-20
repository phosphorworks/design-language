// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Wallpaper

// A preview, and then a revert. The desktop changes to the picture with the change of the options.
// The colors come later: the shell waits a short time, then matugen runs, and a spinner shows in
// the place of the colors. Then the colors of the shell fade to the colors of the picture. A
// revert needs no run, because the shell kept the saved colors.
WallpaperScene {
    demo: "preview"
}
