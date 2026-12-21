// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The settings window that writes Theme.palette. A story can show more than one settings window,
// and Theme has one palette. The window that the user changed last owns the palette, and only
// that window writes it.
QtObject {
    // The owner, or null when no window owns the palette.
    property Item window: null
}
