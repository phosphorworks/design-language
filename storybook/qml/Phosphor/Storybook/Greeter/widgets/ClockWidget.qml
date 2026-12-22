// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Greeter

// The widget "clock": the time and the date. On the bar it is the time as a short value. In a
// free slot it is the large clock of the lock screen. The form "left" puts the two lines at the
// left.
Item {
    id: root

    property GreeterModel greeter
    property string place: "free"
    property string form
    readonly property bool _bar: place === "bar"
    // The large time. The screen moves it to the bar when the session starts.
    readonly property Item timeItem: time

    implicitWidth: _bar ? small.implicitWidth + 2 * Metrics.space10 : lines.implicitWidth
    implicitHeight: _bar ? small.implicitHeight : lines.implicitHeight

    Accessible.role: Accessible.StaticText
    Accessible.name: Qt.formatTime(root.greeter.now, "HH:mm") + ", " + root.greeter.now.toLocaleDateString(Qt.locale(), "dddd, d MMMM")

    Text {
        id: small

        anchors.horizontalCenter: parent.horizontalCenter
        visible: root._bar
        text: Qt.formatTime(root.greeter.now, "HH:mm")
        color: Theme.text
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textBody
        font.weight: Metrics.weightStrong
        font.features: {
            "tnum": 1
        }
    }

    Column {
        id: lines

        visible: !root._bar
        spacing: Metrics.space8

        Text {
            id: time

            anchors.horizontalCenter: root.form === "left" ? undefined : parent.horizontalCenter
            text: Qt.formatTime(root.greeter.now, "HH:mm")
            color: Theme.text
            // When the session starts, the screen moves a copy of the time to the bar.
            opacity: root.greeter.stage === "session" && !Motion.reduced && root.greeter.animated ? 0 : 1
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textDisplay
            font.weight: Metrics.weightBody
            font.features: {
                "tnum": 1
            }
        }

        Text {
            anchors.horizontalCenter: root.form === "left" ? undefined : parent.horizontalCenter
            text: root.greeter.now.toLocaleDateString(Qt.locale(), "dddd, d MMMM")
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textHeading
            font.weight: Metrics.weightBody
        }
    }
}
