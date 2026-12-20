// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Wallpaper

// The picker with the reduced motion of the system. The drawer opens almost immediately, and the
// slices do not come up: they fade. A slice changes size immediately, and no picture has parallax.
// Each change of the wallpaper is a fade. A fade stays, because it does not move an item.
WallpaperScene {
    demo: "open"
    reduced: true
}
