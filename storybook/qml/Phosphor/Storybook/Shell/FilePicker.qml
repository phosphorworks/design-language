// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The file picker of the shell. An app asks the shell for a file, and the shell shows this dialog.
// Thus each app has the same picker, and no app draws one.
//
// `mode` is "open" to read files, "save" to write one file, or "folder" for a folder. Use
// "saveFiles" to choose a folder for several saved files. `title` is what the app asks for.
// `places` is the list for the sidebar, and `path` is the list of the folders from a place to the
// open folder.
//
// An entry of `places` is { heading, text } for a section name, { divider } for a line, or
// { id, text, icon, detail, ejectable } for a place. `detail` shows a device capacity, and
// `ejectable` adds a button that disconnects the device.
//
// An entry of `entries` is { name, kind, value }. `kind` is "folder", "file" or "picture". An
// entry with `off` is a file that the app cannot take: it is dim and the user cannot select it.
// `selected` is the list of the names that the user selected. With `grid`, the entries are
// pictures in a grid, for a folder of pictures.
//
// `choices` holds extra options that a portal request adds, as { id, label, options, value }. An
// entry with `options` shows a menu, and an entry with no `options` shows a check box. `saveFiles`
// holds the names of the files that "saveFiles" writes into the open folder.
Rectangle {
    id: root

    property string mode: "open"
    property string title: "Open a file"
    property var path: ["Home", "Documents"]
    property var entries: []
    property var selected: []
    property bool many: false
    property bool grid: false
    property string name
    property string query
    property var filters: []
    property var choices: []
    property var saveFiles: []
    property string place: "documents"
    property var places: [
        {
            "heading": true,
            "text": "Places"
        },
        {
            "id": "home",
            "text": "Home",
            "icon": "home"
        },
        {
            "id": "documents",
            "text": "Documents",
            "icon": "file"
        },
        {
            "id": "downloads",
            "text": "Downloads",
            "icon": "download"
        },
        {
            "id": "pictures",
            "text": "Pictures",
            "icon": "image"
        },
        {
            "heading": true,
            "text": "Devices"
        },
        {
            "id": "backup",
            "text": "Backup",
            "icon": "disk"
        }
    ]

    signal choiceChanged(string id, string value)
    signal ejectRequested(string id)

    property Item _currentPlaceRow: null
    property var _choiceValues: ({})

    onChoicesChanged: _choiceValues = ({})

    readonly property bool saving: mode === "save"
    readonly property bool savingFiles: mode === "saveFiles"
    readonly property var shown: entries.filter(entry => entry && (query === "" || String(entry.name ?? "").toLowerCase().includes(query.toLowerCase())))
    // A file with the name that the user typed is in the folder. The button then says what a
    // save does to that file.
    readonly property bool exists: saving && name !== "" && entries.some(entry => entry && entry.kind !== "folder" && entry.name === name)
    // Files from `saveFiles` that already exist in the open folder.
    readonly property var conflictFiles: savingFiles ? saveFiles.filter(file => entries.some(entry => entry && entry.kind !== "folder" && entry.name === file)) : []
    readonly property int conflictCount: conflictFiles.length
    readonly property string conflictMessage: {
        if (conflictCount === 0)
            return "";
        const folder = path.length > 0 ? path[path.length - 1] : "this folder";
        if (conflictCount === 1)
            return conflictFiles[0] + " already exists in " + folder + ". Saving replaces it.";
        if (conflictCount === 2)
            return "2 files already exist in " + folder + ". Saving replaces " + conflictFiles[0] + " and " + conflictFiles[1] + ".";
        return conflictCount + " files already exist in " + folder + ". Saving replaces them.";
    }
    readonly property string acceptText: {
        if (mode === "folder")
            return "Select";
        if (savingFiles) {
            if (conflictCount > 0)
                return "Replace " + conflictCount + " existing";
            return saveFiles.length === 1 ? "Save 1 file" : "Save " + saveFiles.length + " files";
        }
        if (saving)
            return exists ? "Replace" : "Save";
        return selected.length > 1 ? "Open " + selected.length : "Open";
    }
    readonly property bool acceptable: mode === "folder" || (savingFiles ? saveFiles.length > 0 : saving ? name !== "" : selected.length > 0)

    function _choiceOptions(choice: var): var {
        if (!choice || !choice.options || choice.options.length === 0)
            return [];
        return choice.options.map(option => typeof option === "string" ? {
                "id": option,
                "label": option
            } : {
                "id": String(option.id ?? option.label ?? ""),
                "label": String(option.label ?? option.id ?? "")
            });
    }

    function _choiceValue(choice: var): var {
        if (!choice)
            return "";
        const key = String(choice.id ?? "");
        if (key !== "" && _choiceValues[key] !== undefined)
            return _choiceValues[key];
        return choice.value;
    }

    function _choiceBool(choice: var): bool {
        const value = _choiceValue(choice);
        return value === true || value === "true";
    }

    function _choiceOptionIndex(choice: var): int {
        const options = _choiceOptions(choice);
        const value = String(_choiceValue(choice) ?? "");
        for (let i = 0; i < options.length; ++i) {
            if (options[i].id === value || options[i].label === value)
                return i;
        }
        return 0;
    }

    function _setChoice(id: string, value: string) {
        if (id === "")
            return;
        const next = Object.assign({}, _choiceValues);
        next[id] = value;
        _choiceValues = next;
        choiceChanged(id, value);
    }

    function pick(entry: var, add: bool) {
        if (!entry || entry.off === true || savingFiles)
            return;
        if (saving) {
            if (entry.kind !== "folder")
                name = entry.name;
            return;
        }
        if (many && add)
            selected = selected.includes(entry.name) ? selected.filter(item => item !== entry.name) : selected.concat([entry.name]);
        else
            selected = [entry.name];
    }

    implicitWidth: 820
    implicitHeight: 540
    radius: Metrics.radiusSurface
    color: Theme.surface
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // The places: XDG folders, bookmarks and mounted devices.
    Rectangle {
        id: side

        width: 224
        height: parent.height
        radius: parent.radius
        color: Theme.sidebar

        // The right corners of the sidebar are square.
        Rectangle {
            anchors.right: parent.right
            width: parent.radius
            height: parent.height
            color: parent.color
        }

        Flickable {
            id: sideScroll

            x: 0
            y: Metrics.space8
            width: parent.width
            height: parent.height - 2 * Metrics.space8
            contentHeight: sideSheet.height
            topMargin: Metrics.space4
            bottomMargin: Metrics.space4
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {}

            Item {
                id: sideSheet

                x: Metrics.space8
                width: sideScroll.width - 2 * Metrics.space8
                height: sideColumn.height

                StretchIndicator {
                    id: sideIndicator

                    anchors.fill: parent
                    vertical: true
                    target: root._currentPlaceRow
                    color: Theme.selected
                    radius: Metrics.radiusControl
                }

                Column {
                    id: sideColumn

                    width: parent.width

                    Repeater {
                        model: root.places

                        Item {
                            id: placeEntry

                            required property var modelData
                            required property int index
                            readonly property bool isDivider: modelData ? modelData.divider === true : false
                            readonly property bool isHeading: modelData ? modelData.heading === true : false
                            readonly property bool isItem: modelData ? !isDivider && !isHeading : false
                            readonly property string itemId: modelData && modelData.id !== undefined ? String(modelData.id) : ""
                            readonly property string itemText: modelData ? String(modelData.text ?? "") : ""
                            readonly property string itemIcon: modelData ? String(modelData.icon ?? "") : ""
                            readonly property bool isCurrent: isItem && itemId !== "" && itemId === root.place
                            readonly property bool hasEject: isItem && modelData.ejectable === true
                            readonly property string detailText: isItem ? String(modelData.detail ?? "") : ""

                            width: sideColumn.width
                            height: isDivider ? Metrics.space12 : isHeading ? (index > 0 ? Metrics.space12 : 0) + Metrics.lineCaption + Metrics.space8 : Metrics.navRowHeight
                            onIsCurrentChanged: {
                                if (isCurrent)
                                    root._currentPlaceRow = placeEntry;
                                else if (root._currentPlaceRow === placeEntry)
                                    root._currentPlaceRow = null;
                            }
                            onYChanged: if (isCurrent)
                                sideIndicator.reposition()
                            Component.onCompleted: if (isCurrent)
                                root._currentPlaceRow = placeEntry

                            Rectangle {
                                x: Metrics.padRow
                                width: parent.width - 2 * Metrics.padRow
                                height: Metrics.lineWidth
                                anchors.verticalCenter: parent.verticalCenter
                                visible: placeEntry.isDivider
                                color: Theme.line
                            }

                            Text {
                                x: Metrics.padRow
                                width: parent.width - 2 * Metrics.padRow
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Metrics.space4
                                visible: placeEntry.isHeading
                                text: placeEntry.isHeading ? placeEntry.itemText : ""
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightStrong

                                Accessible.role: Accessible.Heading
                                Accessible.name: text
                            }

                            T.AbstractButton {
                                id: placeRow

                                anchors.fill: parent
                                visible: placeEntry.isItem
                                hoverEnabled: true
                                leftPadding: Metrics.padRow
                                rightPadding: placeEntry.hasEject ? ejectButton.width + Metrics.space8 : Metrics.space8
                                onClicked: if (placeEntry.itemId !== "")
                                    root.place = placeEntry.itemId

                                Accessible.name: placeEntry.itemText

                                contentItem: Item {
                                    Icon {
                                        id: placeGlyph

                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: placeEntry.itemIcon !== ""
                                        name: placeEntry.itemIcon
                                        size: Metrics.iconSmall
                                        color: placeEntry.isCurrent ? Theme.accent : placeLabel.color

                                        Behavior on color {
                                            Tint {}
                                        }
                                    }

                                    Text {
                                        id: placeLabel

                                        anchors.left: placeGlyph.visible ? placeGlyph.right : parent.left
                                        anchors.leftMargin: placeGlyph.visible ? Metrics.iconGap : 0
                                        anchors.right: placeDetail.visible ? placeDetail.left : parent.right
                                        anchors.rightMargin: placeDetail.visible ? Metrics.space6 : 0
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: placeEntry.itemText
                                        textFormat: Text.PlainText
                                        elide: Text.ElideRight
                                        color: placeEntry.isCurrent || placeRow.hovered ? Theme.text : Theme.muted
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textBody
                                        font.weight: Metrics.weightStrong

                                        Behavior on color {
                                            Tint {}
                                        }
                                    }

                                    Text {
                                        id: placeDetail

                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: placeEntry.detailText !== ""
                                        text: placeEntry.detailText
                                        textFormat: Text.PlainText
                                        color: Theme.muted
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                    }
                                }

                                background: Rectangle {
                                    radius: Metrics.radiusControl
                                    color: placeRow.hovered && !placeEntry.isCurrent ? Theme.hover : "transparent"

                                    Behavior on color {
                                        Tint {}
                                    }

                                    FocusRing {
                                        target: placeRow
                                    }
                                }
                            }

                            IconButton {
                                id: ejectButton

                                anchors.right: parent.right
                                anchors.rightMargin: Metrics.space4
                                anchors.verticalCenter: parent.verticalCenter
                                visible: placeEntry.hasEject
                                iconName: "unplug"
                                text: "Eject " + placeEntry.itemText
                                onClicked: if (placeEntry.itemId !== "")
                                    root.ejectRequested(placeEntry.itemId)

                                ToolTip.visible: hovered
                                ToolTip.text: "Eject"
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.left: side.right
        width: Metrics.lineWidth
        height: parent.height
        color: Theme.line
    }

    Column {
        id: main

        anchors.left: side.right
        anchors.leftMargin: Metrics.space16
        anchors.right: parent.right
        anchors.rightMargin: Metrics.space16
        y: Metrics.space16
        spacing: Metrics.space12

        // What the app asks for, and the search in the open folder.
        Item {
            width: parent.width
            height: search.height

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - search.width - Metrics.space12
                elide: Text.ElideRight
                text: root.title
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            SearchField {
                id: search

                anchors.right: parent.right
                width: 190
                text: root.query
                placeholderText: "Search in " + root.path[root.path.length - 1]
                Accessible.name: placeholderText
                onTextEdited: root.query = text
            }
        }

        // The path. Each folder of the path is a button that opens that folder.
        Row {
            height: Metrics.controlHeight
            spacing: Metrics.space2

            Repeater {
                model: root.path

                Row {
                    id: step

                    required property int index
                    required property string modelData
                    readonly property bool last: index === root.path.length - 1

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space2

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: step.index > 0
                        name: "chevronRight"
                        size: Metrics.iconSmall
                        color: Theme.muted
                    }

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        flat: true
                        text: step.modelData
                        font.weight: step.last ? Metrics.weightStrong : Metrics.weightBody
                    }
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.mode !== "open"
                iconName: "plus"
                text: "New folder"

                ToolTip.visible: hovered
                ToolTip.text: "New folder"
            }
        }
    }

    // The entries of the open folder: the folders first.
    Rectangle {
        id: well

        anchors.left: main.left
        anchors.right: main.right
        anchors.top: main.bottom
        anchors.topMargin: Metrics.space8
        anchors.bottom: bottomBand.top
        anchors.bottomMargin: Metrics.space12
        radius: Metrics.radiusCard
        color: Theme.card
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.margins: Metrics.space6
            contentHeight: root.grid ? tiles.height : rows.height
            visible: root.shown.length > 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {}

            Column {
                id: rows

                width: parent.width
                spacing: Metrics.space2
                visible: !root.grid

                Repeater {
                    model: root.grid ? [] : root.shown

                    Rectangle {
                        id: entryRow

                        required property var modelData
                        readonly property bool isFolder: modelData ? modelData.kind === "folder" : false
                        readonly property string entryName: modelData ? String(modelData.name ?? "") : ""
                        readonly property string entryKind: modelData ? String(modelData.kind ?? "") : ""
                        readonly property string entryValue: modelData ? String(modelData.value ?? "") : ""
                        readonly property bool isConflict: root.savingFiles && !isFolder && entryName !== "" && root.conflictFiles.includes(entryName)
                        readonly property bool isOff: (modelData ? modelData.off === true : true) || (root.savingFiles && !isFolder && !isConflict)

                        width: rows.width
                        height: fileRow.height
                        radius: Metrics.radiusControl + 2
                        color: isConflict ? Theme.tint(Theme.warning, 0.12) : "transparent"

                        ListRow {
                            id: fileRow

                            width: Math.max(0, entryRow.width - (conflictChip.visible ? conflictChip.width + Metrics.space8 : 0))
                            enabled: !entryRow.isOff && !entryRow.isConflict
                            opacity: entryRow.isOff ? 0.4 : 1
                            icon: entryRow.isFolder ? "folder" : entryRow.entryKind === "picture" ? "image" : "file"
                            text: entryRow.entryName
                            value: entryRow.entryValue
                            selected: !root.saving && !root.savingFiles && entryRow.entryName !== "" && root.selected.includes(entryRow.entryName)
                            highlighted: root.saving && entryRow.entryName !== "" && entryRow.entryName === root.name
                            onClicked: root.pick(entryRow.modelData, true)
                        }

                        Chip {
                            id: conflictChip

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            visible: entryRow.isConflict
                            text: "Replace"
                            tone: "warning"
                        }
                    }
                }
            }

            Grid {
                id: tiles

                visible: root.grid
                columns: 4
                spacing: Metrics.space8

                Repeater {
                    model: root.grid ? root.shown : []

                    Item {
                        id: tile

                        required property var modelData
                        readonly property bool picked: root.selected.includes(modelData.name)

                        width: (well.width - 2 * Metrics.space6 - 3 * Metrics.space8) / 4
                        height: Math.round(width * 10 / 16) + Metrics.space20 + Metrics.space4

                        Rectangle {
                            id: thumb

                            width: parent.width
                            height: Math.round(width * 10 / 16)
                            radius: Metrics.radiusControl
                            border.width: tile.picked ? Metrics.focusWidth : Metrics.lineWidth
                            border.color: tile.picked ? Theme.accent : Theme.line

                            gradient: Gradient {
                                GradientStop {
                                    position: 0
                                    color: Theme.tint(tile.modelData.tone ?? Theme.accent, 0.75)
                                }

                                GradientStop {
                                    position: 1
                                    color: Theme.tint(tile.modelData.tone2 ?? Theme.target, 0.35)
                                }
                            }

                            Icon {
                                anchors.centerIn: parent
                                visible: tile.modelData.kind === "folder"
                                name: "folder"
                                size: Metrics.iconLarge
                                color: Theme.text
                            }
                        }

                        Text {
                            anchors.top: thumb.bottom
                            anchors.topMargin: Metrics.space4
                            width: parent.width
                            elide: Text.ElideMiddle
                            text: tile.modelData.name
                            color: tile.picked ? Theme.accent : Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                        }

                        TapHandler {
                            onTapped: root.pick(tile.modelData, true)
                        }
                    }
                }
            }
        }

        Loader {
            anchors.fill: parent
            active: root.shown.length === 0

            sourceComponent: EmptyState {
                iconName: root.query !== "" ? "search" : "folder"
                text: root.query !== "" ? "No match" : "No files"
            }
        }
    }

    // Extra bands above the footer: a conflict notice for SaveFiles, portal choices, then the
    // footer controls and action buttons.
    Column {
        id: bottomBand

        anchors.left: main.left
        anchors.right: main.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Metrics.space16
        spacing: Metrics.space10

        InlineMessage {
            width: parent.width
            visible: root.savingFiles && root.conflictCount > 0
            kind: "warning"
            text: root.conflictMessage
        }

        // Portal choices (menus and check boxes) stay above the footer so the action row stays calm.
        Flow {
            id: choicesFlow

            width: parent.width
            visible: root.choices.length > 0
            spacing: Metrics.space12

            Repeater {
                model: root.choices

                Item {
                    id: choiceItem

                    required property var modelData
                    readonly property string choiceId: modelData ? String(modelData.id ?? "") : ""
                    readonly property string choiceLabel: modelData ? String(modelData.label ?? "") : ""
                    readonly property var optionList: root._choiceOptions(modelData)
                    readonly property bool isMenu: optionList.length > 0

                    width: Math.min(isMenu ? menuChoice.implicitWidth : toggleChoice.implicitWidth, choicesFlow.width)
                    height: Metrics.controlHeight

                    Row {
                        id: menuChoice

                        visible: choiceItem.isMenu
                        height: parent.height
                        spacing: Metrics.space8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, Math.max(0, choicesFlow.width - menuBox.width - menuChoice.spacing))
                            elide: Text.ElideRight
                            text: choiceItem.choiceLabel
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }

                        ComboBox {
                            id: menuBox

                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(220, implicitWidth)
                            height: Metrics.controlHeight
                            model: choiceItem.optionList.map(item => item.label)
                            currentIndex: root._choiceOptionIndex(choiceItem.modelData)
                            Accessible.name: choiceItem.choiceLabel
                            onActivated: index => {
                                const picked = choiceItem.optionList[index];
                                if (picked !== undefined)
                                    root._setChoice(choiceItem.choiceId, picked.id);
                            }
                        }
                    }

                    CheckBox {
                        id: toggleChoice

                        visible: !choiceItem.isMenu
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, choicesFlow.width)
                        text: choiceItem.choiceLabel
                        checked: root._choiceBool(choiceItem.modelData)
                        onToggled: root._setChoice(choiceItem.choiceId, checked ? "true" : "false")
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: Metrics.lineWidth
            visible: root.choices.length > 0
            color: Theme.line
        }

        // The name of the file for a save, the kind of file for an open, the file summary for
        // SaveFiles, and the two answers.
        Item {
            id: foot

            width: parent.width
            height: root.saving ? Metrics.fieldHeight : Metrics.controlHeight

            TextField {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.saving
                width: Math.max(0, parent.width - answers.width - Metrics.space12)
                text: root.name
                placeholderText: "Name of the file"
                Accessible.name: placeholderText
                onTextEdited: root.name = text
            }

            ComboBox {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.mode === "open" && root.filters.length > 1
                width: 190
                model: root.filters
                Accessible.name: "Kind of file"
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.savingFiles && root.saveFiles.length > 0
                width: Math.max(0, parent.width - answers.width - Metrics.space12)
                spacing: Metrics.space8

                Chip {
                    id: saveCountChip

                    anchors.verticalCenter: parent.verticalCenter
                    text: root.saveFiles.length === 1 ? "1 file" : root.saveFiles.length + " files"
                    tone: "neutral"
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, parent.width - saveCountChip.width - parent.spacing)
                    elide: Text.ElideRight
                    text: root.saveFiles.join(", ")
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                }
            }

            Row {
                id: answers

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.gap

                Button {
                    flat: true
                    text: "Cancel"
                }

                Button {
                    highlighted: true
                    enabled: root.acceptable
                    text: root.acceptText
                }
            }
        }
    }
}
