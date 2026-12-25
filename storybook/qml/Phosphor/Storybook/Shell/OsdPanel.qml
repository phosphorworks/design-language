// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The on-screen display for a key that changes a level: volume, brightness, keyboard light. It
// opens from the status chip of the bar and closes again. The icon names the level, the meter
// shows it and the number gives its value.
//
// A key that switches a mode has no level. Set `text` to its name. The icon shows
// `on` with its color, and no word tells it. `chipText` is a value, such as the power profile.
// A message is a `text` that is not on or off, such as "Screenshot saved". It has an empty
// `stateName`, and its icon has the accent color.
Row {
    id: root

    property string icon: "volume"
    property real value: 0.62
    property string text
    property string subtext
    property bool on: true
    property string stateName: on ? "on" : "off" // for a screen reader
    property bool muted: false
    property string chipText
    property string chipTone
    property color meterColor: muted ? Theme.muted : Theme.accent

    readonly property bool _stateful: text !== ""
    readonly property color _tone: chipTone === "warning" ? Theme.warning : chipTone === "success" ? Theme.success : Theme.accent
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
        color: root._stateful ? (root.on ? root._tone : Theme.muted) : root.muted ? Theme.muted : Theme.text

        Accessible.role: Accessible.StaticText
        Accessible.name: root._stateful ? root.text + (root.chipText !== "" || root.stateName === "" ? "" : ", " + root.stateName) : root.muted ? "Muted" : ""
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        visible: root._stateful
        width: Math.max(0, root._inner - glyph.width - (stateChip.visible ? stateChip.width + root.spacing : 0) - root.spacing)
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
        visible: root._stateful && root.chipText !== ""
        text: root.chipText
        tone: root.chipTone !== "" ? root.chipTone : "accent"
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
        width: 28
        horizontalAlignment: Text.AlignRight
        text: String(root.muted ? 0 : Math.round(root.value * 100))
        textFormat: Text.PlainText
        color: root.muted ? Theme.muted : Theme.text
        font.family: Metrics.fontMono
        font.pixelSize: Metrics.textLabel
        font.weight: Metrics.weightBody
    }
}
