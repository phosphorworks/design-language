// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Snap assist: after the user puts a window in a zone, each empty zone shows the windows that
// can fill it. The user selects one window for a zone. The shade is below, and a press on the
// shade closes the surface.
//
// `zones` are the empty zones, and `windows` are the windows that the user can take. `hover` is
// the window below the pointer, as [zone, window], each from 0.
Item {
    id: root

    property var zones: []
    property var windows: PlacementSamples.windows.slice(1, 4)
    property var hover: [0, 1]

    Repeater {
        model: root.zones

        ZoneFrame {
            id: frame

            required property int index
            required property var modelData
            readonly property rect place: PlacementSamples.frame(modelData, root.width, root.height)
            // A small zone shows smaller pictures.
            readonly property real thumb: Math.max(96, Math.min(168, (width - 2 * Metrics.space16 - (root.windows.length - 1) * Metrics.space12) / Math.min(root.windows.length, width > height ? 3 : 2)))

            x: place.x
            y: place.y
            width: place.width
            height: place.height
            radius: Metrics.radiusControl

            Flow {
                anchors.centerIn: parent
                width: Math.min(parent.width - 2 * Metrics.space16, root.windows.length * (frame.thumb + Metrics.space12))
                spacing: Metrics.space12

                Repeater {
                    model: root.windows

                    WindowThumb {
                        required property int index
                        required property var modelData

                        width: frame.thumb
                        height: Math.round(width * 0.62) + Metrics.lineRow + Metrics.space8
                        text: modelData.title
                        iconName: modelData.icon
                        // The mockup has no pointer, so it shows the state of one window.
                        down: frame.index === root.hover[0] && index === root.hover[1]
                    }
                }
            }
        }
    }
}
