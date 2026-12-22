// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "host": the logo and the name of the computer. The logo is the logo of the suite,
// until the icon of Lanthorn is in this repository. In a room with more than one
// computer, the name tells the user which one this is.
Row {
    id: root

    property GreeterModel greeter
    property string place: "free"
    property string form

    spacing: Metrics.iconGap
    leftPadding: place === "bar" ? Metrics.space10 : 0

    Accessible.role: Accessible.StaticText
    Accessible.name: "Computer " + root.greeter.host

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        name: "phosphor"
        size: Metrics.iconLarge
        color: Theme.spectrum[0]
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.greeter.host
        color: Theme.text
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textBody
        font.weight: Metrics.weightStrong
    }
}
