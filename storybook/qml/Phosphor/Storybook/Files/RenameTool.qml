// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The tool that changes the names of the marked files in one step. The left side has the rule,
// and the right side shows each name before and after the change. The list is the preview: it
// changes while the user types.
//
// A new name that two files get, or that is in the folder, has the danger color, and the button
// is off. `clash` shows that state.
Rectangle {
    id: root

    property bool clash: false
    property var names: ["screenshot-bar.png", "screenshot-dock.png", "screenshot-osd.png", "screenshot-picker.png"]

    readonly property var result: names.map((name, index) => clash && index > 1 ? "phosphor-03.png" : "phosphor-" + String(index + 1).padStart(2, "0") + ".png")

    width: 860
    height: column.height + 2 * Metrics.space20
    radius: Metrics.radiusSurface
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
    }

    Column {
        id: column

        x: Metrics.space20
        y: Metrics.space20
        width: parent.width - 2 * Metrics.space20
        spacing: Metrics.gapLoose

        Text {
            text: "Rename " + root.names.length + " files"
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textHeading
            font.weight: Metrics.weightStrong
        }

        Row {
            width: parent.width
            spacing: Metrics.space16

            Column {
                id: rule

                width: 380
                spacing: Metrics.gapLoose

                SettingGroup {
                    width: parent.width

                    SettingRow {
                        text: "Name"

                        TextField {
                            width: 210
                            text: "phosphor-[C]"
                            font.family: Metrics.fontMono
                            Accessible.name: "Rule for the name"
                        }
                    }

                    SettingRow {
                        text: "Extension"

                        TextField {
                            width: 210
                            text: "[E]"
                            font.family: Metrics.fontMono
                            Accessible.name: "Rule for the extension"
                        }
                    }

                    SettingRow {
                        text: "Letters"

                        Segmented {
                            label: "Case of the letters"
                            options: ["Keep", "Lower", "Upper"].map(name => ({
                                        "value": name,
                                        "text": name
                                    }))
                            value: "Keep"
                        }
                    }
                }

                SettingGroup {
                    width: parent.width

                    SettingRow {
                        text: "Counter from"

                        SpinBox {
                            from: 0
                            to: 9999
                            value: 1
                            Accessible.name: "First number of the counter"
                        }
                    }

                    SettingRow {
                        text: "Digits"

                        SpinBox {
                            from: 1
                            to: 6
                            value: 2
                            Accessible.name: "Digits of the counter"
                        }
                    }
                }

                // The parts that a rule can use. A press puts the part into the field.
                Flow {
                    width: parent.width
                    spacing: Metrics.space6

                    Repeater {
                        model: [["[N]", "Name"], ["[E]", "Extension"], ["[C]", "Counter"], ["[D]", "Date"], ["[P]", "Folder"]]

                        Row {
                            id: part

                            required property var modelData

                            spacing: Metrics.space4

                            Keycap {
                                text: part.modelData[0]
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                rightPadding: Metrics.space8
                                text: part.modelData[1]
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width - rule.width - parent.spacing
                height: rule.height
                radius: Metrics.radiusCard
                color: Theme.card
                clip: true

                Column {
                    x: Metrics.space8
                    y: Metrics.space8
                    width: parent.width - 2 * Metrics.space8

                    Repeater {
                        model: root.names

                        Item {
                            id: change

                            required property int index
                            required property string modelData
                            readonly property bool bad: root.clash && index > 1

                            width: parent.width
                            height: Metrics.controlHeight

                            Text {
                                x: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width / 2 - Metrics.space20
                                elide: Text.ElideMiddle
                                text: change.modelData
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }

                            Icon {
                                x: parent.width / 2 - width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                name: change.bad ? "warning" : "arrowRight"
                                size: Metrics.iconSmall
                                color: change.bad ? Theme.danger : Theme.muted
                            }

                            Text {
                                x: parent.width / 2 + Metrics.space16
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width / 2 - Metrics.space20
                                elide: Text.ElideMiddle
                                text: root.result[change.index]
                                color: change.bad ? Theme.danger : Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: accept.height

            Row {
                anchors.right: parent.right
                spacing: Metrics.gap

                Button {
                    flat: true
                    text: "Cancel"
                }

                Button {
                    id: accept

                    highlighted: enabled
                    enabled: !root.clash
                    text: "Rename"
                }
            }
        }
    }
}
