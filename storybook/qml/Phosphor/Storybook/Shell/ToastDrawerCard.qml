// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A notification that arrives in the drawer of the bar. It uses a flat notification card, an optional
// picture, optional actions and an optional timeout bar that pauses under the pointer. The picture is
// small beside the text, and large above the actions.
Item {
    id: root

    property string icon: "bell"
    property string urgency: "normal" // normal, critical
    property color tone: urgency === "critical" ? Theme.danger : Theme.accent
    property string title: "Build finished"
    property string body: "All 42 tests passed in 14 s."
    property string time: "now"
    property url picture // a picture that the notification carries: a screenshot, a cover
    property bool hidePreview: false
    // The message is from the shell itself. The text then has up to three lines, because no app has
    // the rest of it. A popup of an app has one line.
    property bool fromSystem: false
    // Action labels shown inside the card, for example ["Reply", "Mark read"].
    property list<string> actions
    // Remaining timeout from 0 to 1. A value below 0 hides the bar.
    property real timeoutProgress: -1
    property bool paused: false

    // The message has more text than the drawer shows. A popup of an app does not tell this.
    readonly property bool _hasMore: fromSystem && !hidePreview && card.textCut

    signal openInboxRequested
    // The user wants the rest of a message of the system. The drawer opens the notification center with this
    // message open.
    signal fullMessageRequested
    signal dismissRequested
    signal actionTriggered(string name)

    readonly property bool _critical: urgency === "critical"
    readonly property string _icon: _critical && icon === "bell" ? "warning" : icon
    readonly property real _progress: Math.max(0, Math.min(1, timeoutProgress))

    width: 344
    implicitWidth: 344
    implicitHeight: content.implicitHeight + Metrics.space8 + Metrics.space12

    Column {
        id: content

        x: Metrics.pad
        y: Metrics.space8
        width: root.width - 2 * Metrics.pad
        spacing: Metrics.space8

        NotificationCard {
            id: card

            width: parent.width
            flat: true
            expanded: root.actions.length > 0 && !root.hidePreview
            bodyLines: root.fromSystem ? 3 : 1
            showsActions: expanded || root._hasMore
            icon: root._icon
            tone: root.tone
            title: root.title
            body: root.hidePreview ? "" : root.body
            picture: root.hidePreview ? "" : root.picture
            time: root.time
            onPressed: root.openInboxRequested()
            onDismissed: root.dismissRequested()

            Button {
                visible: root._hasMore
                text: "Read full message"
                onClicked: root.fullMessageRequested()
            }

            Repeater {
                model: root.hidePreview ? [] : root.actions

                Button {
                    required property string modelData
                    required property int index

                    highlighted: index === 0 && root._critical
                    text: modelData
                    onClicked: root.actionTriggered(modelData)
                }
            }
        }

        // Remaining time before the drawer closes. The bar stops when the pointer pauses it.
        Item {
            visible: root.timeoutProgress >= 0
            width: parent.width
            height: Metrics.space4

            Accessible.role: Accessible.ProgressBar
            Accessible.name: root.paused ? "Time that remains, paused" : "Time that remains"

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: Metrics.markerWidth
                radius: height / 2
                color: Theme.track

                Rectangle {
                    width: parent.width * root._progress
                    height: parent.height
                    radius: parent.radius
                    color: root.paused ? Theme.muted : root.tone

                    Behavior on width {
                        enabled: !Session.capture

                        FlowSpring {}
                    }
                }
            }
        }
    }
}
