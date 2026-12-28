// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The file tasks of the desktop: a copy that needs time, and a task that failed. The card is at the
// place of the notifications, and it takes no keyboard focus when it shows. `tasks` has the values of
// each TaskRow.
Rectangle {
    id: root

    property var tasks: []

    signal stopped(int index)
    signal retried(int index)
    signal dismissed(int index)

    width: 400
    height: column.height + 2 * Metrics.pad
    radius: Metrics.radiusSurface
    color: Theme.shellSurface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Accessible.role: Accessible.List
    Accessible.name: "File tasks"

    Column {
        id: column

        x: Metrics.pad
        y: Metrics.pad
        width: parent.width - 2 * Metrics.pad
        spacing: Metrics.space12

        Repeater {
            model: root.tasks

            TaskRow {
                required property var modelData
                required property int index

                width: column.width
                iconName: modelData.icon
                text: modelData.text
                status: modelData.status
                value: modelData.value ?? -1
                detail: modelData.detail ?? ""
                rate: modelData.rate ?? ""
                actionText: modelData.action ?? ""
                onStopped: root.stopped(index)
                onActionClicked: root.retried(index)
                onDismissed: root.dismissed(index)
            }
        }
    }
}
