// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The actions of the selection, in one row on the selection. Each action is an icon. `count` is
// the number of selected items when there is more than one. `current` is the action whose panel
// is open.
//
// An entry of `tools` is { id, icon, text }. An entry { line: true } is a line between two groups.
Rectangle {
    id: root

    property var tools: []
    property int count: 1
    property string current

    signal picked(string id)

    implicitWidth: row.width + 2 * Metrics.space8
    implicitHeight: Metrics.controlHeight + 2 * Metrics.space4
    radius: height / 2
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    // A press between two actions stays in the row.
    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Metrics.space2

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.count > 1
            leftPadding: Metrics.space6
            rightPadding: Metrics.space6
            text: root.count
            color: Theme.accent
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textBody
            font.weight: Metrics.weightStrongMono
        }

        Repeater {
            model: root.tools

            Item {
                id: tool

                required property var modelData
                readonly property bool isLine: modelData.line === true

                anchors.verticalCenter: parent.verticalCenter
                width: isLine ? Metrics.space8 : button.width
                height: Metrics.controlHeight

                Rectangle {
                    anchors.centerIn: parent
                    visible: tool.isLine
                    width: Metrics.lineWidth
                    height: Metrics.space16
                    color: Theme.line
                }

                IconButton {
                    id: button

                    visible: !tool.isLine
                    iconName: tool.modelData.icon ?? ""
                    text: tool.modelData.text ?? ""
                    color: root.current === tool.modelData.id ? Theme.accent : hovered || down ? Theme.text : Theme.muted
                    onClicked: root.picked(tool.modelData.id)
                }
            }
        }
    }
}
