// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// ResizeHandles puts corner dots and side pills on an item edge. The item applies the delta from
// moved so the app enforces its own minimum size and snap stops.
Story {
    Variant {
        name: "All handles: four corners and four sides"

        Item {
            width: 240
            height: 150

            ZoneFrame {
                anchors.fill: parent
                anchors.margins: Metrics.space12
                active: true

                ResizeHandles {}
            }
        }
    }

    Variant {
        name: "Active handle highlighted"

        Item {
            width: 240
            height: 150

            ZoneFrame {
                anchors.fill: parent
                anchors.margins: Metrics.space12
                active: true

                ResizeHandles {
                    current: "bottomRight"
                }
            }
        }
    }

    Variant {
        name: "Corners only and sides only"

        Row {
            spacing: Metrics.gapSection

            Item {
                width: 190
                height: 130

                ZoneFrame {
                    anchors.fill: parent
                    anchors.margins: Metrics.space12
                    active: true

                    ResizeHandles {
                        sides: false
                    }
                }
            }

            Item {
                width: 190
                height: 130

                ZoneFrame {
                    anchors.fill: parent
                    anchors.margins: Metrics.space12
                    active: true

                    ResizeHandles {
                        corners: false
                        color: Theme.target
                    }
                }
            }
        }
    }

    Variant {
        name: "Narrow item: side handles hide below 64 px"

        Item {
            width: 84
            height: 130

            ZoneFrame {
                anchors.fill: parent
                anchors.margins: Metrics.space12
                active: true

                ResizeHandles {}
            }
        }
    }

    Variant {
        name: "Interactive: drag any handle to resize the frame"

        Rectangle {
            id: resizeStage

            width: 340
            height: 200
            radius: Metrics.radiusCard
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            ZoneFrame {
                id: resizable

                x: 70
                y: 44
                width: 190
                height: 112
                active: true

                Text {
                    anchors.centerIn: parent
                    text: Math.round(resizable.width) + " × " + Math.round(resizable.height)
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                ResizeHandles {
                    onMoved: (handle, dx, dy) => {
                        const minW = 72;
                        const minH = 56;
                        const margin = Metrics.space16;
                        if (handle.includes("Right") || handle === "right")
                            resizable.width = Math.max(minW, Math.min(resizeStage.width - resizable.x - margin, resizable.width + dx));
                        if (handle.includes("Left") || handle === "left") {
                            const rightEdge = resizable.x + resizable.width;
                            const nextX = Math.max(margin, Math.min(rightEdge - minW, resizable.x + dx));
                            resizable.x = nextX;
                            resizable.width = rightEdge - nextX;
                        }
                        if (handle.includes("bottom"))
                            resizable.height = Math.max(minH, Math.min(resizeStage.height - resizable.y - margin, resizable.height + dy));
                        if (handle.includes("top")) {
                            const bottomEdge = resizable.y + resizable.height;
                            const nextY = Math.max(margin, Math.min(bottomEdge - minH, resizable.y + dy));
                            resizable.y = nextY;
                            resizable.height = bottomEdge - nextY;
                        }
                    }
                }
            }
        }
    }
}
