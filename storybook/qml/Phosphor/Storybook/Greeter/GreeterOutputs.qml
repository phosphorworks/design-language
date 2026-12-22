// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The greeter on more than one output. Each output is in its real position, as the compositor
// has them, and each has a scale of its own.
//
// The account and the bar are on one output: the output that has the pointer, and the main
// output at the start. Each other output shows the picture and the clock. The keys go to the
// field from each output, so a user never types into a screen that shows no field. Each output
// makes its layout for its own size in logical pixels. Thus a widget has the same size for the
// eye on each output, and an output in portrait gets a layout that fits it.
//
// Press an output. The account moves to it, as it does when the pointer moves there.
Item {
    id: root

    property bool fill: true
    property string layout: "centered"
    property string look: "dusk"
    // The size and the position are in logical pixels. `mode` is the mode and the scale.
    property var outputs: [
        {
            "name": "DP-2",
            "x": 0,
            "y": 0,
            "width": 720,
            "height": 1280,
            "mode": "1080 by 1920 at 150%, turned"
        },
        {
            "name": "DP-1",
            "x": 720,
            "y": 100,
            "width": 1920,
            "height": 1080,
            "mode": "1920 by 1080 at 100%"
        },
        {
            "name": "eDP-1",
            "x": 2640,
            "y": 380,
            "width": 1280,
            "height": 800,
            "mode": "2560 by 1600 at 200%"
        }
    ]
    property string current: "eDP-1"

    readonly property real _wide: Math.max(...outputs.map(output => output.x + output.width))
    readonly property real _high: Math.max(...outputs.map(output => output.y + output.height))
    readonly property real _caption: Metrics.lineLabel + Metrics.space8
    readonly property real _factor: Math.min((width - 2 * Metrics.pageMargin - (outputs.length - 1) * Metrics.gap) / _wide, (height - 2 * Metrics.pageMargin - _caption) / _high)

    GreeterPalette {
        id: lookPalette

        look: root.look
        animated: false
    }

    GreeterModel {
        id: greeterModel

        users: GreeterSamples.users
        animated: !Session.capture
    }

    Item {
        anchors.centerIn: parent
        width: root._wide * root._factor + (root.outputs.length - 1) * Metrics.gap
        height: root._high * root._factor + root._caption

        Repeater {
            model: root.outputs

            Item {
                id: output

                required property int index
                required property var modelData

                x: modelData.x * root._factor + index * Metrics.gap
                y: modelData.y * root._factor
                width: modelData.width * root._factor
                height: modelData.height * root._factor

                GreeterScreen {
                    id: screen

                    anchors.fill: parent
                    greeter: greeterModel
                    layout: root.layout
                    look: root.look
                    zoom: root._factor
                    active: output.modelData.name === root.current
                }

                // The glass is on the output that has the account. Theme gets the wash of that output.
                Binding {
                    target: lookPalette
                    property: "wash"
                    when: screen.active
                    value: screen.washNow
                }

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    border.width: Metrics.lineWidth
                    border.color: Theme.line
                }

                TapHandler {
                    enabled: output.modelData.name !== root.current
                    onTapped: {
                        greeterModel.panel = "";
                        root.current = output.modelData.name;
                    }
                }

                Text {
                    anchors.top: parent.bottom
                    anchors.topMargin: Metrics.space8
                    text: output.modelData.name + ", " + output.modelData.mode
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }
            }
        }
    }
}
