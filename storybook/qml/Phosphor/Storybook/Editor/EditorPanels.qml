// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Placement

// The panels of the editor. Each of them opens from its control in the bar, as one shape with the
// bar. `panel` is the panel that shows: "screens", "templates", "snap", "settings", "show", "more"
// or "keys". With `template`, the editor has a template of a scrolling strip, and "settings" has
// the settings of the template.
Item {
    id: root

    property string panel
    property bool template: false
    property string screen: "DP-1"
    property bool eachSide: false
    // The screens that the editor can go to. A screen that the user divided shows its parts.
    property var screens: [
        {
            "name": "DP-1",
            "x": 0,
            "y": 0,
            "width": 2560,
            "height": 1440
        },
        {
            "name": "DP-2",
            "x": 2560,
            "y": 180,
            "width": 1920,
            "height": 1080
        }
    ]
    // The editor can export only a layout that is in a file.
    property bool saved: true
    // A template that comes with the app. A change makes a copy for the user.
    property bool builtIn: false
    // How a later column gets its width, and the width presets of the template.
    property string widthMode: "Share"
    property var widths: [33, 50, 67]

    signal picked(string id)
    signal opened(string panel)

    // Only the panel that shows exists. A panel that is closed costs nothing.
    readonly property Component _current: panel === "screens" ? screens : panel === "templates" ? templates : panel === "snap" ? snap : panel === "settings" ? (template ? strip : settings) : panel === "show" ? show : panel === "more" ? more : panel === "keys" ? keys : null
    readonly property var _starts: [
        {
            "name": "Columns 2",
            "zones": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]]
        },
        {
            "name": "Columns 3",
            "zones": [[0, 0, 1 / 3, 1], [1 / 3, 0, 1 / 3, 1], [2 / 3, 0, 1 / 3, 1]]
        },
        {
            "name": "Rows 2",
            "zones": [[0, 0, 1, 0.5], [0, 0.5, 1, 0.5]]
        },
        {
            "name": "Grid 2 x 2",
            "zones": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
        },
        {
            "name": "Grid 3 x 2",
            "zones": [[0, 0, 1 / 3, 0.5], [1 / 3, 0, 1 / 3, 0.5], [2 / 3, 0, 1 / 3, 0.5], [0, 0.5, 1 / 3, 0.5], [1 / 3, 0.5, 1 / 3, 0.5], [2 / 3, 0.5, 1 / 3, 0.5]]
        },
        {
            "name": "Priority",
            "zones": [[0, 0, 0.6, 1], [0.6, 0, 0.4, 0.5], [0.6, 0.5, 0.4, 0.5]]
        },
        {
            "name": "Focus",
            "zones": [[0, 0, 0.2, 1], [0.2, 0, 0.6, 1], [0.8, 0, 0.2, 1]]
        }
    ]
    readonly property var _keys: [["Add a zone", ["Double click"]], ["Select more zones", ["Ctrl", "Click"]], ["Select with a frame", ["Alt", "Drag"]], ["Move with no stop", ["Shift", "Drag"]], ["Save", ["Ctrl", "S"]], ["Close", ["Esc"]], ["Undo", ["Ctrl", "Z"]], ["Redo", ["Ctrl", "Shift", "Z"]], ["Select all zones", ["Ctrl", "A"]], ["Next zone", ["Ctrl", "Tab"]], ["Move the zone", ["Arrows"]], ["Change the size", ["Shift", "Arrows"]], ["Split right", ["Ctrl", "Shift", "H"]], ["Split down", ["Ctrl", "Alt", "V"]], ["Fill the free space", ["Ctrl", "Shift", "F"]], ["Duplicate", ["Ctrl", "D"]], ["Delete", ["Del"]], ["Hide the bar", ["F11"]]]

    width: slot.item ? slot.item.width : 0
    implicitHeight: slot.item ? slot.item.height : 0

    Loader {
        id: slot

        sourceComponent: root._current
    }

    // A press on the panel stays in the panel, and the panel stays open.
    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
    }

    // The screen that the editor is on. A layout can be different on each screen.
    Component {
        id: screens

        Item {
            width: 380
            height: map.height + 2 * Metrics.pad

            ScreenMap {
                id: map

                x: Metrics.pad
                y: Metrics.pad
                width: parent.width - 2 * Metrics.pad
                height: 150
                label: "Screen of the editor"
                current: root.screen
                screens: root.screens
                onPicked: name => root.screen = name
            }
        }
    }

    // A set of zones to start from. Each of them is a picture.
    Component {
        id: templates

        Item {
            width: cards.width + 2 * Metrics.pad
            height: cards.height + 2 * Metrics.pad

            Grid {
                id: cards

                x: Metrics.pad
                y: Metrics.pad
                columns: 4
                spacing: Metrics.gap

                Repeater {
                    model: root._starts

                    LayoutCard {
                        required property var modelData

                        previewWidth: 116
                        text: modelData.name
                        zones: PlacementSamples.preview(modelData.zones, [], false)
                        onClicked: root.picked(modelData.name)
                    }
                }
            }
        }
    }

    // The positions that a zone stops at during a move.
    Component {
        id: snap

        Column {
            width: 360
            padding: Metrics.pad
            spacing: Metrics.gapLoose

            SettingGroup {
                width: parent.width - 2 * Metrics.pad

                SettingRow {
                    text: "Edges of zones"

                    Switch {
                        checked: true
                        Accessible.name: "Edges of zones"
                    }
                }

                SettingRow {
                    text: "Grid"

                    Switch {
                        id: gridSwitch

                        checked: true
                        Accessible.name: "Grid"
                    }
                }

                SettingRow {
                    text: "Step across"
                    enabled: gridSwitch.checked

                    Slider {
                        implicitWidth: 130
                        from: 1
                        to: 50
                        value: 10
                        suffix: "%"
                        Accessible.name: "Step across"
                    }
                }

                SettingRow {
                    text: "Step down"
                    enabled: gridSwitch.checked

                    Slider {
                        implicitWidth: 130
                        from: 1
                        to: 50
                        value: 10
                        suffix: "%"
                        Accessible.name: "Step down"
                    }
                }

                SettingRow {
                    text: "Grid lines"
                    enabled: gridSwitch.checked

                    Switch {
                        checked: true
                        Accessible.name: "Grid lines"
                    }
                }
            }
        }
    }

    // The settings of this layout only. A row that is different from the settings of all layouts
    // shows the button that puts the value back.
    Component {
        id: settings

        Column {
            width: 440
            padding: Metrics.pad
            spacing: Metrics.gapLoose

            SettingGroup {
                width: parent.width - 2 * Metrics.pad

                SettingRow {
                    text: "Gap between zones"
                    modified: true

                    SpinBox {
                        to: 64
                        value: 12
                        suffix: "px"
                        Accessible.name: "Gap between zones"
                    }
                }

                SettingRow {
                    text: "Gap at the edges"
                    visible: !root.eachSide

                    SpinBox {
                        to: 64
                        value: 8
                        suffix: "px"
                        Accessible.name: "Gap at the edges"
                    }
                }

                SettingRow {
                    text: "A gap for each edge"

                    Switch {
                        checked: root.eachSide
                        Accessible.name: "A gap for each edge"
                        onToggled: root.eachSide = checked
                    }
                }

                Repeater {
                    model: root.eachSide ? ["Top", "Bottom", "Left", "Right"] : []

                    SettingRow {
                        required property string modelData

                        text: modelData
                        modified: modelData === "Top"

                        SpinBox {
                            to: 64
                            value: parent.parent.modelData === "Top" ? 48 : 8
                            suffix: "px"
                            Accessible.name: parent.parent.modelData
                        }
                    }
                }
            }

            SettingGroup {
                width: parent.width - 2 * Metrics.pad

                SettingRow {
                    text: "Overlay"

                    Segmented {
                        label: "Overlay of the zones"
                        options: ["All layouts", "Full", "Compact"].map(name => ({
                                    "value": name,
                                    "text": name
                                }))
                        value: "All layouts"
                    }
                }

                SettingRow {
                    text: "Shape of the screen"

                    Segmented {
                        label: "Shape of the screen"
                        options: ["Any", "16:9", "21:9", "32:9", "9:16"].map(name => ({
                                    "value": name,
                                    "text": name
                                }))
                        value: "Any"
                    }
                }
            }

            SettingGroup {
                width: parent.width - 2 * Metrics.pad

                SettingRow {
                    text: "Area behind panels"

                    Switch {
                        Accessible.name: "Area behind panels"
                    }
                }

                SettingRow {
                    text: "Fixed sizes in physical pixels"

                    Switch {
                        Accessible.name: "Fixed sizes in physical pixels"
                    }
                }
            }
        }
    }

    // The settings of a template of a scrolling strip: the columns that come after the first
    // columns, and the sizes that the user steps through.
    Component {
        id: strip

        Column {
            width: 460
            padding: Metrics.pad
            spacing: Metrics.gapLoose

            Loader {
                width: parent.width - 2 * Metrics.pad
                active: root.builtIn
                visible: active

                sourceComponent: InlineMessage {
                    text: "This template comes with the app. A change makes a copy that is yours."
                }
            }

            TextField {
                width: parent.width - 2 * Metrics.pad
                text: "A wide column for work, and a narrow column at each side"
                placeholderText: "Description"
                Accessible.name: "Description"
            }

            SettingSection {
                width: parent.width - 2 * Metrics.pad
                text: "Later columns"

                SettingGroup {
                    width: parent.width

                    SettingRow {
                        text: "Width"

                        Segmented {
                            label: "Width of a later column"
                            options: ["Share", "Pixels", "Window", "Preset"].map(name => ({
                                        "value": name,
                                        "text": name
                                    }))
                            value: root.widthMode
                            onPicked: value => root.widthMode = value
                        }
                    }

                    SettingRow {
                        text: "Share of the screen"
                        visible: root.widthMode === "Share"

                        SpinBox {
                            from: 5
                            to: 100
                            value: 50
                            suffix: "%"
                            Accessible.name: "Share of the screen"
                        }
                    }

                    SettingRow {
                        text: "Windows"

                        Segmented {
                            label: "Windows of a later column"
                            options: ["Stacked", "Tabbed"].map(name => ({
                                        "value": name,
                                        "text": name
                                    }))
                            value: "Stacked"
                        }
                    }
                }
            }

            Loader {
                width: parent.width - 2 * Metrics.pad
                active: root.widthMode === "Preset" && root.widths.length === 0
                visible: active

                sourceComponent: InlineMessage {
                    kind: "warning"
                    text: "A later column takes a width preset, and the template has none. Add a width."
                }
            }

            SettingSection {
                width: parent.width - 2 * Metrics.pad
                text: "Size presets"

                SettingGroup {
                    width: parent.width

                    Repeater {
                        model: [["Widths", root.widths], ["Heights", [50, 100]]]

                        SettingRow {
                            id: presets

                            required property var modelData

                            text: modelData[0]

                            Row {
                                spacing: Metrics.space6

                                Repeater {
                                    model: presets.modelData[1]

                                    Chip {
                                        required property int modelData

                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData + "%"
                                    }
                                }

                                IconButton {
                                    anchors.verticalCenter: parent.verticalCenter
                                    iconName: "plus"
                                    text: "Add a size to " + presets.modelData[0]
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // The places where the zone selector shows this layout. A check is a place that has it.
    Component {
        id: show

        Column {
            width: 320
            padding: Metrics.pad
            spacing: Metrics.gapLoose

            Repeater {
                model: [
                    {
                        "name": "Screens",
                        "icon": "screen",
                        "items": [["DP-1", true], ["DP-2", true]]
                    },
                    {
                        "name": "Desktops",
                        "icon": "window",
                        "items": [["Main", true], ["Code", true], ["Chat", false]]
                    },
                    {
                        "name": "Activities",
                        "icon": "layers",
                        "items": [["Work", true], ["Home", false]]
                    }
                ]

                SettingSection {
                    id: places

                    required property var modelData

                    width: parent.width - 2 * Metrics.pad
                    text: modelData.name

                    Column {
                        width: parent.width

                        Repeater {
                            model: places.modelData.items

                            ListRow {
                                required property var modelData

                                width: parent.width
                                icon: places.modelData.icon
                                text: modelData[0]
                                selected: modelData[1]
                            }
                        }
                    }
                }
            }
        }
    }

    // The actions that the user needs less.
    Component {
        id: more

        Column {
            width: 300
            padding: Metrics.pad
            spacing: Metrics.gapLoose

            Column {
                width: parent.width - 2 * Metrics.pad

                ListRow {
                    width: parent.width
                    visible: !root.template
                    icon: "download"
                    text: "Import"
                    onClicked: root.picked("import")
                }

                ListRow {
                    width: parent.width
                    visible: !root.template
                    icon: "upload"
                    text: "Export"
                    // A layout that is not in a file has nothing to export. The row says what
                    // the user must do first.
                    enabled: root.saved
                    opacity: enabled ? 1 : 0.5
                    value: root.saved ? "" : "Save first"
                    onClicked: root.picked("export")
                }

                ListRow {
                    width: parent.width
                    icon: "keyboard"
                    text: "Shortcuts"
                    value: "F1"
                    onClicked: root.opened("keys")
                }

                ListRow {
                    width: parent.width
                    icon: "fullscreen"
                    text: "Hide the bar"
                    value: "F11"
                    onClicked: root.picked("hide")
                }
            }

            SettingGroup {
                width: parent.width - 2 * Metrics.pad

                SettingRow {
                    text: "Desktop"

                    Slider {
                        implicitWidth: 120
                        from: 0
                        to: 100
                        value: 40
                        suffix: "%"
                        Accessible.name: "How much of the desktop shows behind the editor"
                    }
                }
            }
        }
    }

    // The shortcuts of the editor. The page opens in the same panel as the other actions.
    Component {
        id: keys

        Column {
            width: 560
            padding: Metrics.pad
            spacing: Metrics.space8

            PanelHeader {
                width: parent.width - 2 * Metrics.pad
                text: "Shortcuts"
                onBack: root.opened("more")
            }

            Grid {
                width: parent.width - 2 * Metrics.pad
                columns: 2
                columnSpacing: Metrics.space20
                rowSpacing: Metrics.space2

                Repeater {
                    model: root._keys

                    Item {
                        id: shortcut

                        required property var modelData

                        width: (parent.width - Metrics.space20) / 2
                        height: Metrics.controlHeight + Metrics.space4

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: shortcut.modelData[0]
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space4

                            Repeater {
                                model: shortcut.modelData[1]

                                Keycap {
                                    required property string modelData

                                    text: modelData
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
