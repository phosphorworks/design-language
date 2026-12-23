// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// A page of settings that has only rows: the most common kind of page. `page` and `tab` select the
// rows in PlacementPages. Each row has a name and one control, and the kind of the control is `kind`.
//
// A section with a `module` shows only when Facet has that module. A section with a `source` is
// from a different app than the page, and its heading shows the name of that app. A section with values for each
// monitor has the list of the monitors in its heading.
//
// `variant` selects a state. "changed" shows values that are not the default, "on" shows each section on, and
// "monitor" shows the values of one monitor. A section can add a state of its own, for example a message.
Column {
    id: root

    property string page
    property string variant
    property string tab
    property var modules: ["placement", "plasmazones", "mullion"]

    property var content: PlacementPages.pages[page + "/" + tab] ?? PlacementPages.pages[page] ?? []
    readonly property var sections: content.filter(part => (part.module === undefined || modules.includes(part.module)) && (part.variant === undefined || part.variant === variant))

    spacing: Metrics.gapSection

    Repeater {
        model: root.sections

        Column {
            id: section

            required property var modelData
            readonly property bool named: (modelData.text ?? "") !== ""
            // A section with a switch is off as one part.
            property bool on: modelData.toggle !== false || root.variant === "on"

            width: Math.min(root.width, Metrics.pageWidth)

            Loader {
                width: parent.width
                active: !section.named && section.modelData.note !== undefined
                visible: active
                sourceComponent: Note {
                    note: section.modelData.note
                }
            }

            SettingGroup {
                width: parent.width
                visible: !section.named && section.modelData.rows.length > 0

                Repeater {
                    model: section.named ? [] : section.modelData.rows
                    delegate: rowDelegate
                }
            }

            SettingSection {
                width: parent.width
                visible: section.named
                text: section.modelData.text ?? ""
                source: section.modelData.source ?? ""
                active: section.on

                trailing: Row {
                    spacing: Metrics.space8

                    // The values of one monitor go away, and the monitor uses the values of all the monitors.
                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: monitors.visible && monitors.currentIndex > 0
                        iconName: "restart"
                        text: "Reset this monitor"
                        onClicked: monitors.currentIndex = 0
                    }

                    ComboBox {
                        id: monitors

                        anchors.verticalCenter: parent.verticalCenter
                        visible: section.modelData.monitor === true
                        model: ["All Monitors", "DP-1", "DP-2", "HDMI-A-1"]
                        currentIndex: root.variant === "monitor" ? 1 : 0
                        Accessible.name: "Monitor of " + section.modelData.text
                    }

                    Switch {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: section.modelData.toggle !== undefined
                        checked: section.on
                        Accessible.name: section.modelData.text ?? ""
                        onToggled: section.on = checked
                    }
                }

                Loader {
                    width: parent.width
                    active: section.modelData.note !== undefined
                    visible: active
                    sourceComponent: Note {
                        note: section.modelData.note
                    }
                }

                SettingGroup {
                    width: parent.width
                    visible: section.modelData.rows.length > 0

                    Repeater {
                        model: section.named ? section.modelData.rows : []
                        delegate: rowDelegate
                    }
                }
            }
        }
    }

    component Note: InlineMessage {
        id: message

        property var note

        kind: note.tone
        text: note.text

        Button {
            visible: text !== ""
            text: message.note.action
        }
    }

    Component {
        id: rowDelegate

        SettingRow {
            id: row

            required property var modelData
            readonly property bool changed: (root.variant === "changed" || root.variant !== "" && modelData.changedFor === root.variant) && (modelData.changed !== undefined || modelData.changedKeys !== undefined)

            text: modelData.text
            enabled: modelData.disabled !== true
            modified: changed || modelData.modified === true

            Loader {
                readonly property var spec: row.changed ? Object.assign({}, row.modelData, {
                    "value": row.modelData.changed,
                    "on": row.modelData.changed,
                    "keys": row.modelData.changedKeys
                }) : row.modelData

                sourceComponent: ({
                        "switch": switchControl,
                        "slider": sliderControl,
                        "spin": spinControl,
                        "numbers": numbersControl,
                        "combo": comboControl,
                        "segmented": segmentedControl,
                        "color": colorControl,
                        "triggers": triggersControl,
                        "shortcut": shortcutControl,
                        "item": itemControl,
                        "button": buttonsControl,
                        "buttons": buttonsControl,
                        "curve": curveControl,
                        "field": fieldControl,
                        "chips": chipsControl,
                        "position": positionControl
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
            // The slider also measures the ends of its range with this function. Thus the track
            // keeps almost the same length at zero.
            format: spec.off === true && value === 0 ? (number => number === 0 ? "Off" : number.toLocaleString(locale, "f", decimals) + (suffix === "%" ? "" : " ") + suffix) : null
            Accessible.name: spec.text
        }
    }

    Component {
        id: spinControl

        Row {
            id: spin

            readonly property var spec: parent.spec

            spacing: Metrics.space8

            SpinBox {
                anchors.verticalCenter: parent.verticalCenter
                from: spin.spec.from
                to: spin.spec.to
                stepSize: spin.spec.step ?? 1
                value: spin.spec.value
                suffix: spin.spec.suffix ?? ""
                Accessible.name: spin.spec.text
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                visible: spin.spec.action !== undefined
                text: spin.spec.action ?? ""
                Accessible.name: spin.spec.text
            }
        }
    }

    // Two or three numbers of one setting, for example a position. Its button is below them.
    Component {
        id: numbersControl

        Column {
            id: numbers

            readonly property var spec: parent.spec

            spacing: Metrics.space8

            Row {
                anchors.right: parent.right
                spacing: Metrics.space8

                Repeater {
                    model: numbers.spec.fields

                    SpinBox {
                        required property var modelData

                        anchors.verticalCenter: parent.verticalCenter
                        from: modelData[1]
                        to: modelData[2]
                        stepSize: modelData[3]
                        value: modelData[4]
                        suffix: modelData[5]
                        Accessible.name: numbers.spec.text + ", " + modelData[0]
                    }
                }
            }

            Button {
                anchors.right: parent.right
                visible: numbers.spec.action !== undefined
                text: numbers.spec.action ?? ""
                Accessible.name: numbers.spec.text
            }
        }
    }

    Component {
        id: comboControl

        Row {
            id: combo

            readonly property var spec: parent.spec

            spacing: Metrics.space8

            // The side of a new button, before the button.
            ComboBox {
                anchors.verticalCenter: parent.verticalCenter
                visible: combo.spec.first !== undefined
                model: combo.spec.first ?? []
                Accessible.name: "Side, " + combo.spec.text
            }

            ComboBox {
                anchors.verticalCenter: parent.verticalCenter
                model: combo.spec.options
                currentIndex: combo.spec.index
                Accessible.name: combo.spec.text
            }

            // A slot has an item and the shortcut that selects it.
            ShortcutField {
                anchors.verticalCenter: parent.verticalCenter
                visible: combo.spec.keys !== undefined
                label: combo.spec.text
                sequence: combo.spec.keys ?? ""
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                visible: combo.spec.action !== undefined
                text: combo.spec.action ?? ""
                Accessible.name: combo.spec.action + ", " + combo.spec.text
            }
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
        id: buttonsControl

        Row {
            id: buttons

            readonly property var spec: parent.spec

            spacing: Metrics.space8

            Repeater {
                model: buttons.spec.actions ?? [buttons.spec.action]

                Button {
                    required property string modelData

                    text: modelData
                    Accessible.name: buttons.spec.text + ", " + modelData
                }
            }
        }
    }

    Component {
        id: itemControl

        IconButton {
            iconName: "close"
            text: "Remove " + parent.spec.text
        }
    }

    Component {
        id: chipsControl

        Row {
            id: chips

            readonly property var spec: parent.spec

            spacing: Metrics.space4

            Repeater {
                model: chips.spec.values

                Row {
                    id: preset

                    required property string modelData

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        text: preset.modelData
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "close"
                        text: "Remove " + preset.modelData + " from " + chips.spec.text
                    }
                }
            }
        }
    }

    // The nine positions of a popup on the screen.
    Component {
        id: positionControl

        Rectangle {
            id: position

            property int current: parent.spec.index
            readonly property var names: ["Top-Left", "Top", "Top-Right", "Left", "Center", "Right", "Bottom-Left", "Bottom", "Bottom-Right"]

            width: 152
            height: 98
            radius: Metrics.radiusControl
            color: Theme.field
            Accessible.role: Accessible.Grouping
            Accessible.name: parent.spec.text

            Grid {
                anchors.centerIn: parent
                columns: 3
                spacing: Metrics.space4

                Repeater {
                    model: position.names

                    T.AbstractButton {
                        id: cell

                        required property int index
                        required property string modelData

                        implicitWidth: 44
                        implicitHeight: 26
                        checkable: true
                        autoExclusive: true
                        checked: index === position.current
                        onClicked: position.current = index
                        Accessible.role: Accessible.RadioButton
                        Accessible.name: modelData

                        background: Rectangle {
                            radius: Metrics.radiusInner
                            color: cell.checked ? Theme.accent : cell.hovered ? Theme.track : Theme.surface

                            Behavior on color {
                                Tint {}
                            }

                            FocusRing {
                                target: cell
                                around: parent.radius
                            }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: curveControl

        Row {
            id: curve

            readonly property var spec: parent.spec

            spacing: Metrics.space12

            CurveEditor {
                anchors.verticalCenter: parent.verticalCenter
                width: 60
                height: 32
                plain: true
                low: -0.3
                high: 1.4
                x1: 0.22
                y1: 0.61
                x2: 0.36
                y2: 1
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: curve.spec.value
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                text: "Customize…"
                Accessible.name: "Customize the curve"
            }
        }
    }

    Component {
        id: fieldControl

        Row {
            id: field

            readonly property var spec: parent.spec

            spacing: Metrics.space8

            TextField {
                height: Metrics.controlHeight
                anchors.verticalCenter: parent.verticalCenter
                width: 230
                text: field.spec.value ?? ""
                placeholderText: field.spec.placeholder ?? ""
                Accessible.name: field.spec.text
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.spec.action !== undefined
                text: field.spec.action ?? ""
                Accessible.name: field.spec.action + ", " + field.spec.text
            }
        }
    }
}
