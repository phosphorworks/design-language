// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The properties of the selected zone. The card opens from the action in the row of the zone, and
// it stays next to the zone. It has two groups, and the tabs select one.
//
// `zone` is { x, y, w, h, name } with the geometry from 0 to 1. `screen` is the size of the screen
// in pixels, for a zone with a fixed size. With `many`, more than one zone is selected: the card
// then has only the colors, which it sets for each of them.
Rectangle {
    id: root

    property var zone: ({})
    property int number: 1
    property size screen: Qt.size(2560, 1440)
    property string tab: "zone"
    property bool many: false
    property bool fixed: false
    property bool ownColors: false
    // The color whose picker is open, from 0. The stories set it: in the app, a press of the
    // color opens the picker. `pickerLeft` puts the picker at the left of the card.
    property int picking: -1
    property bool pickerLeft: false

    readonly property string _tab: many ? "colors" : tab
    // The colors that the sample zone chose: highlight, inactive and border. They are content, so
    // they name three different brand colors.
    readonly property list<color> _ownColors: [Theme.purple, Theme.blue, Theme.amber]

    function _value(share: real, total: real): int {
        return Math.round(fixed ? share * total : share * 100);
    }

    // A size in pixels has more digits, so the card is wider for it.
    width: fixed ? 400 : 348
    height: column.height + 2 * Metrics.space12
    radius: Metrics.radiusSurface
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Loader {
        x: root.pickerLeft ? -width - Metrics.space8 : root.width + Metrics.space8
        y: Metrics.space12
        active: root.picking >= 0 && root.ownColors && root._tab === "colors"

        sourceComponent: ColorPicker {
            color: root._ownColors[root.picking] ?? root._ownColors[0]
        }
    }

    // The card takes the presses, so that a press does not go to the zone below it.
    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
    }

    Column {
        id: column

        x: Metrics.space12
        y: Metrics.space12
        width: parent.width - 2 * Metrics.space12
        spacing: Metrics.space12

        Segmented {
            visible: !root.many
            label: "Group of properties"
            options: [
                {
                    "value": "zone",
                    "text": "Zone"
                },
                {
                    "value": "colors",
                    "text": "Colors"
                }
            ]
            value: root.tab
            onPicked: value => root.tab = value
        }

        SettingGroup {
            width: parent.width
            visible: root._tab === "zone"

            SettingRow {
                text: "Name"

                TextField {
                    width: 180
                    text: root.zone.name ?? ""
                    placeholderText: "No name"
                    Accessible.name: "Name"
                }
            }

            SettingRow {
                text: "Number"

                SpinBox {
                    from: 1
                    to: 99
                    value: root.number
                    Accessible.name: "Number"
                }
            }

            SettingRow {
                text: "Unit"

                Segmented {
                    label: "Unit of the size"
                    options: [
                        {
                            "value": false,
                            "text": "Share"
                        },
                        {
                            "value": true,
                            "text": "Pixels"
                        }
                    ]
                    value: root.fixed
                    onPicked: value => root.fixed = value
                }
            }

            SettingRow {
                text: "Position"

                Row {
                    spacing: Metrics.space6

                    SpinBox {
                        to: root.fixed ? root.screen.width : 100
                        value: root._value(root.zone.x ?? 0, root.screen.width)
                        suffix: root.fixed ? "px" : "%"
                        Accessible.name: "Left"
                    }

                    SpinBox {
                        to: root.fixed ? root.screen.height : 100
                        value: root._value(root.zone.y ?? 0, root.screen.height)
                        suffix: root.fixed ? "px" : "%"
                        Accessible.name: "Top"
                    }
                }
            }

            SettingRow {
                text: "Size"

                Row {
                    spacing: Metrics.space6

                    SpinBox {
                        to: root.fixed ? root.screen.width : 100
                        value: root._value(root.zone.w ?? 0, root.screen.width)
                        suffix: root.fixed ? "px" : "%"
                        Accessible.name: "Width"
                    }

                    SpinBox {
                        to: root.fixed ? root.screen.height : 100
                        value: root._value(root.zone.h ?? 0, root.screen.height)
                        suffix: root.fixed ? "px" : "%"
                        Accessible.name: "Height"
                    }
                }
            }

            SettingRow {
                text: "Overlay"

                Segmented {
                    label: "Overlay of the zone"
                    options: ["Layout", "Full", "Compact"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "Layout"
                }
            }
        }

        SettingGroup {
            width: parent.width
            visible: root._tab === "colors"

            SettingRow {
                text: "Own colors"

                Switch {
                    checked: root.ownColors
                    Accessible.name: "Own colors"
                    onToggled: root.ownColors = checked
                }
            }

            Repeater {
                model: root.ownColors ? [["Highlight", root._ownColors[0]], ["Inactive", root._ownColors[1]], ["Border", root._ownColors[2]]] : []

                SettingRow {
                    required property var modelData

                    text: modelData[0]

                    ColorButton {
                        color: parent.parent.modelData[1]
                    }
                }
            }

            Repeater {
                model: root.ownColors ? [["Opacity with a window", 30], ["Opacity with no window", 12]] : []

                SettingRow {
                    required property var modelData

                    text: modelData[0]

                    Slider {
                        implicitWidth: 120
                        from: 0
                        to: 100
                        value: parent.parent.modelData[1]
                        suffix: "%"
                        Accessible.name: parent.parent.modelData[0]
                    }
                }
            }

            Repeater {
                model: root.ownColors ? [["Border width", 2], ["Corner radius", 14]] : []

                SettingRow {
                    required property var modelData

                    text: modelData[0]

                    SpinBox {
                        to: 64
                        value: parent.parent.modelData[1]
                        suffix: "px"
                        Accessible.name: parent.parent.modelData[0]
                    }
                }
            }
        }
    }
}
