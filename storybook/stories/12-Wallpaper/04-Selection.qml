// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Wallpaper

// The selection moves in the ribbon. The new slice opens on the flow spring, and the old slice
// closes on the trail spring. The ribbon keeps the current slice in the center, and each picture
// moves less than its slice. With reduced motion, the slices change size immediately.
WallpaperScene {
    demo: "selection"
}
