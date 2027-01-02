// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dialog that changes the curve of an animation. The graph is the largest part. The presets are
// small pictures of curves, so the user sees a curve before the selection.
Rectangle {
    id: root

    // "easing", "elastic" or "spring"
    property string variant: "easing"

    readonly property bool spring: variant === "spring"
    readonly property bool elastic: variant === "elastic"
    readonly property var presets: spring ? [
        {
            "text": "Snappy",
            "speed": 12,
            "damping": 0.8
        },
        {
            "text": "Smooth",
            "speed": 8,
            "damping": 1
        },
        {
            "text": "Bouncy",
            "speed": 10,
            "damping": 0.5
        }
    ] : [
        {
            "text": "Linear",
            "points": [0, 0, 1, 1]
        },
        {
            "text": "Gentle",
            "points": [0.61, 1, 0.88, 1]
        },
        {
            "text": "Standard",
            "points": [0.33, 1, 0.68, 1]
        },
        {
            "text": "Snappy",
            "points": [0.25, 1, 0.5, 1]
        },
        {
            "text": "Sharp",
            "points": [0.23, 1, 0.32, 1]
        },
        {
            "text": "Overshoot",
            "points": [0.18, 0.89, 0.32, 1.28]
        },
        {
            "text": "Elastic",
            "elastic": true
        }
    ]
    readonly property var userPresets: spring ? [
        {
            "text": "Slow landing",
            "speed": 6,
            "damping": 0.9
        }
    ] : [
        {
            "text": "Slow start",
            "points": [0.7, 0, 0.84, 0]
        },
        {
            "text": "Late overshoot",
            "points": [0.68, -0.2, 0.27, 1.4]
        }
    ]
    readonly property int currentPreset: spring ? 2 : elastic ? 6 : 5

    function springAt(speed, damping, time) {
        const t = time * 1.1;
        if (damping >= 1)
            return 1 - Math.exp(-speed * t) * (1 + speed * t);

        const rate = speed * Math.sqrt(1 - damping * damping);
        return 1 - Math.exp(-damping * speed * t) * (Math.cos(rate * t) + damping * speed / rate * Math.sin(rate * t));
    }

    function elasticAt(overshoot, period, time) {
        if (time <= 0 || time >= 1)
            return time <= 0 ? 0 : 1;

        return (overshoot - 1) * 2.5 * Math.pow(2, -10 * time) * Math.sin((time - period / 4) * 2 * Math.PI / period) + 1;
    }

    width: 600
    height: column.height + 2 * Metrics.space20
    radius: Metrics.radiusSurface
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Column {
        id: column

        x: Metrics.space20
        y: Metrics.space20
        width: parent.width - 2 * Metrics.space20
        spacing: Metrics.gapLoose

        Item {
            width: parent.width
            height: mode.height

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Curve for all windows"
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            Segmented {
                id: mode

                anchors.right: parent.right
                label: "Curve type"
                options: [
                    {
                        "value": "easing",
                        "text": "Easing"
                    },
                    {
                        "value": "spring",
                        "text": "Spring"
                    }
                ]
                value: root.spring ? "spring" : "easing"
            }
        }

        CurveEditor {
            id: graph

            width: parent.width
            height: 232
            x1: 0.18
            y1: 0.89
            x2: 0.32
            y2: 1.28
            low: root.spring ? -0.1 : -0.25
            high: root.spring ? 1.3 : 1.5
            samples: root.spring ? time => root.springAt(speed.value, damping.value, time) : root.elastic ? time => root.elasticAt(overshoot.value, period.value, time) : null
        }

        // The value of the curve as text, and a box that shows the motion.
        Item {
            width: parent.width
            height: Metrics.space20

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - formula.width - Metrics.space16
                height: Metrics.space4
                radius: height / 2
                color: Theme.track

                Rectangle {
                    x: parent.width * 0.72 - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: Metrics.space16
                    height: Metrics.space16
                    radius: Metrics.radiusInner
                    color: Theme.accent
                }
            }

            Text {
                id: formula

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.spring ? "spring(%1, %2)".arg(speed.value.toFixed(1)).arg(damping.value.toFixed(2)) : root.elastic ? "elastic-out(%1, %2)".arg(overshoot.value.toFixed(2)).arg(period.value.toFixed(2)) : "cubic-bezier(%1, %2, %3, %4)".arg(graph.x1.toFixed(2)).arg(graph.y1.toFixed(2)).arg(graph.x2.toFixed(2)).arg(graph.y2.toFixed(2))
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }
        }

        // The included presets, and below them the curves that the user saved.
        PresetStrip {
            id: includedStrip

            label: "Preset"
            current: root.currentPreset
            model: root.presets
            onPicked: userStrip.current = -1
        }

        Column {
            width: parent.width
            spacing: Metrics.space8

            Text {
                text: "Mine"
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            PresetStrip {
                id: userStrip

                label: "Mine"
                model: root.userPresets
                onPicked: includedStrip.current = -1
            }
        }

        SettingGroup {
            width: parent.width

            SettingRow {
                visible: !root.spring
                text: "Direction"

                Segmented {
                    label: "Direction"
                    options: [
                        {
                            "value": "in",
                            "text": "In"
                        },
                        {
                            "value": "out",
                            "text": "Out"
                        },
                        {
                            "value": "both",
                            "text": "In and out"
                        }
                    ]
                    value: "out"
                }
            }

            SettingRow {
                visible: !root.spring
                text: "Duration"

                Slider {
                    from: 50
                    to: 2000
                    stepSize: 10
                    value: 240
                    suffix: "ms"
                    Accessible.name: "Duration"
                }
            }

            SettingRow {
                visible: root.elastic
                text: "Overshoot"

                Slider {
                    id: overshoot

                    from: 1
                    to: 2
                    stepSize: 0.05
                    value: 1.4
                    format: value => "+" + Math.round((value - 1) * 100) + "%"
                    Accessible.name: "Overshoot"
                }
            }

            SettingRow {
                visible: root.elastic
                text: "Period"

                Slider {
                    id: period

                    from: 0.1
                    to: 1
                    stepSize: 0.05
                    value: 0.3
                    decimals: 2
                    Accessible.name: "Period"
                }
            }

            SettingRow {
                visible: root.spring
                text: "Speed"

                Slider {
                    id: speed

                    from: 1
                    to: 40
                    stepSize: 0.5
                    value: 10
                    decimals: 1
                    Accessible.name: "Speed"
                }
            }

            SettingRow {
                visible: root.spring
                text: "Damping"

                Slider {
                    id: damping

                    from: 0.1
                    to: 4
                    stepSize: 0.05
                    value: 0.5
                    decimals: 2
                    Accessible.name: "Damping"
                }
            }
        }

        Item {
            width: parent.width
            height: apply.height

            Button {
                flat: true
                text: "Save as preset"
            }

            Row {
                anchors.right: parent.right
                spacing: Metrics.gap

                Button {
                    flat: true
                    text: "Cancel"
                }

                Button {
                    id: apply

                    highlighted: true
                    text: "Apply"
                }
            }
        }
    }

    component PresetStrip: PickerStrip {
        delegate: CurveEditor {
            width: root.spring ? 96 : 62
            height: 40
            plain: true
            low: -0.3
            high: 1.4
            color: parent.selected ? Theme.accent : Theme.muted
            x1: parent.modelData.points?.[0] ?? 0
            y1: parent.modelData.points?.[1] ?? 0
            x2: parent.modelData.points?.[2] ?? 1
            y2: parent.modelData.points?.[3] ?? 1
            samples: parent.modelData.speed !== undefined ? time => root.springAt(parent.modelData.speed, parent.modelData.damping, time) : parent.modelData.elastic === true ? time => root.elasticAt(1.4, 0.3, time) : null
        }
    }
}
