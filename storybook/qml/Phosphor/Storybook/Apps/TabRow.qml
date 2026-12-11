// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The row of a window below the title bar of the desktop, for each app of the suite. The desktop
// draws the title bar, so the row has the tabs of the app and, at its right end, the controls of
// the app. The row has no window buttons.
//
// Put the tabs in the row: one `TabStrip`, or one for each panel. `room` is the width that the
// tabs can use. Put the controls in `tools`.
//
//   TabRow {
//       TabStrip { width: parent.width; model: tabs }
//       tools: IconButton { iconName: "commands"; text: "Commands" }
//   }
Rectangle {
    id: root

    default property alias content: slot.data
    property alias tools: toolSlot.data
    readonly property real room: slot.width

    width: parent ? parent.width : implicitWidth
    implicitWidth: 480
    implicitHeight: Metrics.controlHeight + Metrics.space8
    height: implicitHeight
    color: Theme.sidebar

    Item {
        id: slot

        x: Metrics.space8
        width: toolSlot.x - Metrics.space4 - x
        height: parent.height
    }

    Row {
        id: toolSlot

        anchors.right: parent.right
        anchors.rightMargin: Metrics.space8
        anchors.verticalCenter: parent.verticalCenter
        spacing: Metrics.space2
    }
}
