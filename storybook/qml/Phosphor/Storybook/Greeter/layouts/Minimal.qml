// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The layout "minimal": the clock and the account at the bottom left, with no surface. The bar
// is a short bar at the bottom right with the controls that a login needs.
Item {
    id: layout

    property GreeterModel greeter
    property real barWidth: 0

    readonly property string edge: "bottom"
    readonly property rect bar: Qt.rect(width - Metrics.screenInset - barWidth, height - Metrics.screenInset - Metrics.barHeight, barWidth, Metrics.barHeight)
    readonly property bool fused: false
    // The account is on the picture with no surface. The wash then keeps the contrast of its plates.
    readonly property bool bare: true
    readonly property list<string> start: []
    readonly property list<string> middle: []
    readonly property list<string> end: ["keyboard", "access", "session", "power"]
    readonly property Item clock: clockSlot.item ? clockSlot.item.timeItem : null

    function takeFocus() {
        if (userSlot.item)
            userSlot.item.takeFocus();
    }

    Column {
        x: Metrics.space48
        y: layout.height - height - Metrics.space48
        spacing: Metrics.gapSection

        GreeterSlot {
            id: clockSlot

            widget: "clock"
            form: "left"
            greeter: layout.greeter
        }

        GreeterSlot {
            id: userSlot

            widget: "user"
            form: "plain"
            greeter: layout.greeter
        }
    }
}
