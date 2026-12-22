// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Greeter

// A wrong password. The edge of the field becomes red, and the field moves from side to side on a
// spring and stops. The field becomes empty, and the message gives the attempts that stay. With
// reduced motion the field does not move: an error icon shows in it.
GreeterScene {
    demo: "failure"
}
