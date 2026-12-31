// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The rows of a settings page. Each page of the window uses it, and a page with a picture or a list puts that above
// the rows. `page` and `tab` select the rows in SettingsModel. Each row has a name and one control, and the kind of the
// control is `kind`. SettingsSpec has the list of the kinds.
//
// A section with a `module` shows only when Facet has that module, and so does a row. A section with a `source` is
// from a different app than the page, and its heading shows the name of that app. A section with values for each
// screen has the list of the screens in its heading. A planned section has a mark and is off.
//
// A setting with a value for each placement mode is one row with a line for each mode in `modes`. A new mode adds a
// line, and a mode that is off has none. A row with one line is a usual row.
//
// `variant` selects a state. "changed" shows values that are not the default, "on" shows each section on, and
// "screen" shows the values of one screen. A section can add a state of its own, for example a message.
Column {
    id: root

    property string page
    property string variant
    property string tab
    property var modules: ["placement", "plasmazones", "mullion", "afterglow"]
    property var modes: ["snapping", "tiling", "scrolling"]
    // The screen that a map above the rows selected. No text keeps the first screen of the list.
    property string screen
    // A number of a row that the user changed. A picture above the rows follows it.
    signal edited(string setting, real value)
    // The user pressed a link to a page, or the switch of a placement mode.
    signal opened(string name)
    signal turned(string mode, bool on)
    // The user selected a different screen above the rows of a section.
    signal screenPicked(string name)

    // The screens of the lists above the sections. The first entry is the value for all screens.
    property var screens: SettingsModel.screens
    // Other values for a row, by the name of the row, for example the resolutions of the selected screen.
    property var values: ({})

    property var content: SettingsModel.pages[page + "/" + tab] ?? SettingsModel.pages[page] ?? []
    readonly property var sections: content.filter(part => _shows(part)).map(part => Object.assign({}, part, {
            "rows": _rows(part.rows)
        })).filter(part => part.rows.length > 0 || part.note !== undefined || part.empty !== undefined)

    function _shows(part: var): bool {
        return SettingsSpec.shows(part, modules, modes, variant);
    }

    // Opens the menu of a button in its section. Most buttons have none.
    function _openMenu(button: Item, menu: var): void {
        let section = button.parent;
        while (section && section.openMenu === undefined)
            section = section.parent;
        if (menu)
            section?.openMenu(button, menu.text, menu.entries);
    }

    // The rows that show now. A group with no line goes away, and a group with one line becomes that line.
    function _rows(rows: var): var {
        const out = [];
        for (const row of rows) {
            if (!_shows(row))
                continue;
            if (row.rows === undefined) {
                const more = Object.assign({}, values[row.text]);
                if (row.needs !== undefined && row.needs !== variant)
                    more.disabled = true;
                // A list of the placement modes has only the modes that are on.
                if (row.everyMode === true)
                    more.options = row.options.filter(option => !SettingsSpec.modes.some(mode => mode.text === option && !modes.includes(mode.id)));
                if (row.everyMode === true && !more.options.includes(row.changed))
                    more.changed = undefined;
                // There is nothing to select with no mode.
                if (more.options?.length < 2 && row.everyMode === true)
                    continue;
                out.push(Object.assign({}, row, more));
                continue;
            }
            const lines = _rows(row.rows);
            if (lines.length > 1)
                out.push(Object.assign({}, row, {
                    "rows": lines
                }));
            else if (lines.length === 1)
                out.push(Object.assign({}, lines[0], {
                    "text": row.text,
                    "keys": lines[0].keys ?? row.keys,
                    "disabled": lines[0].disabled ?? row.disabled
                }));
        }
        return out;
    }

    // The state "changed" shows each changed value, and the state of `changedFor` shows only its own.
    function _isChanged(spec: var): bool {
        return spec.changed !== undefined && [].concat(spec.changedFor ?? "changed").includes(variant);
    }

    function _changed(spec: var): var {
        return Object.assign({}, spec, {
            "value": spec.changed,
            "values": spec.changed,
            "index": spec.changed,
            "on": spec.changed
        });
    }

    spacing: Metrics.gapSection

    Repeater {
        model: root.sections

        Column {
            id: section

            required property var modelData
            readonly property bool named: (modelData.text ?? "") !== ""
            // A section with a switch is off as one part.
            property bool on: modelData.planned !== true && (modelData.toggle !== false || root.variant === "on")

            width: Math.min(root.width, Metrics.pageWidth)

            Loader {
                width: parent.width
                active: !section.named
                visible: active
                sourceComponent: SectionBody {
                    spec: section.modelData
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

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: section.modelData.planned === true
                        text: "Planned"
                    }

                    // The values of one screen go away, and the screen uses the values of all the screens.
                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: screens.visible && screens.currentIndex > 0 && section.modelData.only !== true
                        iconName: "restart"
                        text: "Reset this screen"
                        onClicked: screens.currentIndex = 0
                    }

                    ComboBox {
                        id: screens

                        anchors.verticalCenter: parent.verticalCenter
                        visible: section.modelData.screens === true
                        model: section.modelData.only === true ? root.screens.slice(1) : root.screens
                        currentIndex: section.modelData.only === true ? Math.max(0, root.screens.indexOf(root.screen) - 1) : root.variant === "screen" ? 1 : 0
                        onActivated: {
                            if (section.modelData.only === true)
                                root.screenPicked(currentText);
                        }
                        Accessible.name: "Screen of " + section.modelData.text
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
                    active: section.named
                    visible: active
                    sourceComponent: SectionBody {
                        spec: section.modelData
                    }
                }
            }
        }
    }

    component SectionBody: Item {
        id: body

        property var spec

        // The entries of a menu, each one an app, open over the rows. The rows of the story do not change.
        function openMenu(button: Item, name: string, entries: var): void {
            const place = button.mapToItem(body, button.width, button.height);
            menu.opener = button;
            menu.accessibleName = name;
            menu.open(place.x, place.y, entries);
            menu.currentIndex = 0;
        }

        width: parent ? parent.width : 0
        implicitHeight: Math.max(column.implicitHeight, menu.visible ? menu.anchorY + Math.min(menu.maxHeight, menu.items.length * (Metrics.controlHeight + Metrics.space6) + 2 * Metrics.space6) : 0)

        Column {
            id: column

            width: parent.width
            spacing: Metrics.gapLoose

            Loader {
                width: parent.width
                active: body.spec.note !== undefined
                visible: active
                sourceComponent: Note {
                    note: body.spec.note
                }
            }

            SettingGroup {
                width: parent.width
                visible: body.spec.rows.length > 0

                Repeater {
                    model: body.spec.rows

                    delegate: RowOrGroup {}
                }
            }

            Loader {
                width: parent.width
                active: body.spec.empty !== undefined && body.spec.rows.length === 0
                visible: active
                sourceComponent: EmptyState {
                    iconName: body.spec.empty.icon
                    text: body.spec.empty.text

                    Button {
                        id: emptyAction

                        visible: text !== ""
                        text: body.spec.empty.action
                        Accessible.name: body.spec.empty.menu ? body.spec.empty.menu.text + ", " + text : text
                        onClicked: root._openMenu(emptyAction, body.spec.empty.menu)
                    }
                }
            }
        }

        ContextMenu {
            id: menu

            property Item opener: null

            anchors.fill: parent
            z: 1
            maxHeight: 10 * (Metrics.controlHeight + Metrics.space6) + 2 * Metrics.space6
            onActiveFocusChanged: if (!activeFocus)
                shown = false
            onClosed: Qt.callLater(() => menu.opener.forceActiveFocus(Qt.OtherFocusReason))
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

    // A setting, or a setting that has a line for each of its parts.
    component RowOrGroup: Item {
        id: entry

        required property int index
        required property var modelData

        // Four lists do not fit side by side, so such a setting has a line for each part.
        readonly property bool crowded: modelData.kind === "columns" && modelData.rows.length > 3 && modelData.rows.some(part => part.kind === "list")

        width: parent ? parent.width : 0
        implicitHeight: kind.implicitHeight

        Loader {
            id: kind

            width: parent.width
            sourceComponent: entry.modelData.kind === "group" || entry.crowded ? partsRow : entry.modelData.kind === "columns" ? columnsRow : oneRow
        }

        // The line above each row. The rows have no line of their own here, because each one is the first in its item.
        Rectangle {
            width: parent.width
            height: Metrics.lineWidth
            color: Theme.line
            visible: entry.index > 0
        }

        Component {
            id: oneRow

            SettingLine {
                spec: entry.modelData
            }
        }

        Component {
            id: columnsRow

            ColumnsRow {
                spec: entry.modelData
            }
        }

        Component {
            id: partsRow

            ExpandRow {
                text: entry.modelData.text
                enabled: entry.modelData.disabled !== true
                expanded: entry.modelData.open ?? true

                Repeater {
                    model: entry.modelData.rows

                    SettingLine {
                        required property var modelData

                        spec: modelData
                        group: entry.modelData.text
                    }
                }
            }
        }
    }

    component SettingLine: SettingRow {
        id: row

        required property var spec
        // The name of the setting that this line is a part of.
        property string group
        property bool changed: root._isChanged(spec)

        text: spec.text
        enabled: spec.disabled !== true
        modified: changed
        onReset: {
            changed = false;
            if (spec.kind === "slider")
                root.edited(spec.text, spec.value);
        }

        Row {
            spacing: Metrics.space8

            Control {
                anchors.verticalCenter: parent.verticalCenter
                spec: row.changed ? root._changed(row.spec) : row.spec
                label: row.group !== "" ? row.group + ", " + row.spec.text : row.spec.text
            }

            // The user sorts these rows. The grip moves the row.
            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: row.spec.sorted === true
                iconName: "grip"
                text: "Move " + row.spec.text
            }
        }
    }

    // One setting with a column for each part. The name of the part is above its control. A list needs more width
    // than a switch, so a setting with lists has its name on a line of its own.
    component ColumnsRow: Item {
        id: columns

        required property var spec
        readonly property bool wide: spec.rows.some(part => part.kind === "list")
        readonly property int count: spec.rows.length
        readonly property real cellWidth: wide ? (width - (count - 1) * Metrics.space12) / count : 120

        width: parent ? parent.width : 0
        implicitHeight: (wide ? Math.max(name.implicitHeight, spec.keys !== undefined ? Metrics.controlHeight : 0) + Metrics.space8 : 0) + cells.implicitHeight + 2 * Metrics.space12
        enabled: spec.disabled !== true
        Accessible.role: Accessible.Grouping
        Accessible.name: spec.text

        Text {
            id: name

            y: columns.wide ? Metrics.space12 : (parent.height - height) / 2
            width: columns.wide ? parent.width : cells.x - Metrics.space16
            text: columns.spec.text
            elide: Text.ElideRight
            color: columns.enabled ? Theme.text : Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textBody
            font.weight: Metrics.weightBody
        }

        ShortcutField {
            anchors.right: parent.right
            y: Metrics.space8
            visible: columns.spec.keys !== undefined
            label: columns.spec.text
            sequence: columns.spec.keys ?? ""
        }

        Row {
            id: cells

            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Metrics.space12
            spacing: Metrics.space12

            Repeater {
                model: columns.spec.rows

                Column {
                    id: cell

                    required property var modelData
                    property bool changed: root._isChanged(modelData)

                    width: columns.cellWidth
                    spacing: Metrics.space4
                    enabled: modelData.disabled !== true

                    Item {
                        width: parent.width
                        height: caption.height

                        Text {
                            id: caption

                            x: columns.wide ? 0 : parent.width - width
                            text: cell.modelData.text
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }

                        IconButton {
                            anchors.verticalCenter: caption.verticalCenter
                            x: columns.wide ? caption.width + Metrics.space4 : caption.x - width - Metrics.space4
                            visible: cell.changed
                            iconName: "restart"
                            text: "Reset " + columns.spec.text + ", " + cell.modelData.text
                            onClicked: cell.changed = false
                        }
                    }

                    Control {
                        anchors.right: columns.wide ? undefined : parent.right
                        spec: cell.changed ? root._changed(cell.modelData) : cell.modelData
                        label: columns.spec.text + ", " + cell.modelData.text
                        cellWidth: columns.wide ? cell.width : 0
                    }
                }
            }
        }
    }

    component Control: Loader {
        required property var spec
        required property string label
        // The width of a list in a column, or 0 for the width of its text.
        property real cellWidth: 0

        sourceComponent: ({
                "switch": switchControl,
                "slider": sliderControl,
                "numbers": numbersControl,
                "list": listControl,
                "choice": choiceControl,
                "color": colorControl,
                "swatches": swatchesControl,
                "triggers": triggersControl,
                "shortcut": shortcutControl,
                "item": itemControl,
                "buttons": buttonsControl,
                "link": linkControl,
                "state": stateControl,
                "curve": curveControl,
                "field": fieldControl,
                "chips": chipsControl,
                "position": positionControl,
                "area": areaControl
            })[spec.kind]
    }

    Component {
        id: switchControl

        Switch {
            checked: parent.spec.turns !== undefined ? root.modes.includes(parent.spec.turns) : parent.spec.on
            onToggled: {
                // The rows change with the modes, so the switch must end its press first.
                if (parent.spec.turns !== undefined)
                    Qt.callLater(root.turned, parent.spec.turns, checked);
            }
            Accessible.name: parent.label
        }
    }

    Component {
        id: sliderControl

        Slider {
            readonly property var spec: parent.spec

            // The word that a value has in place of its number, or undefined.
            function _word(number: real): var {
                return number === from ? spec.off : number === to ? spec.last : number === 0 ? spec.zero : undefined;
            }

            from: spec.from
            to: spec.to
            stepSize: spec.step ?? 1
            value: spec.value
            decimals: spec.decimals ?? 0
            suffix: spec.suffix ?? ""
            // The slider also measures the ends of its range with this function. Thus the track
            // keeps almost the same length at an end with a word.
            format: _word(value) !== undefined ? (number => _word(number) ?? number.toLocaleString(locale, "f", decimals) + (suffix === "%" ? "" : " ") + suffix) : null
            onMoved: root.edited(parent.label, value)
            Accessible.name: parent.label
        }
    }

    // One to three numbers of one setting, for example a position. A button is below them.
    Component {
        id: numbersControl

        Column {
            id: numbers

            readonly property var spec: parent.spec
            readonly property string label: parent.label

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
                        onValueModified: root.edited(numbers.label, value)
                        Accessible.name: numbers.spec.fields.length > 1 ? numbers.label + ", " + modelData[0] : numbers.label
                    }
                }
            }

            Button {
                anchors.right: parent.right
                visible: numbers.spec.action !== undefined
                text: numbers.spec.action ?? ""
                Accessible.name: text + ", " + numbers.label
            }
        }
    }

    Component {
        id: listControl

        Row {
            id: list

            readonly property real cellWidth: parent.cellWidth
            readonly property var spec: parent.spec
            readonly property string label: parent.label

            spacing: Metrics.space8

            Chip {
                anchors.verticalCenter: parent.verticalCenter
                visible: list.spec.missing === true
                text: "Not installed"
                tone: "warning"
            }

            ComboBox {
                anchors.verticalCenter: parent.verticalCenter
                width: list.cellWidth > 0 ? list.cellWidth : implicitWidth
                model: list.spec.options
                currentIndex: list.spec.index
                Accessible.name: list.label
            }

            // A slot has an item and the shortcut that selects it.
            ShortcutField {
                anchors.verticalCenter: parent.verticalCenter
                visible: list.spec.keys !== undefined
                label: list.label
                sequence: list.spec.keys ?? ""
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                visible: list.spec.action !== undefined
                text: list.spec.action ?? ""
                Accessible.name: text + ", " + list.label
            }
        }
    }

    Component {
        id: choiceControl

        Segmented {
            id: choice

            readonly property var spec: parent.spec

            // The control writes its value, so a new value of the row connects it again.
            onSpecChanged: value = Qt.binding(() => choice.spec.value)
            label: parent.label
            options: spec.options.map(option => ({
                        "value": option,
                        "text": option
                    }))
            value: parent.spec.value
        }
    }

    Component {
        id: colorControl

        ColorButton {
            text: parent.label
            automatic: parent.spec.auto === true
            color: Theme[parent.spec.theme]
        }
    }

    // Automatic takes the color that the first row has.
    Component {
        id: swatchesControl

        Row {
            id: swatches

            readonly property var spec: parent.spec

            spacing: Metrics.space16
            Accessible.role: Accessible.Grouping
            Accessible.name: parent.label

            Chip {
                anchors.verticalCenter: parent.verticalCenter
                visible: swatches.spec.auto === true
                text: "Automatic"
                tone: "accent"
            }

            SwatchPicker {
                anchors.verticalCenter: parent.verticalCenter
                value: swatches.spec.auto === true ? "" : "blue"
            }
        }
    }

    Component {
        id: linkControl

        Button {
            flat: true
            text: parent.spec.target
            rightPadding: Metrics.padControl + Metrics.iconSmall + Metrics.space4
            Accessible.name: "Open " + parent.spec.target + ", " + parent.label
            onClicked: Qt.callLater(root.opened, parent.spec.target)

            Icon {
                anchors.right: parent.right
                anchors.rightMargin: Metrics.padControl
                anchors.verticalCenter: parent.verticalCenter
                name: "chevronRight"
                size: Metrics.iconSmall
                color: Theme.muted
            }
        }
    }

    Component {
        id: stateControl

        Text {
            text: parent.spec.value
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textBody
            font.weight: Metrics.weightBody
        }
    }

    Component {
        id: triggersControl

        TriggerList {
            label: parent.label
            triggers: parent.spec.triggers
        }
    }

    Component {
        id: shortcutControl

        ShortcutField {
            label: parent.label
            sequence: parent.spec.keys
        }
    }

    Component {
        id: buttonsControl

        Row {
            id: buttons

            readonly property var spec: parent.spec
            readonly property string label: parent.label

            spacing: Metrics.space8

            Repeater {
                model: buttons.spec.actions

                Button {
                    id: oneButton

                    required property string modelData

                    text: modelData
                    Accessible.name: buttons.label + ", " + modelData
                    onClicked: root._openMenu(oneButton, buttons.spec.menu)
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

        // With `wraps`, the layout of ChipList of Phosphor.Settings: a long list goes on below, and the field stays with
        // its buttons. Without it, the chips stay on one line.
        Item {
            id: chips

            readonly property var spec: parent.spec
            readonly property SettingRow row: {
                let item = parent;
                while (item && !(item instanceof SettingRow))
                    item = item.parent;
                return item;
            }

            implicitWidth: flow.implicitWidth
            implicitHeight: flow.implicitHeight

            Flow {
                id: flow

                width: chips.spec.wraps === true ? (chips.row?.width ?? Metrics.pageWidth) * 0.6 : 2 * Metrics.pageWidth
                spacing: chips.spec.wraps === true ? Metrics.space6 : Metrics.space4

                Repeater {
                    model: chips.spec.values

                    Row {
                        id: preset

                        required property string modelData

                        height: chips.spec.wraps === true ? Metrics.controlHeight : implicitHeight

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

                Row {
                    spacing: Metrics.space6

                    InputField {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 150
                        visible: chips.spec.adding !== undefined
                        text: chips.spec.adding ?? ""
                        errorText: chips.spec.problem ?? ""
                        Accessible.name: "Add to " + chips.spec.text
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: chips.spec.adding !== undefined
                        iconName: "close"
                        text: "Cancel"
                    }

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Add"
                        Accessible.name: "Add to " + chips.spec.text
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
            readonly property var names: ["Top left", "Top center", "Top right", "Left", "Center", "Right", "Bottom left", "Bottom center", "Bottom right"]

            width: 152
            height: 98
            radius: Metrics.radiusControl
            color: Theme.field
            Accessible.role: Accessible.Grouping
            Accessible.name: parent.label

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

    // The part of a tablet that draws on the screen. A handle at each corner changes its size.
    Component {
        id: areaControl

        Rectangle {
            id: tablet

            readonly property var part: parent.spec.part

            width: 152
            height: 98
            radius: Metrics.radiusControl
            color: Theme.field
            Accessible.role: Accessible.Grouping
            Accessible.name: parent.label + ", " + part.map(value => value + "%").join(", ")

            Rectangle {
                x: parent.width * tablet.part[0] / 100
                y: parent.height * tablet.part[1] / 100
                width: parent.width * tablet.part[2] / 100
                height: parent.height * tablet.part[3] / 100
                radius: Metrics.radiusInner
                color: Theme.selected
                border.width: Metrics.focusWidth
                border.color: Theme.accent

                Repeater {
                    model: [[0, 0], [1, 0], [0, 1], [1, 1]]

                    Rectangle {
                        required property var modelData

                        x: modelData[0] * parent.width - width / 2
                        y: modelData[1] * parent.height - height / 2
                        width: 10
                        height: 10
                        radius: 5
                        color: Theme.accent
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
            readonly property string label: parent.label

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
                Accessible.name: "Customize, " + curve.label
            }
        }
    }

    Component {
        id: fieldControl

        Row {
            id: field

            readonly property var spec: parent.spec
            readonly property string label: parent.label

            spacing: Metrics.space8

            TextField {
                height: Metrics.controlHeight
                anchors.verticalCenter: parent.verticalCenter
                width: field.spec.width ?? 230
                horizontalAlignment: field.spec.width !== undefined && field.spec.width <= 80 ? Text.AlignHCenter : Text.AlignLeft
                font.family: field.spec.mono === true ? Metrics.fontMono : Metrics.fontUi
                text: field.spec.value ?? ""
                placeholderText: field.spec.placeholder ?? ""
                Accessible.name: field.label
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.spec.action !== undefined
                text: field.spec.action ?? ""
                Accessible.name: field.spec.action + ", " + field.label
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.spec.play === true
                iconName: "play"
                text: "Play " + field.label
            }
        }
    }
}
