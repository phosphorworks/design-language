// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter
import Phosphor.Storybook.Shell

// The widget "power": the power actions in the power panel of the shell. The greeter has no Lock
// and no Log out. Restart and Shut down need two presses, as in the shell: the first press gives
// the row the accent fill.
BarChip {
    id: root

    property GreeterModel greeter
    property string place: "bar"
    property string form

    text: "Power"
    icons: ["power"]
    // A press does not take the keys from the field. The Tab key reaches the control.
    focusPolicy: Qt.TabFocus
    active: greeter.panel === "power"
    onClicked: greeter.toggle("power")
    Component.onCompleted: greeter.attach("power", root, panel)
    Component.onDestruction: greeter.detach("power", root)

    Component {
        id: panel

        PowerPanel {
            without: ["Lock", "Log out"]
            asking: root.greeter.asking
            onAskingChanged: root.greeter.asking = asking
            onChosen: name => root.greeter.powerChosen(name)
        }
    }
}
