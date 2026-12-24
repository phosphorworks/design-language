// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The notifications that the user did not dismiss. A card that the user dismisses goes away, and
// the panel becomes shorter. When there are no cards, a dim bell is the full content. The panel has
// no title and no count line.
//
// A notification is in the panel or it is not. The panel has no "read" state and no filter for it.
// The cards of one sender are a stack, and a press opens the stack. Clear takes each card away, and
// one button brings them back for a short time. The button at the left opens the rules of the apps.
Column {
    id: root

    // Each item: { icon, tone, title, body, time, count, picture }.
    property var items: [
        {
            "icon": "chat",
            "tone": "purple",
            "title": "Maya",
            "body": "Left notes on the lock screen spacing",
            "time": "2m",
            "count": 3
        },
        {
            "icon": "image",
            "tone": "blue",
            "title": "Screenshot",
            "body": "Saved to Pictures",
            "time": "18m",
            "picture": Qt.resolvedUrl("../../../../assets/cover-a-walk.jpg")
        },
        {
            "icon": "disk",
            "tone": "rose",
            "title": "Backup",
            "body": "Archive drive disconnected. Reconnect it to finish the backup that started at 14:02.",
            "time": "1h"
        }
    ]
    property bool quiet: false
    // The time when do not disturb ends. No text is no end.
    property string quietEnd
    // The stack that is open, by its position. A value below 0 opens no stack.
    property int openStack: -1
    // The card that shows the field for an answer.
    property int answering: -1
    // The lock screen and a shared screen hide the text of each card.
    property bool hidden: false
    // The user pressed Clear a moment ago.
    property bool cleared: false
    // A different app shows the notifications of the desktop.
    property bool other: false
    readonly property int count: items.length

    signal quietTurnedOff

    width: 344
    padding: Metrics.pad
    topPadding: Metrics.space8
    spacing: Metrics.gap

    InlineMessage {
        width: root.width - 2 * Metrics.pad
        visible: root.other
        text: "A different app shows the notifications."
    }

    // The panel says why no card came. The quick settings have the choice of the time.
    InlineMessage {
        width: root.width - 2 * Metrics.pad
        visible: root.quiet && !root.other
        text: root.quietEnd !== "" ? "Do not disturb is on until " + root.quietEnd + "." : "Do not disturb is on."

        Button {
            text: "Turn off"
            onClicked: root.quietTurnedOff()
        }
    }

    Repeater {
        model: root.other || root.cleared ? [] : root.items

        Column {
            id: entry

            required property var modelData
            required property int index
            readonly property bool open: index === root.openStack && (modelData.count ?? 1) > 1

            width: root.width - 2 * Metrics.pad
            spacing: Metrics.space6

            NotificationCard {
                width: parent.width
                icon: entry.modelData.icon
                tone: Theme[entry.modelData.tone] ?? Theme.accent
                title: entry.modelData.title
                // A hidden card shows the sender and no text.
                body: root.hidden ? "" : entry.modelData.body
                time: entry.modelData.time
                count: entry.open ? 1 : entry.modelData.count ?? 1
                picture: root.hidden ? "" : entry.modelData.picture ?? ""
                expanded: entry.index === root.answering
                opens: (entry.modelData.count ?? 1) > 1
                onPressed: if (opens)
                    root.openStack = entry.open ? -1 : entry.index
                onDismissed: root.items = root.items.filter((item, at) => at !== entry.index)

                // The answer goes to the sender from the card.
                TextField {
                    visible: entry.index === root.answering
                    width: 190
                    placeholderText: "Answer"
                }

                Button {
                    visible: entry.index === root.answering
                    highlighted: true
                    text: "Send"
                }
            }

            // The other cards of an open stack.
            Repeater {
                model: entry.open ? ["Can you look at the bar before the review?", "The mockup is in the shared folder"] : []

                NotificationCard {
                    required property string modelData

                    width: entry.width
                    icon: entry.modelData.icon
                    tone: Theme[entry.modelData.tone] ?? Theme.accent
                    title: entry.modelData.title
                    body: modelData
                    time: "9m"
                    opens: false
                }
            }
        }
    }

    Item {
        width: root.width - 2 * Metrics.pad
        height: Metrics.rowHeight + Metrics.space16
        visible: (root.count === 0 || root.cleared) && !root.other

        Icon {
            anchors.centerIn: parent
            name: root.quiet ? "bellOff" : "bell"
            size: Metrics.iconLarge
            color: Theme.muted
            opacity: 0.5
        }
    }

    Item {
        width: root.width - 2 * Metrics.pad
        height: Math.max(rules.implicitHeight, clear.implicitHeight)
        visible: !root.other

        IconButton {
            id: rules

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            iconName: "tune"
            text: "Notification rules"
        }

        // The cards come back with one press, for the time that this button shows.
        Button {
            anchors.centerIn: parent
            flat: true
            visible: root.cleared
            text: "Undo"
            onClicked: root.cleared = false
        }

        Button {
            id: clear

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            flat: true
            text: "Clear"
            visible: root.count > 0 && !root.cleared
            onClicked: root.cleared = true
        }
    }
}
