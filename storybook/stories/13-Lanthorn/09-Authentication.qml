// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook.Greeter

// The answers to PAM. The spinner shows while PAM checks an answer. A prompt that the user
// answered becomes a chip with a check, and the field shows the next prompt. The check in the
// field shows that the last answer is correct. A spinner turns also with reduced motion, because
// it shows work and moves no item.
GreeterScene {
    demo: "auth"
}
