// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Wallpaper

// A preview on a computer that has no matugen. The desktop changes to the picture. The spinner
// shows while the shell waits, and then the message tells the cause and what to do. The shell
// keeps its colors, and the user can apply the picture.
WallpaperScene {
    demo: "failure"
    matugen: false
}
