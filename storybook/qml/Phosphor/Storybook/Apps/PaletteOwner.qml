// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design

// The item that writes Theme.palette: a settings window, the shell of a wallpaper scene, or a
// scene of the greeter. A story can show more than one such item, and Theme has one palette. The
// item that the user changed last owns the palette, and only that item writes it.
QtObject {
    // The owner, or null when no item owns the palette.
    property Item window: null

    // The system palette gives the mode of the system scheme when Qt does not know it.
    readonly property SystemPalette _system: SystemPalette {
        colorGroup: SystemPalette.Active
    }

    // True when `scheme` ("dark", "light" or "system") gives the light mode. An owner makes the
    // grounds of its palette for this mode. Theme.dark cannot give the mode, because it follows the
    // background of the palette that the owner writes. The system scheme follows the rule of
    // Theme.dark: the scheme of Qt, else the luminance of the window color. A luminance of 0.5 or
    // more is a contrast of 11 to 1 or more with black.
    function light(scheme: string): bool {
        if (scheme === "light")
            return true;
        if (scheme !== "system")
            return false;
        if (Qt.styleHints.colorScheme === Qt.ColorScheme.Unknown)
            return Theme.contrast(_system.window, Qt.rgba(0, 0, 0, 1)) >= 11;
        return Qt.styleHints.colorScheme === Qt.ColorScheme.Light;
    }
}
