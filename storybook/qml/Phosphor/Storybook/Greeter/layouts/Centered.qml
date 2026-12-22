// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The layout "centered", the default: the bar of the shell at the top, the clock above the
// account, and the account on one surface. It is the lock screen with the controls of a login.
// The bar shows before the login in the default layout, so the handoff changes only its controls.
//
// A layout gives the bar its edge, its rectangle and its widgets, and puts the other widgets in
// slots. When the screen has no room for the clock above the account, the clock goes to the bar.
Item {
    id: layout

    property GreeterModel greeter
    // The width of the widgets of the bar. The screen sets it.
    property real barWidth: 0
    // The clock goes to the bar when the screen has no room for it above the account.
    readonly property real _room: height - bar.y - bar.height - card.height - 2 * Metrics.gapLoose
    readonly property bool compact: _room < clockSlot.implicitHeight + Metrics.space32

    readonly property string edge: "top"
    readonly property rect bar: Qt.rect(Metrics.screenInset, Metrics.screenInset - Metrics.space2, width - 2 * Metrics.screenInset, Metrics.barHeight)
    readonly property bool fused: true
    // A bar with a small width has no room for the name of the computer and the status.
    readonly property bool _narrow: width < 600
    readonly property list<string> start: !compact ? ["host"] : _narrow ? ["clock"] : ["host", "clock"]
    readonly property list<string> middle: []
    readonly property list<string> end: _narrow ? ["keyboard", "access", "session", "power"] : ["status", "keyboard", "access", "session", "power"]
    readonly property Item clock: !compact && clockSlot.item ? clockSlot.item.timeItem : null

    function takeFocus() {
        if (userSlot.item)
            userSlot.item.takeFocus();
    }

    Column {
        readonly property real _below: layout.bar.y + layout.bar.height

        anchors.horizontalCenter: parent.horizontalCenter
        y: _below + Math.max(Metrics.gapLoose, (layout.height - _below - height) / 2)
        spacing: Metrics.space32

        GreeterSlot {
            id: clockSlot

            anchors.horizontalCenter: parent.horizontalCenter
            visible: !layout.compact
            widget: "clock"
            greeter: layout.greeter
        }

        Surface {
            id: card

            anchors.horizontalCenter: parent.horizontalCenter
            padding: Metrics.padCard
            // A message or a second prompt makes the surface taller. The surface grows on a
            // spring, and the clock above it moves with it.
            height: implicitHeight
            clip: true

            Behavior on height {
                enabled: layout.greeter.animated

                FlowSpring {}
            }

            GreeterSlot {
                id: userSlot

                widget: "user"
                form: "card"
                greeter: layout.greeter
            }
        }
    }
}
