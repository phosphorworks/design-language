// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The answer to a key that moves a window or changes the layout. `form` selects what it shows.
//
// "zone" is a small picture of the layout with the zones of the result, and their name. "level" is
// a value with a range, as a meter and its number. "state" is a setting of the window that is on
// or off. "refused" is the reason why the key did nothing. "failed" is an action that the app did
// not complete. An action whose result the screen shows has no display.
Osd {
    id: root

    property string form: "refused"
    property var zones: PlacementSamples.layout("main").zones
    property var selected: []
    property real value: 0
    property string number
    property bool on: true

    kind: form === "failed" ? "error" : ""

    leading: Rectangle {
        visible: root.form === "zone"
        width: root.form === "zone" ? 50 : 0
        height: root.form === "zone" ? 28 : 0
        radius: Metrics.radiusInner
        color: Theme.desktop

        LayoutPreview {
            anchors.fill: parent
            anchors.margins: 1
            windowColor: Theme.field
            windows: PlacementSamples.preview(root.zones, root.selected, false)
        }
    }

    trailing: Row {
        spacing: Metrics.space10

        Meter {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.form === "level"
            width: 120
            value: root.value
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.form === "level" && root.number !== ""
            text: root.number
            color: Theme.text
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }

        Chip {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.form === "state"
            text: root.on ? "On" : "Off"
            tone: root.on ? "accent" : "neutral"
        }
    }
}
