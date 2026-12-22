// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The on-screen display for a key that changes a level: volume, brightness, keyboard light. It
// opens from the status chip of the bar and closes again. The icon names the level, the meter
// shows it and the number gives its value.
//
// A key that switches a mode has no level. Set `text` to its name. Use `on` or `chipText` for
// its state, such as the microphone, Caps Lock, a power profile or media.
Row {
    id: root

    property string icon: "volume"
    property real value: 0.62
    property string text
    property string subtext
    property bool on: true
    property bool muted: false
    property string chipText
    property string chipTone
    property color meterColor: muted ? Theme.muted : Theme.accent

    readonly property bool _stateful: text !== ""
    readonly property string _chipLabel: chipText !== "" ? chipText : (on ? "On" : "Off")
    readonly property string _chipTone: chipTone !== "" ? chipTone : (on ? "accent" : "neutral")
    readonly property real _inner: Math.max(0, width - 2 * Metrics.pad)

    width: 240
    height: implicitHeight
    padding: Metrics.pad
    topPadding: Metrics.space8
    spacing: Metrics.gapLoose

    Icon {
        id: glyph

        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        color: root.muted ? Theme.muted : Theme.text
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        visible: root._stateful
        width: Math.max(0, root._inner - glyph.width - stateChip.width - 2 * root.spacing)
        spacing: Metrics.space2

        Text {
            width: parent.width
            text: root.text
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textBody
            font.weight: Metrics.weightStrong
        }

        Text {
            visible: root.subtext !== ""
            width: parent.width
            text: root.subtext
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }
    }

    Chip {
        id: stateChip

        anchors.verticalCenter: parent.verticalCenter
        visible: root._stateful
        text: root._chipLabel
        tone: root._chipTone
    }

    Meter {
        visible: !root._stateful
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root._inner - glyph.width - number.width - 2 * root.spacing)
        value: root.muted ? 0 : root.value
        color: root.meterColor
    }

    Text {
        id: number

        anchors.verticalCenter: parent.verticalCenter
        visible: !root._stateful
        width: root.muted ? implicitWidth : 28
        horizontalAlignment: Text.AlignRight
        text: root.muted ? "Muted" : String(Math.round(root.value * 100))
        textFormat: Text.PlainText
        color: root.muted ? Theme.muted : Theme.text
        font.family: root.muted ? Metrics.fontUi : Metrics.fontMono
        font.pixelSize: Metrics.textLabel
    }
}
