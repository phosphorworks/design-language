// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "status": the network and the battery, as icons and one value. It has no panel. A
// battery that is almost empty has the danger color.
Row {
    id: root

    property GreeterModel greeter
    property string place: "free"
    property string form
    readonly property bool _low: greeter.battery < 15

    spacing: Metrics.iconGap
    rightPadding: place === "bar" ? Metrics.space8 : 0

    Accessible.role: Accessible.StaticText
    Accessible.name: (root.greeter.network ? "Network on" : "Network off") + ", battery " + root.greeter.battery + "%"

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        name: root.greeter.network ? "wifi" : "wifiOff"
        color: Theme.muted
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        name: "battery"
        color: root._low ? Theme.danger : Theme.muted
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.greeter.battery + "%"
        color: Theme.muted
        font.family: Metrics.fontMono
        font.pixelSize: Metrics.textLabel
        font.weight: Metrics.weightBody
    }
}
