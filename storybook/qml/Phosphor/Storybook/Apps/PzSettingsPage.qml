// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A page of settings that has only rows: the most common kind of page. `page` selects the
// rows. Each row has a name and one control, and the kind of the control is `kind`.
//
// A section with a `module` shows only when Facet has that module. A section with a `source` is
// from a different app than the page, and its heading shows the name of that app.
Column {
    id: root

    property string page
    property string variant
    property string tab
    property var modules: ["placement", "plasmazones"]

    readonly property var selector: [
        {
            "rows": [
                {
                    "kind": "switch",
                    "text": "Show the selector during a drag",
                    "on": true
                },
                {
                    "kind": "segmented",
                    "text": "Edge of the screen",
                    "options": ["Top", "Bottom", "Left", "Right"],
                    "value": "Top"
                },
                {
                    "kind": "slider",
                    "text": "Distance from the edge that opens it",
                    "from": 0,
                    "to": 200,
                    "value": 48,
                    "suffix": "px"
                }
            ]
        },
        {
            "text": "Pictures of the layouts",
            "rows": [
                {
                    "kind": "segmented",
                    "text": "Size",
                    "options": ["Auto", "Small", "Medium", "Large", "Custom"],
                    "value": "Custom"
                },
                {
                    "kind": "slider",
                    "text": "Width",
                    "from": 80,
                    "to": 400,
                    "value": 180,
                    "suffix": "px"
                },
                {
                    "kind": "spin",
                    "text": "Layouts in one row",
                    "from": 1,
                    "to": 8,
                    "value": 4
                }
            ]
        }
    ]
    readonly property var pages: ({
            "snapping-overlay": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Zones that the overlay shows",
                            "options": ["All", "Only below the window"],
                            "value": "All"
                        },
                        {
                            "kind": "switch",
                            "text": "Show the zones of each screen",
                            "on": false
                        },
                        {
                            "kind": "slider",
                            "text": "Time to appear",
                            "from": 0,
                            "to": 1000,
                            "value": 120,
                            "suffix": "ms"
                        }
                    ]
                },
                {
                    "text": "Zones next to each other",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "A window between two zones covers the two",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Distance from the edge of a zone",
                            "from": 0,
                            "to": 100,
                            "value": 24,
                            "suffix": "px"
                        },
                        {
                            "kind": "triggers",
                            "text": "Cover many zones",
                            "triggers": [["Meta", "Ctrl"]]
                        }
                    ]
                }
            ],
            "snapping-selector": selector,
            "scrolling-selector": selector,
            "snapping-windows": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "A new window goes to its last zone",
                            "on": true
                        },
                        {
                            "kind": "combo",
                            "text": "Size after a window leaves a zone",
                            "options": ["The size before the snap", "The size of the zone"],
                            "index": 0
                        },
                        {
                            "kind": "triggers",
                            "text": "Move a window and do not snap it",
                            "triggers": [["Shift"]]
                        }
                    ]
                },
                {
                    "text": "Windows that stay free",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Dialogs and other small windows of an app",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Windows smaller than this width",
                            "from": 0,
                            "to": 2000,
                            "value": 0,
                            "off": true,
                            "suffix": "px"
                        },
                        {
                            "kind": "slider",
                            "text": "Windows smaller than this height",
                            "from": 0,
                            "to": 2000,
                            "value": 240,
                            "off": true,
                            "suffix": "px"
                        }
                    ]
                }
            ],
            "tiling-windows": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Position of a new window",
                            "options": ["End", "After the focus", "Master area"],
                            "value": "After the focus"
                        },
                        {
                            "kind": "switch",
                            "text": "A new window gets the focus",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "The focus follows the pointer",
                            "on": false
                        },
                        {
                            "kind": "combo",
                            "text": "More windows than the maximum",
                            "options": ["The new window floats", "The new window is hidden"],
                            "index": 0
                        }
                    ]
                },
                {
                    "text": "Drag",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "A drag onto a window",
                            "options": ["Swap", "Insert"],
                            "value": "Swap"
                        },
                        {
                            "kind": "triggers",
                            "text": "Make a window float",
                            "triggers": [["Meta"], ["Alt", "Right"]]
                        }
                    ]
                }
            ],
            "scrolling-general": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Direction of the strip",
                            "options": ["Left to right", "Right to left"],
                            "value": "Left to right"
                        },
                        {
                            "kind": "combo",
                            "text": "Center the column with the focus",
                            "options": ["Never", "Always", "When it does not fit"],
                            "index": 2
                        },
                        {
                            "kind": "slider",
                            "text": "Speed of the scroll",
                            "from": 0.5,
                            "to": 3,
                            "step": 0.1,
                            "value": 1,
                            "decimals": 1,
                            "suffix": "×"
                        },
                        {
                            "kind": "switch",
                            "text": "Stop the scroll at the last column",
                            "on": true
                        }
                    ]
                }
            ],
            "scrolling-columns": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Width of a new column",
                            "options": ["1/3", "1/2", "2/3", "Full"],
                            "value": "1/2"
                        },
                        {
                            "kind": "segmented",
                            "text": "Position of a new column",
                            "options": ["After the focus", "End"],
                            "value": "After the focus"
                        },
                        {
                            "kind": "switch",
                            "text": "Center a column that is alone",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "No outer gap for a column that is alone",
                            "on": false
                        }
                    ]
                },
                {
                    "text": "Gaps",
                    "rows": [
                        {
                            "kind": "slider",
                            "text": "Between columns",
                            "from": 0,
                            "to": 48,
                            "value": 12,
                            "suffix": "px"
                        },
                        {
                            "kind": "slider",
                            "text": "At the screen edge",
                            "from": 0,
                            "to": 48,
                            "value": 16,
                            "suffix": "px"
                        }
                    ]
                }
            ],
            "scrolling-tabs": [
                {
                    "text": "Tab indicator",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Position",
                            "options": ["Left", "Right", "Top", "Bottom"],
                            "value": "Left"
                        },
                        {
                            "kind": "slider",
                            "text": "Thickness",
                            "from": 1,
                            "to": 24,
                            "value": 4,
                            "suffix": "px"
                        },
                        {
                            "kind": "slider",
                            "text": "Gap between tabs",
                            "from": 0,
                            "to": 16,
                            "value": 2,
                            "suffix": "px"
                        },
                        {
                            "kind": "switch",
                            "text": "Hide it for one tab",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Colors",
                    "rows": [
                        {
                            "kind": "color",
                            "text": "Tab with the focus",
                            "auto": true
                        },
                        {
                            "kind": "color",
                            "text": "Other tabs",
                            "color": "#475569"
                        },
                        {
                            "kind": "color",
                            "text": "Tab that needs attention",
                            "color": "#F59E0B"
                        }
                    ]
                }
            ],
            "scrolling-windows": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "A new window gets the focus",
                            "on": true
                        },
                        {
                            "kind": "combo",
                            "text": "Height of a new window",
                            "options": ["Full", "Half", "The height of the app"],
                            "index": 0
                        },
                        {
                            "kind": "switch",
                            "text": "Keep the smallest size of a window",
                            "on": true
                        },
                        {
                            "kind": "combo",
                            "text": "Windows on all desktops",
                            "options": ["Stay free", "Go on the strip"],
                            "index": 0
                        },
                        {
                            "kind": "triggers",
                            "text": "Drag a window into a column",
                            "triggers": [["Meta"]]
                        }
                    ]
                }
            ],
            "animations-general": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Animations",
                            "on": true
                        },
                        {
                            "kind": "curve",
                            "text": "Curve"
                        },
                        {
                            "kind": "slider",
                            "text": "Duration",
                            "from": 50,
                            "to": 2000,
                            "step": 10,
                            "value": 150,
                            "suffix": "ms"
                        }
                    ]
                },
                {
                    "text": "Many windows",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Order",
                            "options": ["All at once", "One by one"],
                            "value": "One by one"
                        },
                        {
                            "kind": "slider",
                            "text": "Time between two windows",
                            "from": 0,
                            "to": 200,
                            "step": 10,
                            "value": 30,
                            "suffix": "ms"
                        },
                        {
                            "kind": "slider",
                            "text": "Smallest distance that has an animation",
                            "from": 0,
                            "to": 100,
                            "step": 5,
                            "value": 0,
                            "off": true,
                            "suffix": "px"
                        }
                    ]
                }
            ],
            "general": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Start with the session",
                            "on": true
                        },
                        {
                            "kind": "segmented",
                            "text": "Mode of a new screen",
                            "options": ["Snapping", "Tiling", "Scrolling"],
                            "value": "Snapping"
                        },
                        {
                            "kind": "switch",
                            "text": "Show a message when the layout changes",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Effects use the sound of the system",
                            "on": false
                        }
                    ]
                },
                {
                    "text": "Graphics",
                    "module": "plasmazones",
                    "source": "PlasmaZones",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Interface",
                            "options": ["Automatic", "OpenGL", "Vulkan"],
                            "index": 0
                        },
                        {
                            "kind": "combo",
                            "text": "Graphics card",
                            "options": ["Automatic", "AMD Radeon RX 7800 XT", "Intel UHD 770"],
                            "index": 0
                        }
                    ]
                },
                {
                    "text": "Settings file",
                    "rows": [
                        {
                            "kind": "button",
                            "text": "A copy of all the settings",
                            "action": "Export"
                        },
                        {
                            "kind": "button",
                            "text": "Settings from a file",
                            "action": "Import"
                        }
                    ]
                }
            ],
            "editor": [
                {
                    "text": "Grid",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Show the grid",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Size of a cell",
                            "from": 4,
                            "to": 64,
                            "value": 16,
                            "suffix": "px"
                        },
                        {
                            "kind": "slider",
                            "text": "Distance that pulls an edge to a line",
                            "from": 0,
                            "to": 32,
                            "value": 8,
                            "suffix": "px"
                        }
                    ]
                },
                {
                    "text": "Shortcuts",
                    "rows": [
                        {
                            "kind": "shortcut",
                            "text": "Split a zone",
                            "keys": "Ctrl+D"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Copy a zone",
                            "keys": "Ctrl+Shift+D"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Fill the free space",
                            "keys": "Ctrl+F"
                        }
                    ]
                },
                {
                    "text": "Colors",
                    "rows": [
                        {
                            "kind": "color",
                            "text": "Selected zone",
                            "auto": true
                        }
                    ]
                }
            ]
        })
    property var content: pages[page] ?? []
    readonly property var sections: content.filter(part => part.module === undefined || modules.includes(part.module))

    spacing: Metrics.gapSection

    Repeater {
        model: root.sections

        Column {
            id: section

            required property var modelData
            readonly property bool named: (modelData.text ?? "") !== ""

            width: Math.min(root.width, Metrics.pageWidth)

            SettingSection {
                width: parent.width
                visible: section.named
                text: section.modelData.text ?? ""
                source: section.modelData.source ?? ""

                SettingGroup {
                    width: parent.width

                    Repeater {
                        model: section.named ? section.modelData.rows : []
                        delegate: rowDelegate
                    }
                }
            }

            SettingGroup {
                width: parent.width
                visible: !section.named

                Repeater {
                    model: section.named ? [] : section.modelData.rows
                    delegate: rowDelegate
                }
            }
        }
    }

    Component {
        id: rowDelegate

        SettingRow {
            id: row

            required property var modelData

            text: modelData.text

            Loader {
                readonly property var spec: row.modelData

                sourceComponent: ({
                        "switch": switchControl,
                        "slider": sliderControl,
                        "spin": spinControl,
                        "combo": comboControl,
                        "segmented": segmentedControl,
                        "color": colorControl,
                        "triggers": triggersControl,
                        "shortcut": shortcutControl,
                        "button": buttonControl,
                        "curve": curveControl,
                        "field": fieldControl
                    })[row.modelData.kind]
            }
        }
    }

    Component {
        id: switchControl

        Switch {
            checked: parent.spec.on
            Accessible.name: parent.spec.text
        }
    }

    Component {
        id: sliderControl

        Slider {
            readonly property var spec: parent.spec

            from: spec.from
            to: spec.to
            stepSize: spec.step ?? 1
            value: spec.value
            decimals: spec.decimals ?? 0
            suffix: spec.suffix ?? ""
            format: spec.off === true ? (value => value === 0 ? "Off" : Math.round(value) + " " + spec.suffix) : null
            Accessible.name: spec.text
        }
    }

    Component {
        id: spinControl

        SpinBox {
            from: parent.spec.from
            to: parent.spec.to
            value: parent.spec.value
            suffix: parent.spec.suffix ?? ""
            Accessible.name: parent.spec.text
        }
    }

    Component {
        id: comboControl

        ComboBox {
            width: 230
            model: parent.spec.options
            currentIndex: parent.spec.index
            Accessible.name: parent.spec.text
        }
    }

    Component {
        id: segmentedControl

        Segmented {
            label: parent.spec.text
            options: parent.spec.options.map(option => ({
                        "value": option,
                        "text": option
                    }))
            value: parent.spec.value
        }
    }

    Component {
        id: colorControl

        ColorButton {
            text: parent.spec.text
            automatic: parent.spec.auto === true
            color: parent.spec.color ?? Theme.accent
        }
    }

    Component {
        id: triggersControl

        TriggerList {
            label: parent.spec.text
            triggers: parent.spec.triggers
        }
    }

    Component {
        id: shortcutControl

        ShortcutField {
            label: parent.spec.text
            sequence: parent.spec.keys
        }
    }

    Component {
        id: buttonControl

        Button {
            text: parent.spec.action
            Accessible.name: parent.spec.text
        }
    }

    Component {
        id: curveControl

        Row {
            spacing: Metrics.space12

            CurveEditor {
                anchors.verticalCenter: parent.verticalCenter
                width: 60
                height: 32
                plain: true
                low: -0.3
                high: 1.4
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Standard, out"
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                text: "Edit"
                Accessible.name: "Edit the curve"
            }
        }
    }

    Component {
        id: fieldControl

        TextField {
            width: 260
            text: parent.spec.value ?? ""
            placeholderText: parent.spec.placeholder ?? ""
            Accessible.name: parent.spec.text
        }
    }
}
