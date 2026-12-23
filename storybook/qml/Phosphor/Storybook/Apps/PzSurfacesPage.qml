// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Cursors

// The decoration of one kind of surface. The left column has the layers, in the order in which
// the app draws them. An open layer shows its preset and its parameters. The parameters are in
// groups, and the tabs select one group. The right column has the preview, which stays in view
// while the user changes a parameter.
Item {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property string tab
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    // "params" shows an open layer. "closed" shows only the list of layers. "empty" has no layer.
    readonly property bool open: variant !== "closed" && variant !== "empty"
    readonly property bool pointer: tab === "Pointer"
    readonly property string group: variant === "colors" ? "Colors" : "Shape"
    // The colors that the sample layer chose. They are content, so they name two different brand
    // colors.
    readonly property color _color: Theme.green
    readonly property color _secondColor: Theme.rose
    // The pointer has no layer until the user adds a pointer pack.
    readonly property var layers: variant === "empty" || pointer ? [] : [
        {
            "text": "Border",
            "on": true
        },
        {
            "text": "Glow",
            "on": true
        },
        {
            "text": "Soft shadow",
            "on": false
        }
    ]

    // The surfaces of each tab. The first one is the parent of the others.
    readonly property var surfaces: ({
            "Windows": ["All windows", "Tiled", "In a zone", "Floating"],
            "On-screen displays": ["On-screen display"],
            "Popups": ["All popups", "Window picker", "Drag selector", "Layout picker", "List of the shortcuts"],
            "Shell": ["All shell surfaces", "Panels", "Popups of the bar"],
            "Pointer": ["Pointer"]
        })[tab !== "" ? tab : "Windows"]

    implicitHeight: Math.max(left.height, right.height) + Metrics.gapSection + performance.implicitHeight

    Column {
        id: left

        width: 430
        spacing: Metrics.space12

        SettingGroup {
            width: parent.width
            visible: root.surfaces.length > 1

            SettingRow {
                text: "Surface"

                ComboBox {
                    width: 200
                    model: root.surfaces
                    Accessible.name: "Surface"
                }
            }
        }

        SettingGroup {
            width: parent.width
            visible: root.layers.length > 0

            Repeater {
                model: root.layers

                ExpandRow {
                    id: layer

                    required property int index
                    required property var modelData

                    text: modelData.text
                    expanded: index === 1 && root.open
                    movable: true

                    trailing: Row {
                        spacing: Metrics.space8

                        Switch {
                            anchors.verticalCenter: parent.verticalCenter
                            checked: layer.modelData.on
                            Accessible.name: layer.modelData.text
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Remove " + layer.modelData.text
                        }
                    }

                    SettingRow {
                        text: "Preset"
                        modified: root.variant === "changed"

                        Row {
                            spacing: Metrics.space8

                            ComboBox {
                                width: 150
                                model: ["No preset", "Soft halo", "Neon"]
                                currentIndex: 2
                                Accessible.name: "Preset"
                            }

                            IconButton {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "plus"
                                text: "Save as a new preset"
                            }
                        }
                    }

                    Item {
                        width: parent.width
                        height: Metrics.rowHeight

                        Rectangle {
                            width: parent.width
                            height: Metrics.lineWidth
                            color: Theme.line
                        }

                        Segmented {
                            anchors.verticalCenter: parent.verticalCenter
                            label: "Group of parameters"
                            options: [
                                {
                                    "value": "Shape",
                                    "text": "Shape"
                                },
                                {
                                    "value": "Colors",
                                    "text": "Colors"
                                },
                                {
                                    "value": "Motion",
                                    "text": "Motion"
                                }
                            ]
                            value: root.group
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space4

                            IconButton {
                                iconName: "sync"
                                text: "Make the values random"
                            }

                            IconButton {
                                iconName: "restart"
                                text: "Reset the parameters"
                            }
                        }
                    }

                    ParamRow {
                        visible: root.group === "Shape"
                        text: "Width"

                        Slider {
                            implicitWidth: 200
                            from: 0
                            to: 48
                            value: 18
                            suffix: "px"
                            Accessible.name: "Width"
                        }
                    }

                    ParamRow {
                        visible: root.group === "Shape"
                        text: "Softness"
                        locked: true

                        Slider {
                            implicitWidth: 200
                            from: 0
                            to: 1
                            stepSize: 0.01
                            value: 0.62
                            decimals: 2
                            Accessible.name: "Softness"
                        }
                    }

                    ParamRow {
                        visible: root.group === "Shape"
                        text: "Rings"

                        SpinBox {
                            from: 1
                            to: 8
                            value: 3
                            Accessible.name: "Rings"
                        }
                    }

                    ParamRow {
                        visible: root.group === "Shape"
                        text: "Inside the window"

                        Switch {
                            Accessible.name: "Inside the window"
                        }
                    }

                    ParamRow {
                        visible: root.group === "Colors"
                        text: "Color"

                        ColorButton {
                            text: "Color"
                            color: root._color
                        }
                    }

                    ParamRow {
                        visible: root.group === "Colors"
                        text: "Second color"
                        locked: true

                        ColorButton {
                            text: "Second color"
                            color: root._secondColor
                        }
                    }

                    ParamRow {
                        visible: root.group === "Colors"
                        text: "Use the accent color"

                        Switch {
                            Accessible.name: "Use the accent color"
                        }
                    }

                    ParamRow {
                        visible: root.group === "Colors"
                        text: "Blend"

                        ComboBox {
                            width: 150
                            model: ["Add", "Screen", "Normal"]
                            Accessible.name: "Blend"
                        }
                    }
                }
            }
        }

        EmptyState {
            width: parent.width
            visible: root.layers.length === 0
            iconName: "drop"
            text: root.pointer ? "No pack for the pointer" : "No pack for this surface"
        }

        Button {
            text: root.pointer ? "Add a pointer pack" : "Add a decoration pack"
        }
    }

    Column {
        id: right

        anchors.left: left.right
        anchors.leftMargin: Metrics.space20
        anchors.right: parent.right
        spacing: Metrics.space12

        // The preview. The app draws the real layers on a window that is an example.
        PreviewFrame {
            id: preview

            width: parent.width
            height: Math.round(width * 0.6)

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

            CursorGlyph {
                anchors.centerIn: parent
                visible: root.pointer
                size: 48
            }

            // The rings of the glow, from the largest to the smallest.
            Repeater {
                model: root.layers.length > 0 ? 3 : 0

                Rectangle {
                    required property int index

                    anchors.centerIn: sample
                    width: sample.width + (3 - index) * 12
                    height: sample.height + (3 - index) * 12
                    radius: sample.radius + (3 - index) * 6
                    color: Theme.tint(root.variant === "colors" ? root._color : Theme.accent, 0.1 + index * 0.08)
                }
            }

            Rectangle {
                id: sample

                anchors.centerIn: parent
                visible: !root.pointer
                width: parent.width * 0.56
                height: parent.height * 0.56
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: root.layers.length > 0 ? 2 : 0
                border.color: root.variant === "colors" ? root._color : Theme.accent

                Column {
                    x: Metrics.space12
                    y: Metrics.space12
                    spacing: Metrics.space6

                    Repeater {
                        model: [0.5, 0.8, 0.65]

                        Rectangle {
                            required property real modelData

                            width: (sample.width - 2 * Metrics.space12) * modelData
                            height: Metrics.space6
                            radius: height / 2
                            color: Theme.track
                        }
                    }
                }
            }
        }

        SettingGroup {
            width: parent.width
            visible: root.tab === "" || root.tab === "Windows"

            SettingRow {
                text: "Preview of the focused window"

                Switch {
                    checked: true
                    Accessible.name: "Preview of the focused window"
                }
            }
        }
    }

    SettingsPage {
        id: performance
        onOpened: name => root.opened(name)

        y: Math.max(left.height, right.height) + Metrics.gapSection
        width: parent.width
        page: "surfaces"
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }
}
