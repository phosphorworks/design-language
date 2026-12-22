// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "access": the accessibility settings that a user needs before the login. Each tile
// is a setting that is on or off. The greeter keeps them for the next start, because a user who
// needs large text needs it each time.
BarChip {
    id: root

    property GreeterModel greeter
    property string place: "bar"
    property string form

    text: "Accessibility"
    icons: ["eye"]
    // A press does not take the keys from the field. The Tab key reaches the control.
    focusPolicy: Qt.TabFocus
    active: greeter.panel === "access"
    onClicked: greeter.toggle("access")
    Component.onCompleted: greeter.attach("access", root, panel)
    Component.onDestruction: greeter.detach("access", root)

    Component {
        id: panel

        Grid {
            width: 2 * 168 + Metrics.gap + 2 * Metrics.pad
            padding: Metrics.pad
            columns: 2
            spacing: Metrics.gap

            Tile {
                width: 168
                icon: "fontLarger"
                text: "Large text"
                checked: root.greeter.largeText
                onToggled: root.greeter.largeText = !root.greeter.largeText
            }
            Tile {
                width: 168
                icon: "contrast"
                text: "High contrast"
                checked: root.greeter.highContrast
                onToggled: root.greeter.highContrast = !root.greeter.highContrast
            }
            Tile {
                width: 168
                icon: "volume"
                text: "Screen reader"
                checked: root.greeter.screenReader
                onToggled: root.greeter.screenReader = !root.greeter.screenReader
            }
            Tile {
                width: 168
                icon: "keyboard"
                text: "Screen keyboard"
                checked: root.greeter.screenKeyboard
                onToggled: root.greeter.screenKeyboard = !root.greeter.screenKeyboard
            }
            Tile {
                width: 168
                icon: "activity"
                text: "Reduced motion"
                checked: root.greeter.reducedMotion
                onToggled: root.greeter.reducedMotion = !root.greeter.reducedMotion
            }
        }
    }
}
