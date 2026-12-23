// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The overlay that shows the zones during a drag. The first tab is its look. The second tab
// gives one layout an effect of its own: a layout uses the effect of all layouts until the user
// changes it.
Column {
    id: root

    property string variant
    property string tab

    readonly property bool layouts: tab === "Layouts"

    spacing: Metrics.gapSection

    // The picture of the overlay, above the group that changes it.
    PreviewFrame {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 132
        visible: !root.layouts

        Row {
            anchors.centerIn: parent
            spacing: Metrics.space6

            Repeater {
                model: 3

                Rectangle {
                    required property int index

                    width: index === 1 ? 150 : 96
                    height: 96
                    radius: Metrics.radiusControl
                    color: Theme.tint(Theme.accent, index === 1 ? 0.45 : 0.14)
                    border.width: 2
                    border.color: Theme.tint(Theme.accent, index === 1 ? 1 : 0.5)

                    Text {
                        anchors.centerIn: parent
                        text: parent.index + 1
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textTitle
                        font.weight: Metrics.weightStrong
                    }
                }
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: !root.layouts

        SettingRow {
            text: "Color of the zone below the window"

            ColorButton {
                text: "Color of the zone below the window"
                automatic: true
            }
        }

        SettingRow {
            text: "Opacity of the other zones"

            Slider {
                from: 0
                to: 100
                value: 14
                suffix: "%"
                Accessible.name: "Opacity of the other zones"
            }
        }

        SettingRow {
            text: "Width of the border"

            Slider {
                from: 0
                to: 10
                value: 2
                suffix: "px"
                Accessible.name: "Width of the border"
            }
        }

        SettingRow {
            text: "Numbers of the zones"

            Switch {
                checked: true
                Accessible.name: "Numbers of the zones"
            }
        }

        SettingRow {
            text: "Font of the numbers"

            Button {
                text: "Noto Sans Medium, 28 px"
                Accessible.name: "Font of the numbers"
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.layouts
        text: "All layouts"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Effect"

                ComboBox {
                    width: 180
                    model: ["No effect", "Soft glass", "Sonic ripple", "Neon grid"]
                    currentIndex: 1
                    Accessible.name: "Effect"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.layouts
        text: "Layouts"

        SettingGroup {
            width: parent.width

            Repeater {
                model: ["Columns", "Main and side", "Grid", "Wide center"]

                ExpandRow {
                    id: layout

                    required property int index
                    required property string modelData
                    readonly property bool own: index === 1

                    text: modelData
                    expanded: own

                    trailing: Text {
                        text: layout.own ? "Sonic ripple" : "Same as all layouts"
                        color: layout.own ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    SettingRow {
                        text: "Effect"
                        modified: true

                        ComboBox {
                            width: 180
                            model: ["No effect", "Soft glass", "Sonic ripple", "Neon grid"]
                            currentIndex: 2
                            Accessible.name: "Effect"
                        }
                    }

                    ParamRow {
                        text: "Rings"

                        SpinBox {
                            from: 8
                            to: 48
                            value: 24
                            Accessible.name: "Rings"
                        }
                    }

                    ParamRow {
                        text: "Color"

                        ColorButton {
                            text: "Color"
                            color: Theme.accent
                        }
                    }
                }
            }
        }
    }
}
