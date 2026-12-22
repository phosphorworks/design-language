// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Greeter

// The session starts. The wash goes away and the widgets fade. The bar gets the controls of the
// bar of the session. The large clock moves to the clock of that bar on the flow spring. The
// picture and the colors stay, so the first frame of the session is the last frame of the greeter.
// With reduced motion each part only fades.
GreeterScene {
    demo: "handoff"
}
