// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The part in view of something that is wider than its place: the strip of a workspace, or the workspaces
// beside it. A window that wants attention and that is not in view has a red dot at its place. The dot is wider
// than the bar, and a space around it cuts the bar. Thus it also shows to a user who does not see the color.
Rectangle {
    id: root

    property real start: 0 // the part in view, from 0 to 1
    property real end: 1
    // Each dot: { title, from, to }, the edges of its window as parts of the full width.
    property var marks: []
    property bool vertical: false
    // The ground that shows around a dot.
    property color ground: Theme.desktop

    readonly property real _length: vertical ? height : width

    implicitWidth: vertical ? 4 : 200
    implicitHeight: vertical ? 200 : 4
    radius: Math.min(width, height) / 2
    color: Theme.track

    Rectangle {
        x: root.vertical ? 0 : root.width * root.start
        y: root.vertical ? root.height * root.start : 0
        width: root.vertical ? root.width : root.width * (root.end - root.start)
        height: root.vertical ? root.height * (root.end - root.start) : root.height
        radius: root.radius
        color: Theme.accent
    }

    Repeater {
        model: root.marks

        Rectangle {
            id: mark

            required property var modelData
            readonly property bool before: modelData.from < root.start - 0.001
            readonly property real at: Math.max(0, Math.min(root._length - dot.width, root._length * (before ? modelData.from : modelData.to) - dot.width / 2)) - Metrics.space2

            objectName: "attention"
            // Not with `parent`, which has no value while the mark goes away.
            x: root.vertical ? (root.width - width) / 2 : at
            y: root.vertical ? at : (root.height - height) / 2
            width: dot.width + 2 * Metrics.space2
            height: width
            radius: width / 2
            color: root.ground
            visible: before || modelData.to > root.end + 0.001

            Accessible.role: Accessible.Indicator
            Accessible.name: modelData.title + " needs attention"

            Badge {
                id: dot

                anchors.centerIn: parent
            }
        }
    }
}
