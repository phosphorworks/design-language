// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The session actions. An action that stops work needs two presses. The first press gives its
// row the accent fill, and the second press does the action. The panel shows no question, no
// second button, no warning sentence and no time that counts down. When an app or a program holds
// the action, `SessionHold` takes the place of the panel.
//
// An action that the computer cannot do has no row. `without` takes actions away by their name:
// the lock screen has no Lock and no Log out.
Column {
    id: root

    property string asking // the action that waits for a second press
    property var without: []
    property var actions: [
        {
            "icon": "lock",
            "name": "Lock",
            "confirm": false
        },
        {
            "icon": "sleep",
            "name": "Sleep",
            "confirm": false
        },
        {
            "icon": "hibernate",
            "name": "Hibernate",
            "confirm": false
        },
        {
            "icon": "logout",
            "name": "Log out",
            "confirm": true
        },
        {
            "icon": "restart",
            "name": "Restart",
            "confirm": true
        },
        {
            "icon": "power",
            "name": "Shut down",
            "confirm": true
        }
    ]

    signal chosen(string name)

    width: 200
    padding: Metrics.space8
    topPadding: Metrics.space6

    Repeater {
        model: root.actions.filter(action => !root.without.includes(action.name))

        Item {
            id: action

            required property var modelData
            readonly property bool armed: modelData.name === root.asking

            width: root.width - 2 * Metrics.space8
            height: row.implicitHeight

            ListRow {
                id: row

                width: parent.width
                visible: !action.armed
                icon: action.modelData.icon
                text: action.modelData.name
                onClicked: {
                    if (!action.modelData.confirm) {
                        root.chosen(action.modelData.name);
                        return;
                    }
                    // The row hides, so the second press needs the keyboard on the row that takes its place.
                    second.ring = Window.activeFocusItem?.visualFocus === true;
                    root.asking = action.modelData.name;
                    second.forceActiveFocus();
                }
            }

            // The row after the first press. It has the accent fill, and the second press does
            // the action. A press on a different row takes the fill away.
            Rectangle {
                id: second

                property bool ring: false // the first press came from the keyboard

                anchors.fill: parent
                visible: action.armed
                activeFocusOnTab: true
                radius: Metrics.radiusControl
                color: Theme.accent

                Accessible.role: Accessible.Button
                Accessible.name: action.modelData.name
                Accessible.description: "The second press does the action"
                Accessible.onPressAction: root.chosen(action.modelData.name)

                Keys.onPressed: event => {
                    if (![Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key))
                        return;
                    event.accepted = true;
                    if (!event.isAutoRepeat)
                        root.chosen(action.modelData.name);
                }

                FocusRing {
                    visible: second.activeFocus && second.ring
                }

                Icon {
                    id: glyph

                    x: Metrics.padRow
                    anchors.verticalCenter: parent.verticalCenter
                    name: action.modelData.icon
                    color: Theme.ink
                }

                Text {
                    anchors.left: glyph.right
                    anchors.leftMargin: Metrics.iconGap
                    anchors.verticalCenter: parent.verticalCenter
                    text: action.modelData.name
                    color: Theme.ink
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textRow
                    font.weight: Metrics.weightStrong
                }

                TapHandler {
                    onTapped: root.chosen(action.modelData.name)
                }
            }
        }
    }
}
