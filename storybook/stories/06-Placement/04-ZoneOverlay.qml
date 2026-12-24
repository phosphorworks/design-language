// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Placement
import Phosphor.Storybook.Shell

// The zones on the screen while the user moves a window. The frames take no input. The zone
// below the pointer has the accent color. The user can change the colors, and a shader pack can
// draw the zones. These are the frames when the user changed nothing.
Story {
    Variant {
        name: "The zone below the pointer gets the window"

        ScreenScene {
            id: drag

            focused: -1

            Repeater {
                model: PlacementSamples.layout("main").zones

                ZoneFrame {
                    required property int index
                    required property var modelData
                    readonly property rect place: PlacementSamples.frame(modelData, drag.width, drag.height)

                    x: place.x
                    y: place.y
                    width: place.width
                    height: place.height
                    label: index + 1
                    active: index === 0
                }
            }
        }
    }

    Variant {
        name: "A window between two zones gets the two. A zone can have a name."

        ScreenScene {
            id: span

            zones: PlacementSamples.layout("halves").zones
            focused: -1

            Repeater {
                model: PlacementSamples.layout("columns").zones

                ZoneFrame {
                    required property int index
                    required property var modelData
                    readonly property rect place: PlacementSamples.frame(modelData, span.width, span.height)

                    x: place.x
                    y: place.y
                    width: place.width
                    height: place.height
                    label: index + 1
                    text: ["Code", "Web", "Chat"][index]
                    active: index < 2
                }
            }
        }
    }

    Variant {
        name: "The small form: a picture of the layout in each zone, and no frame"

        ScreenScene {
            id: small

            zones: PlacementSamples.layout("grid").zones

            Repeater {
                model: PlacementSamples.layout("grid").zones

                Rectangle {
                    required property int index
                    required property var modelData
                    readonly property rect place: PlacementSamples.frame(modelData, small.width, small.height)

                    x: place.x + (place.width - width) / 2
                    y: place.y + (place.height - height) / 2
                    width: 132
                    height: 78
                    radius: Metrics.radiusControl
                    color: Theme.shellSurface
                    border.width: Metrics.lineWidth
                    border.color: Theme.line

                    LayoutPreview {
                        anchors.fill: parent
                        anchors.margins: Metrics.space6
                        windowColor: Theme.field
                        windows: PlacementSamples.preview(PlacementSamples.layout("grid").zones, index === 1 ? [2] : [], true)
                    }
                }
            }
        }
    }

    Variant {
        name: "The place of a window in a strip. It has no number."

        ScreenScene {
            id: strip

            zones: [[0, 0, 0.36, 1], [0.36, 0, 0.36, 1], [0.72, 0, 0.36, 1]]
            focused: -1

            ZoneFrame {
                readonly property rect place: PlacementSamples.frame([0.36, 0.5, 0.36, 0.5], strip.width, strip.height)

                x: place.x
                y: place.y
                width: place.width
                height: place.height
                radius: Metrics.radiusControl
                active: true
            }
        }
    }

    Variant {
        name: "The shader of the zones did not load. The frames show, and a message gives the reason."

        ScreenScene {
            id: broken

            zones: PlacementSamples.layout("halves").zones
            focused: -1

            Repeater {
                model: PlacementSamples.layout("halves").zones

                ZoneFrame {
                    required property int index
                    required property var modelData
                    readonly property rect place: PlacementSamples.frame(modelData, broken.width, broken.height)

                    x: place.x
                    y: place.y
                    width: place.width
                    height: place.height
                    label: index + 1
                }
            }

            FeedbackOsd {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Metrics.space24 * 2
                form: "failed"
                iconName: "warning"
                text: "The shader Neon grid did not load."
            }
        }
    }
}
