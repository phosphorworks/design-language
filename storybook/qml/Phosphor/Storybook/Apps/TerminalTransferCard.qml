// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The state of one file transfer of a pane, at the bottom right corner of the pane. A transfer
// does not hold the pane: the user continues to type while the card shows the level.
//
// `text` is the name of the file or the number of files. Before the user chose files, it names
// the program that asks. The icon shows the state, so `text` does not repeat it.
//
// `status` is "working", "waiting", "done" or "failed". For "working", `value` from 0 to 1 shows
// the part that is complete, and a value below 0 shows a spinner. `detail` is the line below the
// name: the amount, or the cause of a failure. `actionText` adds one action.
Rectangle {
    id: root

    property string icon: "download"
    property string text
    property string detail
    property string rate
    property string status: "working"
    property real value: -1
    property string actionText
    property string closeText: "Stop"

    readonly property bool _failed: status === "failed"
    readonly property bool _works: status === "working"

    width: 400
    height: column.height + 2 * Metrics.space12
    radius: Metrics.radiusCard
    color: Theme.card
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Accessible.role: _failed ? Accessible.AlertMessage : Accessible.Notification
    Accessible.name: (_failed ? "Failed. " : status === "done" ? "Done. " : "") + (detail !== "" ? text + ". " + detail : text)

    Column {
        id: column

        x: Metrics.space12
        y: Metrics.space12
        width: parent.width - 2 * Metrics.space12
        spacing: Metrics.space6

        Item {
            width: parent.width
            height: Metrics.controlHeight

            Icon {
                id: glyph

                anchors.verticalCenter: parent.verticalCenter
                name: root._failed ? "error" : root.status === "done" ? "check" : root.icon
                size: Metrics.iconSmall
                color: root._failed ? Theme.danger : root.status === "done" ? Theme.success : Theme.muted
            }

            Text {
                anchors.left: glyph.right
                anchors.leftMargin: Metrics.space8
                anchors.right: tools.left
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideMiddle
                text: root.text
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightStrong
            }

            Row {
                id: tools

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space2

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.actionText !== ""
                    flat: true
                    text: root.actionText
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "close"
                    text: root.closeText
                }
            }
        }

        // The level, the amount and the speed. For a failure, the cause.
        Item {
            width: parent.width
            height: Math.max(Metrics.space16, cause.height)
            visible: root.detail !== ""

            Meter {
                id: level

                anchors.verticalCenter: parent.verticalCenter
                width: 110
                visible: root._works && root.value >= 0
                value: root.value
            }

            Spinner {
                id: spinner

                anchors.verticalCenter: parent.verticalCenter
                visible: root._works && root.value < 0
            }

            Text {
                id: cause

                anchors.left: level.visible ? level.right : spinner.visible ? spinner.right : parent.left
                anchors.leftMargin: level.visible || spinner.visible ? Metrics.space8 : 0
                anchors.right: speed.left
                anchors.rightMargin: speed.text !== "" ? Metrics.space8 : 0
                anchors.verticalCenter: parent.verticalCenter
                wrapMode: root._works ? Text.NoWrap : Text.Wrap
                elide: root._works ? Text.ElideMiddle : Text.ElideNone
                text: root.detail
                color: root._failed ? Theme.danger : Theme.muted
                font.family: root._works ? Metrics.fontMono : Metrics.fontUi
                font.pixelSize: Metrics.textLabel
            }

            Text {
                id: speed

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.rate
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textLabel
            }
        }
    }
}
