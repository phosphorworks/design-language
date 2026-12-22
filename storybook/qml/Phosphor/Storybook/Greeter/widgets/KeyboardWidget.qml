// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "keyboard": the layout of the keyboard as a short value, and the list of the layouts
// in its panel. A password with the wrong layout is a wrong password, so the value always shows.
BarChip {
    id: root

    property GreeterModel greeter
    property string place: "bar"
    property string form

    text: "Keyboard layout"
    icons: ["keyboard"]
    label: greeter.keyboards[greeter.keyboard].code
    // A press does not take the keys from the field. The Tab key reaches the control.
    focusPolicy: Qt.TabFocus
    active: greeter.panel === "keyboard"
    onClicked: greeter.toggle("keyboard")
    Component.onCompleted: greeter.attach("keyboard", root, panel)
    Component.onDestruction: greeter.detach("keyboard", root)

    Component {
        id: panel

        Column {
            width: 240
            padding: Metrics.space8

            Repeater {
                model: root.greeter.keyboards

                ListRow {
                    required property int index
                    required property var modelData

                    width: parent.width - 2 * Metrics.space8
                    icon: "keyboard"
                    text: modelData.name
                    value: modelData.code
                    selected: index === root.greeter.keyboard
                    onClicked: root.greeter.keyboard = index
                }
            }
        }
    }
}
