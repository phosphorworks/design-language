// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A menu of the terminal mockup: the menu of a pane or the menu of a tab. It has one level and no
// submenu. An entry is { text, icon, keys, off, checked }, or { line: true } for a separator.
// `off` is an action that does not apply now. `checked` is the state of a setting. `current` is
// the entry that the keys are on.
//
// The menu is a mockup. `MenuItem` of the style has no slot for an icon of the set or for keys.
// Thus this file puts them on top of the item.
Surface {
    id: root

    property var entries: []

    color: Theme.card
    padding: Metrics.space4
    radius: Metrics.radiusControl + Metrics.space4

    Column {
        width: 290

        Repeater {
            model: root.entries

            Column {
                id: entry

                required property var modelData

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
                    leftPadding: 2 * Metrics.space10 + Metrics.iconSmall
                    text: entry.modelData.text ?? ""
                    checkable: entry.modelData.checked !== undefined
                    highlighted: entry.modelData.current === true
                    checked: entry.modelData.checked === true

                    Icon {
                        x: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        name: entry.modelData.icon ?? ""
                        size: Metrics.iconSmall
                        color: Theme.muted
                        opacity: item.enabled ? 1 : Theme.disabled
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space4
                        opacity: item.enabled ? 1 : Theme.disabled

                        Repeater {
                            model: entry.modelData.keys ?? []

                            Keycap {
                                required property string modelData

                                text: modelData
                            }
                        }
                    }
                }
            }
        }
    }
}
