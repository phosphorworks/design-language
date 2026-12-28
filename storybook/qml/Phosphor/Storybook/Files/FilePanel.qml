// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Apps

// One of the two panels of the file manager. The two panels are the same: each has its tabs, its
// path and its list. The panel with the keyboard has the accent edge of a focused window.
//
// The tabs of a panel are in the row of the window, above the panel. `tabs` is for a panel that
// is not below that row: it puts the tabs above the path. A tab is the entry of a `TabStrip`.
//
// The list is dense: a row has the height of a control. `cursor` is the row that the keys act on.
// It has the plate of a selected item in the panel with the keyboard, and a frame in the other
// panel. `marked` is the list of the names that an action takes: a marked row has a check and the
// accent color. A hidden file is dim.
//
// `view` is how the panel shows a folder. Each panel has its own view. "details" is a list with
// the size and the date. "list" has only the names, in more than one column. "icons" has an icon
// for each file, and "thumbnails" has a picture of its content. "columns" has one folder in each
// column. The button at the right of the path opens the list of views, and `viewMenu` shows it.
// `iconSize` is the size of an icon or of a picture, from 0 to 1.
//
// Three more values are states of the panel and not views of a folder. "preview" shows the file
// below the cursor of the other panel. "busy" is a folder that loads, and "error" is a place that
// does not answer.
Rectangle {
    id: root

    property var entries: []
    property int cursor: 0
    property var marked: []
    property bool active: false
    property var path: ["Home"]
    // The state of the path bar. `pathMode` is "edit", "complete" or "error" for the field.
    // "folders" opens the list of an arrow, and "hidden" the list of the three dots. "menu" opens
    // the menu of the bar, and "drop" shows files above a part. `pathAt` is the part that "folders" and
    // "drop" are for. `pathItems` is the list that "folders" and "complete" show, and
    // `pathMessage` is the cause of "error". `pathAlways` is the setting that always shows the
    // path as text.
    property string pathText
    property string pathChip
    property string pathMode
    property int pathAt: 0
    property var pathItems: []
    property string pathMessage
    property int pathLimit: wide ? 4 : 2
    property bool pathAlways: false
    property string placeIcon: "home"
    property var tabs: []
    property int tab: 0
    property string free
    property real freeLevel: -1
    property string filter
    property string view: "details"
    property bool viewMenu: false
    property real iconSize: 0.4
    property bool showHidden: true
    property string sortKey: "name"
    // For "columns": the folders from left to right, each { items, current }.
    property var trail: []
    // For "preview": { name, kind, facts } with the facts as pairs of a name and a value.
    property var preview: ({})
    property string errorText

    signal picked(int index)
    signal placesRequested

    readonly property var shown: entries.filter(entry => (showHidden || entry.hidden !== true) && (filter === "" || entry.kind === "up" || entry.name.toLowerCase().includes(filter.toLowerCase())))
    readonly property bool wide: width >= 470
    // The room for the date at the right of the size. The date has room at each text size.
    readonly property real dateColumn: wide ? Math.max(128, Math.ceil(dateMetrics.advanceWidth) + Metrics.space12) : 0
    readonly property var views: [["details", "viewDetails", "Details"], ["list", "viewList", "List"], ["icons", "viewIcons", "Icons"], ["thumbnails", "viewThumbnails", "Thumbnails"], ["columns", "equalize", "Columns"]]
    // The view is a view of a folder, and not a state of the panel.
    readonly property bool folder: views.some(entry => entry[0] === view)

    TextMetrics {
        id: dateMetrics

        font.family: Metrics.fontMono
        font.pixelSize: Metrics.textLabel
        font.weight: Metrics.weightBody
        text: "2026-12-10 09:29"
    }
    readonly property bool flat: folder && view !== "columns"
    readonly property int count: shown.filter(entry => entry.kind !== "up").length
    readonly property Item placeItem: bar.placeItem
    // The place has almost no free space.
    readonly property bool full: freeLevel > 0.9
    // The item that the keys act on: the row of the cursor, or the selected item of the last column.
    readonly property var _item: {
        if (flat)
            return shown[cursor] ?? null;
        const column = view === "columns" ? trail.filter(part => (part.current ?? -1) >= 0).pop() : undefined;
        return column ? column.items[column.current] ?? null : null;
    }
    readonly property var _picked: shown.filter(entry => marked.includes(entry.name))
    readonly property int _hidden: showHidden ? 0 : entries.filter(entry => entry.hidden === true).length
    // The rows do not show the size and the date of the item, so the foot shows them.
    readonly property bool _itemInFoot: marked.length === 0 && _item !== null && _item.kind !== "up" && (view === "columns" || (active && flat && (view !== "details" || !wide)))
    readonly property string _lead: {
        if (marked.length > 0)
            return marked.length + " marked";
        if (_itemInFoot)
            return _item.name;
        if (flat && filter !== "")
            return count + " of " + entries.filter(entry => entry.kind !== "up").length + " shown";
        return "";
    }
    readonly property string _rest: {
        if (marked.length > 0)
            return FilesSamples.summary(_picked);
        if (_itemInFoot)
            return [_item.size, _item.date].filter(part => part !== undefined).join(" · ");
        if (!flat || (filter !== "" && count === 0))
            return "";
        return FilesSamples.summary(shown) + (_hidden > 0 ? " · " + _hidden + " hidden" : "");
    }

    radius: Metrics.radiusCard
    color: Theme.card
    // The same edge as the pane of a terminal that takes the keys and as the focused window.
    border.width: active ? Metrics.focusWidth : Metrics.lineWidth
    border.color: active ? Theme.accent : Theme.line
    clip: true

    TapHandler {
        gesturePolicy: TapHandler.WithinBounds
        onTapped: root.picked(-1)
    }

    Column {
        id: head

        // A list of the path bar opens above the files.
        z: 1

        x: Metrics.space8
        y: Metrics.space8
        width: parent.width - 2 * Metrics.space8
        spacing: Metrics.space6

        // The tabs of a panel that is not below the row of the window.
        Loader {
            width: parent.width
            active: root.tabs.length > 0
            visible: active
            sourceComponent: TabStrip {
                // The panel with the keyboard has bright tabs.
                active: root.active
                model: root.tabs
                current: root.tab
            }
        }

        // The place and the path. The place opens the list of places. During a filter, the field
        // of the filter is in the place of the button of the view.
        Item {
            width: parent.width
            height: Metrics.controlHeight

            PathBar {
                id: bar

                readonly property bool field: ["edit", "complete", "error"].includes(root.pathMode)

                width: parent.width - Metrics.space8 - (root.filter !== "" ? 170 : viewButton.width)
                parts: root.path
                placeIcon: root.placeIcon
                // The path as text. With no `pathText`, the place and the parts give it.
                text: root.pathText !== "" ? root.pathText : (({
                            "home": "/home/",
                            "disk": "/run/media/nlavender/",
                            "network": "sftp://"
                        })[root.placeIcon] ?? "/") + root.path.map(entry => entry.text ?? entry).join("/")
                chip: root.pathChip
                // The state of each story is fixed. A change that the bar makes itself is an
                // interaction of the user, so these can be bindings here.
                editing: bar.field
                alwaysText: root.pathAlways
                limit: root.pathLimit
                foldersOf: root.pathMode === "folders" ? root.pathAt : -2
                folders: root.pathMode === "folders" ? root.pathItems : []
                foldOpen: root.pathMode === "hidden"
                completions: root.pathMode === "complete" ? root.pathItems.map(name => ({
                            "text": name,
                            "icon": "folder"
                        })) : []
                completionIndex: root.pathMode === "complete" ? 0 : -1
                errorText: root.pathMode === "error" ? root.pathMessage : ""
                dropIndex: root.pathMode === "drop" ? root.pathAt : -1
                dropText: root.pathMode === "drop" ? "Copy 3 items to " + (root.path[root.pathAt].text ?? root.path[root.pathAt]) : ""
                onPlacesRequested: root.placesRequested()

                // The menu of the bar, which the app gives.
                OpenMenu {
                    x: Math.max(0, parent.width - width - Metrics.space20 * 2)
                    y: parent.height - Metrics.space4
                    visible: root.pathMode === "menu"
                    entries: [
                        {
                            "text": "Copy the path",
                            "icon": "copy"
                        },
                        {
                            "text": "Paste a path and go",
                            "icon": "paste"
                        },
                        {
                            "text": "Edit the path",
                            "icon": "edit",
                            "keys": ["Ctrl", "L"]
                        },
                        {
                            "text": "Show the path as text",
                            "icon": "text",
                            "checked": root.pathAlways
                        },
                        {
                            "line": true
                        },
                        {
                            "text": "Open in a new tab",
                            "icon": "tabNew"
                        },
                        {
                            "text": "Open in the other panel",
                            "icon": "swap"
                        },
                        {
                            "text": "Open a terminal here",
                            "icon": "terminal"
                        }
                    ]
                }
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: root.filter === ""
                spacing: Metrics.space8

                // The view of the panel. The icon is the view that the panel has now.
                IconButton {
                    id: viewButton

                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.folder
                    iconName: (root.views.find(entry => entry[0] === root.view) ?? root.views[0])[1]
                    text: "View of the panel"
                    color: root.viewMenu ? Theme.accent : hovered || down ? Theme.text : Theme.muted
                    onClicked: root.viewMenu = !root.viewMenu
                }
            }

            Loader {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                active: root.filter !== ""

                sourceComponent: SearchField {
                    width: 170
                    text: root.filter
                    placeholderText: "Filter"
                    Accessible.name: "Filter of the panel"
                }
            }
        }
    }

    // The names of the columns. The arrow is on the column that orders the list.
    Item {
        id: columns

        anchors.top: head.bottom
        anchors.topMargin: Metrics.space4
        x: Metrics.space8
        width: parent.width - 2 * Metrics.space8
        height: root.view === "details" ? Metrics.space20 : 0
        visible: root.view === "details"

        Row {
            x: Metrics.space8 + Metrics.iconSmall + Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space2

            Text {
                text: "Name"
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.sortKey === "name"
                name: "chevronUp"
                size: 10
                color: Theme.muted
            }
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: root.dateColumn + Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            text: "Size"
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            visible: root.wide
            text: "Changed"
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }
    }

    Item {
        id: body

        anchors.top: columns.bottom
        anchors.bottom: foot.top
        x: Metrics.space8
        width: parent.width - 2 * Metrics.space8
        clip: true

        // The list of the folder.
        Loader {
            anchors.fill: parent
            active: root.view === "details" && root.shown.length > 0

            sourceComponent: Column {
                Repeater {
                    model: root.shown

                    Rectangle {
                        id: row

                        required property int index
                        required property var modelData
                        readonly property bool current: index === root.cursor
                        readonly property bool mark: root.marked.includes(modelData.name)

                        width: parent.width
                        height: Metrics.controlHeight - Metrics.space2
                        radius: Metrics.radiusInner
                        color: current && root.active ? Theme.selected : hover.hovered ? Theme.hover : "transparent"
                        border.width: current && !root.active ? Metrics.lineWidth : 0
                        border.color: Theme.line
                        opacity: modelData.hidden === true ? 0.5 : 1

                        HoverHandler {
                            id: hover
                        }

                        TapHandler {
                            gesturePolicy: TapHandler.WithinBounds
                            onTapped: root.picked(row.index)
                        }

                        Icon {
                            id: picture

                            x: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            name: row.mark ? "check" : FilesSamples.icon(row.modelData.kind)
                            size: Metrics.iconSmall
                            color: row.mark ? Theme.accent : row.modelData.kind === "folder" ? Theme.text : Theme.muted
                        }

                        Text {
                            anchors.left: picture.right
                            anchors.leftMargin: Metrics.space8
                            anchors.right: size.left
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideMiddle
                            text: row.modelData.name
                            color: row.mark ? Theme.accent : Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: row.modelData.kind === "folder" ? Metrics.weightStrong : Metrics.weightBody
                        }

                        Text {
                            id: size

                            anchors.right: parent.right
                            anchors.rightMargin: root.dateColumn + Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.size ?? ""
                            color: row.mark ? Theme.accent : Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.wide
                            text: row.modelData.date ?? ""
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }

        // Only the names, in columns from top to bottom. The view has more files in the same space.
        Loader {
            anchors.fill: parent
            active: root.view === "list" && root.shown.length > 0

            sourceComponent: Grid {
                id: names

                readonly property real cell: Math.floor(body.width / Math.max(1, Math.floor(body.width / 190)))

                flow: Grid.TopToBottom
                rows: Math.max(1, Math.floor(body.height / (Metrics.controlHeight - Metrics.space2)))

                Repeater {
                    model: root.shown

                    Rectangle {
                        id: name

                        required property int index
                        required property var modelData
                        readonly property bool current: index === root.cursor
                        readonly property bool mark: root.marked.includes(modelData.name)

                        width: names.cell
                        height: Metrics.controlHeight - Metrics.space2
                        radius: Metrics.radiusInner
                        color: current && root.active ? Theme.selected : "transparent"
                        border.width: current && !root.active ? Metrics.lineWidth : 0
                        border.color: Theme.line
                        opacity: modelData.hidden === true ? 0.5 : 1

                        TapHandler {
                            gesturePolicy: TapHandler.WithinBounds
                            onTapped: root.picked(name.index)
                        }

                        Icon {
                            id: nameIcon

                            x: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            name: name.mark ? "check" : FilesSamples.icon(name.modelData.kind)
                            size: Metrics.iconSmall
                            color: name.mark ? Theme.accent : name.modelData.kind === "folder" ? Theme.text : Theme.muted
                        }

                        Text {
                            anchors.left: nameIcon.right
                            anchors.leftMargin: Metrics.space8
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            elide: Text.ElideMiddle
                            text: name.modelData.name
                            color: name.mark ? Theme.accent : Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: name.modelData.kind === "folder" ? Metrics.weightStrong : Metrics.weightBody
                        }
                    }
                }
            }
        }

        // Icons and thumbnails: a grid of cells, each with a picture and the name below it. An
        // icon is the kind of the file. A thumbnail is its content, for a file that has a picture.
        Loader {
            anchors.fill: parent
            active: (root.view === "icons" || root.view === "thumbnails") && root.shown.length > 0

            sourceComponent: Grid {
                id: tiles

                readonly property bool thumbs: root.view === "thumbnails"
                readonly property real wanted: thumbs ? 110 + root.iconSize * 140 : 72 + root.iconSize * 60
                readonly property int perRow: Math.max(1, Math.floor(body.width / wanted))
                readonly property real cell: Math.floor(body.width / perRow)
                readonly property real picture: thumbs ? Math.round((cell - 2 * Metrics.space8) * 10 / 16) : Math.round(24 + root.iconSize * 40)

                columns: perRow

                Repeater {
                    // The entry that goes up is in the path, so a grid does not show it.
                    model: root.shown.filter(entry => entry.kind !== "up")

                    Rectangle {
                        id: tile

                        required property var modelData
                        readonly property bool current: modelData.name === (root.shown[root.cursor] ?? ({})).name
                        readonly property bool mark: root.marked.includes(modelData.name)
                        readonly property bool shows: tiles.thumbs && modelData.kind === "picture"

                        width: tiles.cell
                        height: tiles.picture + Metrics.space8 + Metrics.space6 + label.height + Metrics.space8
                        radius: Metrics.radiusControl
                        color: current && root.active ? Theme.selected : "transparent"
                        border.width: current && !root.active ? Metrics.lineWidth : 0
                        border.color: Theme.line
                        opacity: modelData.hidden === true ? 0.5 : 1

                        TapHandler {
                            gesturePolicy: TapHandler.WithinBounds
                            onTapped: root.picked(root.shown.indexOf(tile.modelData))
                        }

                        Item {
                            id: face

                            anchors.horizontalCenter: parent.horizontalCenter
                            y: Metrics.space8
                            width: tiles.thumbs ? parent.width - 2 * Metrics.space8 : tiles.picture
                            height: tiles.picture

                            // The content of a picture.
                            Rectangle {
                                anchors.fill: parent
                                visible: tile.shows
                                radius: Metrics.radiusInner
                                border.width: Metrics.lineWidth
                                border.color: Theme.line

                                gradient: Gradient {
                                    GradientStop {
                                        position: 0
                                        color: Theme.tint(FilesSamples.tone(tile.modelData.name, 0), 0.7)
                                    }

                                    GradientStop {
                                        position: 1
                                        color: Theme.tint(FilesSamples.tone(tile.modelData.name, 1), 0.35)
                                    }
                                }
                            }

                            // A file with no picture has its icon on a plate in the thumbnails, so
                            // that the cells stay in line.
                            Rectangle {
                                anchors.fill: parent
                                visible: tiles.thumbs && !tile.shows
                                radius: Metrics.radiusInner
                                color: Theme.field
                            }

                            Icon {
                                anchors.centerIn: parent
                                visible: !tile.shows
                                name: FilesSamples.icon(tile.modelData.kind)
                                size: tiles.thumbs ? Metrics.iconLarge + 6 : tiles.picture
                                color: tile.modelData.kind === "folder" ? Theme.text : Theme.muted
                            }

                            // The mark of a marked file, at the corner of its picture.
                            Rectangle {
                                anchors.right: parent.right
                                anchors.rightMargin: tiles.thumbs ? Metrics.space4 : -Metrics.space6
                                y: tiles.thumbs ? Metrics.space4 : -Metrics.space4
                                visible: tile.mark
                                width: Metrics.space16 + 2
                                height: width
                                radius: width / 2
                                color: Theme.accent

                                Icon {
                                    anchors.centerIn: parent
                                    name: "check"
                                    size: Metrics.space12
                                    color: Theme.ink
                                }
                            }
                        }

                        Text {
                            id: label

                            anchors.top: face.bottom
                            anchors.topMargin: Metrics.space6
                            x: Metrics.space6
                            width: parent.width - 2 * Metrics.space6
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WrapAnywhere
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            text: tile.modelData.name
                            color: tile.mark ? Theme.accent : Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }

        // The folders in columns: each column is one folder, and the next column is the folder
        // that is selected in it.
        Loader {
            anchors.fill: parent
            active: root.view === "columns"

            sourceComponent: Row {
                Repeater {
                    model: root.trail

                    Item {
                        id: column

                        required property int index
                        required property var modelData

                        width: Math.floor(body.width / root.trail.length)
                        height: body.height

                        Rectangle {
                            anchors.right: parent.right
                            visible: column.index < root.trail.length - 1
                            width: Metrics.lineWidth
                            height: parent.height
                            color: Theme.line
                        }

                        Column {
                            width: parent.width - Metrics.space6

                            Repeater {
                                model: column.modelData.items

                                Rectangle {
                                    id: cell

                                    required property int index
                                    required property var modelData
                                    readonly property bool current: index === column.modelData.current
                                    readonly property bool last: column.index === root.trail.length - 1

                                    width: parent.width
                                    height: Metrics.controlHeight - Metrics.space2
                                    radius: Metrics.radiusInner
                                    color: current ? (last && root.active ? Theme.selected : Theme.hover) : "transparent"

                                    Icon {
                                        id: cellIcon

                                        x: Metrics.space8
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: FilesSamples.icon(cell.modelData.kind)
                                        size: Metrics.iconSmall
                                        color: cell.modelData.kind === "folder" ? Theme.text : Theme.muted
                                    }

                                    Text {
                                        anchors.left: cellIcon.right
                                        anchors.leftMargin: Metrics.space8
                                        anchors.right: parent.right
                                        anchors.rightMargin: Metrics.space20
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideMiddle
                                        text: cell.modelData.name
                                        color: Theme.text
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textBody
                                        font.weight: Metrics.weightBody
                                    }

                                    Icon {
                                        anchors.right: parent.right
                                        anchors.rightMargin: Metrics.space4
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: cell.modelData.kind === "folder"
                                        name: "chevronRight"
                                        size: Metrics.iconSmall
                                        color: Theme.muted
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // The file below the cursor of the other panel: its picture, and its facts as pairs of a
        // name and a value.
        Loader {
            anchors.fill: parent
            active: root.view === "preview"

            sourceComponent: Column {
                spacing: Metrics.space12

                Rectangle {
                    width: parent.width
                    height: Math.round(Math.min(parent.height * 0.6, width * 9 / 16))
                    radius: Metrics.radiusControl
                    border.width: Metrics.lineWidth
                    border.color: Theme.line

                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: Theme.tint(Theme.accent, 0.55)
                        }

                        GradientStop {
                            position: 1
                            color: Theme.tint(Theme.accent, 0.3)
                        }
                    }

                    Icon {
                        anchors.centerIn: parent
                        visible: root.preview.kind !== "picture"
                        name: FilesSamples.icon(root.preview.kind ?? "text")
                        size: Metrics.iconLarge
                    }
                }

                Text {
                    width: parent.width
                    elide: Text.ElideMiddle
                    text: root.preview.name ?? ""
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textHeading
                    font.weight: Metrics.weightStrong
                }

                Column {
                    width: parent.width

                    Repeater {
                        model: root.preview.facts ?? []

                        Item {
                            id: fact

                            required property var modelData

                            width: parent.width
                            height: Metrics.controlHeight - Metrics.space4

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: fact.modelData[0]
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightBody
                            }

                            Text {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: fact.modelData[1]
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }
                }
            }
        }

        Loader {
            anchors.fill: parent
            active: root.flat && root.shown.length === 0

            sourceComponent: EmptyState {
                iconName: root.filter !== "" ? "search" : "folder"
                text: root.filter !== "" ? "No match" : "No files"
            }
        }

        Loader {
            anchors.centerIn: parent
            active: root.view === "busy"

            sourceComponent: Spinner {
                size: Metrics.iconLarge
            }
        }

        Loader {
            anchors.fill: parent
            active: root.view === "error"

            sourceComponent: EmptyState {
                iconName: "wifiOff"
                text: root.errorText

                Button {
                    text: "Connect again"
                }
            }
        }
    }

    // The state of the folder, where the eye goes after the list. The left part is the answer to
    // "what does an action take": the marked items with their size. With no marked item, it is
    // the content of the folder. In a view that has no column for the size or the date, the panel
    // with the keyboard shows the item below the cursor there. The right part is the free space
    // of the place, because the other panel is the target of a copy.
    Item {
        id: foot

        anchors.bottom: parent.bottom
        x: Metrics.space8 + Metrics.space8
        width: parent.width - 2 * x
        height: Metrics.controlHeight

        Rectangle {
            x: -Metrics.space8
            width: parent.width + 2 * Metrics.space8
            height: Metrics.lineWidth
            visible: root.folder
            color: Theme.line
            opacity: 0.6
        }

        Text {
            id: lead

            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, space.x - Metrics.space16)
            elide: Text.ElideMiddle
            text: root._lead
            color: root.marked.length > 0 ? Theme.accent : Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightStrong
        }

        Text {
            anchors.left: lead.right
            anchors.leftMargin: lead.text === "" ? 0 : Metrics.space8
            anchors.right: space.left
            anchors.rightMargin: Metrics.space16
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root._rest
            color: lead.text === "" ? Theme.text : Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }

        Row {
            id: space

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: root.freeLevel >= 0 && root.view !== "preview" && root.view !== "error"
            spacing: Metrics.space8

            Meter {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.wide
                width: 56
                value: Math.max(0, root.freeLevel)
                color: root.full ? Theme.warning : Theme.muted
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.free + " free"
                color: root.full ? Theme.warning : Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }
        }
    }

    // The list of views. It opens from the button of the view. The current view has the check, and
    // each view has its key. The size is for the views that have a picture.
    Loader {
        anchors.right: parent.right
        anchors.rightMargin: Metrics.space8
        y: head.y + head.height + Metrics.space4
        active: root.viewMenu && root.folder

        sourceComponent: Rectangle {
            width: 250
            height: menu.height + 2 * Metrics.space6
            radius: Metrics.radiusCard
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            Column {
                id: menu

                x: Metrics.space6
                y: Metrics.space6
                width: parent.width - 2 * Metrics.space6

                Repeater {
                    model: root.views

                    ListRow {
                        required property int index
                        required property var modelData

                        width: parent.width
                        icon: modelData[1]
                        text: modelData[2]
                        value: "Ctrl+" + (index + 1)
                        selected: modelData[0] === root.view
                        onClicked: {
                            root.view = modelData[0];
                            root.viewMenu = false;
                        }
                    }
                }

                Loader {
                    width: parent.width
                    active: root.view === "icons" || root.view === "thumbnails"
                    visible: active

                    sourceComponent: Item {
                        height: Metrics.rowHeight

                        Rectangle {
                            x: Metrics.space8
                            width: parent.width - 2 * Metrics.space8
                            height: Metrics.lineWidth
                            color: Theme.line
                        }

                        Text {
                            x: Metrics.padRow
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Size"
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }

                        Slider {
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: 130
                            valueVisible: false
                            value: root.iconSize
                            Accessible.name: "Size of the pictures"
                            onMoved: root.iconSize = value
                        }
                    }
                }
            }
        }
    }
}
