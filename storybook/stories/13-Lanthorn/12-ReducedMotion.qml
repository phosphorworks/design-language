// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Greeter

// The greeter with the reduced motion of the system. No item moves and no item changes size
// with a spring. A color, an opacity and the spinner stay. "Move" selects the move, and "Replay"
// plays it again. The story starts with the wrong password.
GreeterScene {
    demo: "failure"
    reduced: true
    chooser: true
}
