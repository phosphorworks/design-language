// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The chip of the media in the bar: the cover of the track and small bars of its sound. The bars
// become low and stop while the track is paused. With `bars` off, only the cover shows, for a bar
// with little space. With nothing to play, the bar has no media chip.
BarChip {
    id: chip

    property url art: Qt.resolvedUrl("../../../../assets/cover-awake.jpg")
    property color tone: Theme.accent
    property bool playing: true
    property bool bars: true

    // The width without the small bars, and the width that they add.
    readonly property real coverWidth: cover.width + 2 * Metrics.space10
    readonly property real barsWidth: Metrics.iconGap + visualizer.width

    text: "Media"

    Artwork {
        id: cover

        anchors.verticalCenter: parent.verticalCenter
        size: 20
        radius: Metrics.radiusInner
        source: chip.art
        tone: chip.tone
        asynchronous: !Session.capture
    }

    Visualizer {
        id: visualizer

        anchors.verticalCenter: parent.verticalCenter
        visible: chip.bars
        width: 44
        height: 16
        count: 10
        running: chip.playing
        animated: !Session.capture
    }
}
