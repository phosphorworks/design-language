// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dialog that selects one app: for a link on the desktop, or to open a file with it. Each of `apps`
// is { name, app }, where `app` is a kind of AppIconSample.
//
// The field has the keyboard. The Up and Down keys move the current app, and Return takes it.
// `always` is the text of the switch that keeps the app for the kind of the file. With no text, the
// switch is absent. With no app to take, the button is dim.
DialogCard {
    id: root

    property var apps: DesktopSamples.apps
    property string query
    property int current: 0
    property string always

    signal picked(string name)

    readonly property var _found: apps.filter(entry => entry.name.toLowerCase().includes(query.trim().toLowerCase()))

    function _move(by: int) {
        current = Math.max(0, Math.min(_found.length - 1, current + by));
    }
    function _take() {
        if (_found.length > 0)
            picked(_found[current].name);
    }

    width: 440
    color: Theme.shellSurface
    // The field takes the focus of the card, so with the card as a Tab stop, Shift+Tab could not leave the field.
    activeFocusOnTab: false
    acceptEnabled: _found.length > 0
    onAccepted: _take()
    onActiveFocusChanged: if (activeFocus)
        field.forceActiveFocus()

    SearchField {
        id: field

        width: parent.width
        placeholderText: "Search apps"
        text: root.query
        Accessible.name: placeholderText
        Accessible.description: root._found[root.current]?.name ?? "No apps"
        // Not textEdited: the button and Escape also clear the field.
        onTextChanged: {
            if (text === root.query)
                return;
            root.query = text;
            root.current = 0;
        }
        Keys.onUpPressed: root._move(-1)
        Keys.onDownPressed: root._move(1)
        Keys.onReturnPressed: root._take()
        Keys.onEnterPressed: root._take()
    }

    // The height stays the same while the user types.
    Item {
        width: parent.width
        height: 5 * Metrics.listRowHeight

        ListView {
            id: list

            anchors.fill: parent
            clip: true
            model: root._found
            currentIndex: root.current
            boundsBehavior: Flickable.StopAtBounds
            Accessible.role: Accessible.List
            Accessible.name: "Apps"

            delegate: ListRow {
                id: row

                required property var modelData
                required property int index

                width: list.width
                text: modelData.name
                tabStop: false
                highlighted: index === root.current
                onClicked: root.current = index
                art: Component {
                    AppIconSample {
                        kind: row.modelData.app
                    }
                }
            }
        }

        EmptyState {
            anchors.centerIn: parent
            visible: root._found.length === 0
            iconName: "search"
            text: "No apps"
        }
    }

    SettingGroup {
        width: parent.width
        visible: root.always !== ""

        SettingRow {
            text: root.always

            Switch {
                Accessible.name: root.always
            }
        }
    }
}
