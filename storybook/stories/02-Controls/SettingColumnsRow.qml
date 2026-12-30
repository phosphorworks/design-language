// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Two and three columns"

        SettingGroup {
            width: 600

            SettingColumnsRow {
                id: gapRow

                property var values: ({
                        "snap": 8,
                        "tile": 12
                    })

                readonly property var defaults: ({
                        "snap": 8,
                        "tile": 8
                    })

                function setValue(columnId, nextValue) {
                    const nextValues = Object.assign({}, values);
                    nextValues[columnId] = nextValue;
                    values = nextValues;
                    const nextModified = Object.assign({}, modifiedColumns);
                    nextModified[columnId] = nextValue !== defaults[columnId];
                    modifiedColumns = nextModified;
                }

                text: "Gap between windows"
                modifiedColumns: ({
                        "snap": false,
                        "tile": true
                    })
                columns: [
                    {
                        "id": "snap",
                        "label": "Snapping"
                    },
                    {
                        "id": "tile",
                        "label": "Tiling"
                    }
                ]
                onResetColumn: columnId => setValue(columnId, defaults[columnId])

                columnDelegate: SpinBox {
                    readonly property string columnId: parent ? parent.columnId : ""

                    from: 0
                    to: 48
                    value: columnId !== "" ? gapRow.values[columnId] : 0
                    suffix: "px"
                    Accessible.name: parent ? "Gap between windows, " + parent.columnLabel : "Gap between windows"
                    onValueModified: gapRow.setValue(columnId, value)
                }
            }

            SettingColumnsRow {
                id: smartGapsRow

                property var values: ({
                        "snap": false,
                        "tile": true,
                        "scroll": true
                    })

                readonly property var defaults: ({
                        "snap": false,
                        "tile": false,
                        "scroll": true
                    })

                function setValue(columnId, nextValue) {
                    const nextValues = Object.assign({}, values);
                    nextValues[columnId] = nextValue;
                    values = nextValues;
                    const nextModified = Object.assign({}, modifiedColumns);
                    nextModified[columnId] = nextValue !== defaults[columnId];
                    modifiedColumns = nextModified;
                }

                text: "Smart gaps"
                modifiedColumns: ({
                        "tile": true
                    })
                columns: [
                    {
                        "id": "snap",
                        "label": "Snapping"
                    },
                    {
                        "id": "tile",
                        "label": "Tiling"
                    },
                    {
                        "id": "scroll",
                        "label": "Scrolling",
                        "enabled": false
                    }
                ]
                onResetColumn: columnId => setValue(columnId, defaults[columnId])

                columnDelegate: Switch {
                    readonly property string columnId: parent ? parent.columnId : ""

                    checked: columnId !== "" ? smartGapsRow.values[columnId] === true : false
                    Accessible.name: parent ? "Smart gaps, " + parent.columnLabel : "Smart gaps"
                    onToggled: smartGapsRow.setValue(columnId, checked)
                }
            }
        }
    }

    Variant {
        name: "Wide layout with description and shortcut"

        SettingGroup {
            width: 560

            SettingColumnsRow {
                id: defaultLayoutRow

                property var choices: ({
                        "snap": 0,
                        "tile": 1
                    })

                readonly property var defaults: ({
                        "snap": 0,
                        "tile": 0
                    })

                function setChoice(columnId, nextIndex) {
                    const nextChoices = Object.assign({}, choices);
                    nextChoices[columnId] = nextIndex;
                    choices = nextChoices;
                    const nextModified = Object.assign({}, modifiedColumns);
                    nextModified[columnId] = nextIndex !== defaults[columnId];
                    modifiedColumns = nextModified;
                }

                text: "Default layout"
                description: "Each new desktop starts with this layout."
                wide: true
                showShortcut: true
                shortcut: "Meta+Alt+L"
                modifiedColumns: ({
                        "snap": false,
                        "tile": true
                    })
                columns: [
                    {
                        "id": "snap",
                        "label": "Snapping"
                    },
                    {
                        "id": "tile",
                        "label": "Tiling"
                    }
                ]
                onResetColumn: columnId => setChoice(columnId, defaults[columnId])
                onShortcutPicked: seq => shortcut = seq

                columnDelegate: ComboBox {
                    readonly property string columnId: parent ? parent.columnId : ""

                    width: parent && parent.cellWidth > 0 ? parent.cellWidth : implicitWidth
                    model: ["Columns", "Main and stack", "Spiral"]
                    currentIndex: columnId !== "" ? defaultLayoutRow.choices[columnId] : 0
                    Accessible.name: parent ? "Default layout, " + parent.columnLabel : "Default layout"
                    onActivated: index => defaultLayoutRow.setChoice(columnId, index)
                }
            }
        }
    }

    Variant {
        name: "One column collapses to a single row"

        SettingGroup {
            width: 560

            SettingColumnsRow {
                id: borderRow

                property int borderWidth: 2

                readonly property int defaultWidth: 1

                function setWidth(nextWidth) {
                    borderWidth = nextWidth;
                    modifiedColumns = {
                        "tile": nextWidth !== defaultWidth
                    };
                }

                text: "Border width"
                modifiedColumns: ({
                        "tile": true
                    })
                columns: [
                    {
                        "id": "tile",
                        "label": "Tiling"
                    }
                ]
                onResetColumn: setWidth(defaultWidth)

                columnDelegate: SpinBox {
                    from: 0
                    to: 16
                    value: borderRow.borderWidth
                    suffix: "px"
                    Accessible.name: "Border width"
                    onValueModified: borderRow.setWidth(value)
                }
            }
        }
    }

    Variant {
        name: "Four columns stack into an expandable row"

        SettingGroup {
            width: 560

            SettingColumnsRow {
                id: outerGapRow

                property var values: ({
                        "snap": 8,
                        "tile": 12,
                        "scroll": 12,
                        "float": 0
                    })

                readonly property var defaults: ({
                        "snap": 8,
                        "tile": 8,
                        "scroll": 12,
                        "float": 0
                    })

                function setValue(columnId, nextValue) {
                    const nextValues = Object.assign({}, values);
                    nextValues[columnId] = nextValue;
                    values = nextValues;
                    const nextModified = Object.assign({}, modifiedColumns);
                    nextModified[columnId] = nextValue !== defaults[columnId];
                    modifiedColumns = nextModified;
                }

                text: "Outer gap"
                expanded: true
                modifiedColumns: ({
                        "snap": false,
                        "tile": true,
                        "scroll": false
                    })
                columns: [
                    {
                        "id": "snap",
                        "label": "Snapping"
                    },
                    {
                        "id": "tile",
                        "label": "Tiling"
                    },
                    {
                        "id": "scroll",
                        "label": "Scrolling"
                    },
                    {
                        "id": "float",
                        "label": "Floating",
                        "enabled": false
                    }
                ]
                onResetColumn: columnId => setValue(columnId, defaults[columnId])

                columnDelegate: SpinBox {
                    readonly property string columnId: parent ? parent.columnId : ""

                    from: 0
                    to: 48
                    value: columnId !== "" ? outerGapRow.values[columnId] : 0
                    suffix: "px"
                    Accessible.name: parent ? "Outer gap, " + parent.columnLabel : "Outer gap"
                    onValueModified: outerGapRow.setValue(columnId, value)
                }
            }
        }
    }

    Variant {
        name: "A narrow row stacks its columns"

        SettingGroup {
            width: 320

            SettingColumnsRow {
                id: narrowRow

                property var values: ({
                        "snap": false,
                        "tile": true
                    })

                readonly property var defaults: ({
                        "snap": false,
                        "tile": false
                    })

                function setValue(columnId, nextValue) {
                    const nextValues = Object.assign({}, values);
                    nextValues[columnId] = nextValue;
                    values = nextValues;
                    const nextModified = Object.assign({}, modifiedColumns);
                    nextModified[columnId] = nextValue !== defaults[columnId];
                    modifiedColumns = nextModified;
                }

                text: "Smart gaps"
                expanded: true
                modifiedColumns: ({
                        "tile": true
                    })
                columns: [
                    {
                        "id": "snap",
                        "label": "Snapping"
                    },
                    {
                        "id": "tile",
                        "label": "Tiling"
                    }
                ]
                onResetColumn: columnId => setValue(columnId, defaults[columnId])

                columnDelegate: Switch {
                    readonly property string columnId: parent ? parent.columnId : ""

                    checked: columnId !== "" ? narrowRow.values[columnId] === true : false
                    Accessible.name: parent ? "Smart gaps, " + parent.columnLabel : "Smart gaps"
                    onToggled: narrowRow.setValue(columnId, checked)
                }
            }
        }
    }
}
