// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The layout "side": one surface at the left with the clock, the accounts as rows and the
// prompt. The picture has the rest of the screen. The bar is a short bar at the bottom right, and
// its panels open above it.
Item {
    id: layout

    property GreeterModel greeter
    property real barWidth: 0

    readonly property string edge: "bottom"
    readonly property rect bar: Qt.rect(width - Metrics.screenInset - barWidth, height - Metrics.screenInset - Metrics.barHeight, barWidth, Metrics.barHeight)
    readonly property bool fused: false
    readonly property list<string> start: []
    readonly property list<string> middle: []
    readonly property list<string> end: ["status", "keyboard", "access", "session", "power"]
    readonly property Item clock: clockSlot.item ? clockSlot.item.timeItem : null

    function takeFocus() {
        if (userSlot.item)
            userSlot.item.takeFocus();
    }

    Surface {
        id: panel

        x: Metrics.screenInset
        y: Metrics.screenInset
        width: Math.min(380, layout.width * 0.46)
        height: layout.height - 2 * Metrics.screenInset
        padding: Metrics.pageMargin

        GreeterSlot {
            id: clockSlot

            widget: "clock"
            form: "left"
            greeter: layout.greeter
        }

        GreeterSlot {
            id: userSlot

            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: clockSlot.height / 2
            width: parent.width
            stretch: true
            widget: "user"
            form: "list"
            greeter: layout.greeter
        }

        GreeterSlot {
            anchors.bottom: parent.bottom
            widget: "host"
            greeter: layout.greeter
        }
    }
}
