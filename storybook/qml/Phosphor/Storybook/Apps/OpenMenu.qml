// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A menu of an app, open in its place: the menu of a pane, of a tab or of a bar. It has one level
// and no submenu. An entry is { text, icon, keys, off, checked, current }, or { line: true } for a
// separator. `off` is an action that does not apply now. `checked` is the state of a setting.
// `current` is the entry that the keys are on.
//
// The entries are the `MenuItem` of the style, with the icon of the set and the keys. A story
// shows one frame, so this file draws the open menu in place of a `Menu` popup. It has the
// ground and the padding of that popup.
Rectangle {
    id: root

    property var entries: []
    // An entry without an icon keeps the space of the icon.
    property bool iconSpace: true
    property real minimumWidth: 290

    width: column.width + 2 * Metrics.space6
    height: column.height + 2 * Metrics.space6
    radius: Metrics.radiusCard
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Accessible.role: Accessible.PopupMenu

    Column {
        id: column

        x: Metrics.space6
        y: Metrics.space6
        // The longest entry has room at each text size. A story can load its rows after the menu, and itemAt()
        // has no change signal. The width thus follows the number of the rows that are ready.
        width: {
            const ready = rowsReady;
            let widest = root.minimumWidth;
            for (let i = 0; i < rows.count; ++i)
                widest = Math.max(widest, rows.itemAt(i)?.wanted ?? 0);
            return widest;
        }

        property int rowsReady: 0

        Repeater {
            id: rows

            model: root.entries
            onItemAdded: ++column.rowsReady

            Column {
                id: entry

                required property var modelData
                readonly property real wanted: item.visible ? Math.ceil(item.implicitWidth) : 0

                width: parent.width

                MenuSeparator {
                    width: parent.width
                    visible: entry.modelData.line === true
                }

                MenuItem {
                    id: item

                    width: parent.width
                    visible: entry.modelData.line !== true
                    enabled: entry.modelData.off !== true
                    text: entry.modelData.text ?? ""
                    iconName: entry.modelData.icon ?? ""
                    iconSpace: root.iconSpace
                    keys: entry.modelData.keys ?? []
                    checkable: entry.modelData.checked !== undefined
                    checked: entry.modelData.checked === true
                    highlighted: entry.modelData.current === true
                }
            }
        }
    }
}
