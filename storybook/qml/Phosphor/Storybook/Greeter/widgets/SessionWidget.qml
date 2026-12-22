// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "session": the session that starts after the login, and the list of the sessions in
// its panel. The greeter keeps the last session of each account. An X11 session shows its kind as
// a value, because it gets no handoff.
BarChip {
    id: root

    property GreeterModel greeter
    property string place: "bar"
    property string form

    text: "Session"
    icons: ["screen"]
    label: greeter.sessions[greeter.session].name
    // A press does not take the keys from the field. The Tab key reaches the control.
    focusPolicy: Qt.TabFocus
    active: greeter.panel === "session"
    onClicked: greeter.toggle("session")
    Component.onCompleted: greeter.attach("session", root, panel)
    Component.onDestruction: greeter.detach("session", root)

    Component {
        id: panel

        Column {
            width: 240
            padding: Metrics.space8

            Repeater {
                model: root.greeter.sessions

                ListRow {
                    required property int index
                    required property var modelData

                    width: parent.width - 2 * Metrics.space8
                    icon: index === 0 ? "phosphor" : "screen"
                    text: modelData.name
                    value: modelData.kind === "x11" ? "X11" : ""
                    selected: index === root.greeter.session
                    onClicked: root.greeter.session = index
                }
            }
        }
    }
}
