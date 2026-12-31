// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// One pack of the library. The left column tells what the pack is and has its parameters. The
// right column has the preview. A change in this dialog is a test: the app does not keep it.
DialogCard {
    id: root

    property string variant

    width: 760
    title: "Glitch"
    acceptText: "Close"
    rejectText: ""

    tools: Row {
        spacing: Metrics.space8

        ComboBox {
            width: 150
            model: ["No preset", "Soft", "Hard"]
            currentIndex: 1
            Accessible.name: "Preset"
        }

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "plus"
            text: "Save as new preset"
        }
    }

    Item {
        width: parent.width
        height: Math.max(info.height, side.height)

        Column {
            id: info

            width: parent.width - side.width - Metrics.space20
            spacing: Metrics.space12

            Row {
                spacing: Metrics.space8

                Chip {
                    text: "Appearance"
                }

                Chip {
                    text: "In use"
                    iconName: "check"
                    tone: "accent"
                }
            }

            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                text: "The window breaks into lines that move to the side."
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
                lineHeight: Metrics.lineBody
                lineHeightMode: Text.FixedHeight
            }

            Text {
                text: "PlasmaZones, version 1.0. Used by Windows, closed."
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            SettingGroup {
                width: parent.width

                // Each row keeps the place of the reset button, so its name does not move or get shorter after a change.
                ParamRow {
                    text: "Strength"
                    modified: true
                    reservesReset: true

                    Slider {
                        implicitWidth: 130 + leftInset + rightInset
                        from: 0
                        to: 1
                        stepSize: 0.01
                        value: 0.35
                        decimals: 2
                        Accessible.name: "Strength"
                    }
                }

                ParamRow {
                    text: "Lines"
                    locked: true
                    reservesReset: true

                    SpinBox {
                        from: 2
                        to: 64
                        value: 24
                        Accessible.name: "Lines"
                    }
                }

                ParamRow {
                    text: "Edge color"
                    reservesReset: true

                    ColorButton {
                        color: Theme.accent
                    }
                }
            }
        }

        Column {
            id: side

            anchors.right: parent.right
            width: 300
            spacing: Metrics.space12

            PreviewFrame {
                width: parent.width
                height: 170
                status: root.variant === "error" ? "error" : "ready"
                text: root.variant === "error" ? "The shader of this pack did not compile" : ""

                gradient: Gradient {
                    orientation: Gradient.Horizontal

                    GradientStop {
                        position: 0
                        color: Theme.tint(Theme.accent, 0.55)
                    }

                    GradientStop {
                        position: 1
                        color: Theme.tint(Theme.accent, 0.35)
                    }
                }

                // The window, in lines that are not in one position.
                Repeater {
                    model: 9

                    Rectangle {
                        required property int index

                        x: parent.width * 0.22 + [0, 6, -4, 10, -8, 3, 12, -2, 5][index]
                        y: parent.height * 0.2 + index * (parent.height * 0.6 / 9)
                        width: parent.width * 0.56
                        height: parent.height * 0.6 / 9 - 1
                        color: Theme.surface
                        opacity: 1 - index * 0.06
                    }
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "A window opens, goes down, comes back and closes"
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }
        }
    }
}
