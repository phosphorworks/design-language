// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Apps

// The file manager: two panels that are the same. An action takes the marked files of the panel
// with the keyboard, and the other panel is the target. The window has no bar of keys. The bottom
// of each panel tells the state of its folder. The list of commands has each action with its key.
//
// The desktop draws the title bar: the icon, the title and the window buttons. The row below it
// is the row of each app of the suite. Here it has the tabs of the two panels, and the controls of
// the app at its right end. Controls in the title bar can come back with the Phosphor compositor
// (phosphorworks/workspace#6).
//
// Each panel has its own tabs, as in Total Commander and Double Commander. The tabs of a panel
// are above that panel, so the row has two parts with the gap of the panels between them. A tab
// has the name of its folder. A chip names the server of a folder that is not on this computer.
// The chip "locked" is a tab that stays on its folder. A mark shows a task that writes to
// the folder of the tab. The tabs of the panel with the keyboard are bright, and the tabs of the
// other panel are dim. In a narrow window, the row has the tabs of the top panel, and the bottom
// panel has its tabs above its path.
//
// A side can give `tabs`, a list of names or of entries of `TabStrip`, and `tab`, the current
// tab. The current tab takes the name of the folder of its panel. `overlay` "tabdrag" shows a
// tab of the left panel on its way to the right panel.
//
// `side` is the panel with the keyboard, "left" or "right". `leftSide` and `rightSide` change the sample
// of a panel: each is an object with the properties of FilePanel. `mode` is "panels", or "compare"
// for the comparison of the two folders. `overlay` shows one surface above the panels: "copy",
// "move", "conflict", "delete", "folder", "rename", "connect", "places", "queue" or "commands".
WindowFrame {
    id: root

    property string side: "left"
    property var leftSide: ({})
    property var rightSide: ({})
    property string mode: "panels"
    property string overlay
    property string overlayVariant
    property var queue: []
    // The panels are side by side, or one above the other for a narrow window.
    property bool stacked: false

    readonly property var _marked: (side === "left" ? leftSide.marked : rightSide.marked) ?? []
    readonly property int _count: Math.max(1, _marked.length)
    // With no marked file, an action takes the file below the cursor.
    readonly property var _panel: side === "left" ? leftSide : rightSide
    readonly property var _entries: _panel.entries ?? (side === "left" ? FilesSamples.projects : FilesSamples.backup)
    readonly property string _below: (_entries[_panel.cursor ?? (side === "left" ? 2 : 0)] ?? ({})).name ?? ""
    readonly property string _what: _count === 1 ? (_marked[0] ?? _below) : _count + " items"
    readonly property string _target: side === "left" ? "Backup" : "Projects"
    // The folders that the panels start with.
    readonly property var _leftPath: ["nlavender", "Projects"]
    readonly property var _rightPath: ["Backup"]
    readonly property var _leftTabs: _tabsOf(leftSide, ["Projects", "Downloads"], _leftPath, "left")
    readonly property var _rightTabs: _tabsOf(rightSide, ["Backup"], _rightPath, "right")
    readonly property bool _dialog: ["copy", "move", "conflict", "delete", "folder", "rename", "connect"].includes(overlay)

    // The tabs of a panel. The current tab has the name of the folder of the panel. A folder of a
    // server has the name of the server as a chip. The tab of the folder that the first task
    // writes to has the mark of that task.
    function _tabsOf(part: var, names: var, path: var, name: string): var {
        const folder = part.path ?? path;
        const current = part.tab ?? 0;
        const task = queue.length > 0 && name !== side ? queue[0] : null;
        return (part.tabs ?? names).map((entry, index) => {
            const tab = typeof entry === "string" ? {
                "text": entry
            } : Object.assign({}, entry);
            if (index !== current)
                return tab;
            // A panel that shows a file of the other panel keeps the name of its folder.
            if (part.view !== "preview")
                tab.text = folder[folder.length - 1].text ?? folder[folder.length - 1];
            if (part.placeIcon === "network" && folder.length > 1)
                tab.chip = folder[0];
            if (task !== null) {
                tab.status = task.status === "failed" ? "failed" : "working";
                tab.value = task.value ?? -1;
            }
            return tab;
        });
    }

    implicitWidth: 1180
    implicitHeight: 660
    icon: "cresset"
    title: "Cresset"
    focused: true
    Component.onCompleted: {
        // The logo of the app. The set of the library has the logo of the suite only.
        if (!Icons.has("cresset"))
            Icons.register("cresset", {
                "box": [184, 184, 656],
                "d": "M512 212C536 292 572 342 580 404C596 380 612 344 618 300C664 372 672 470 622 548C560 572 464 572 402 548C352 470 360 372 406 300C412 344 428 380 444 404C452 342 488 292 512 212ZM318 548C356 704 668 704 706 548C640 624 384 624 318 548ZM482 668C494 726 504 772 512 812C520 772 530 726 542 668Z"
            });
    }

    // The row of the window. The desktop draws the title bar, so the tabs of the two panels and
    // the controls of the app are in this row.
    TabRow {
        id: tabRow

        // The width of one panel. It is the same as the width of a cell of the panels.
        readonly property real cell: root.stacked ? room : Math.floor((width - 3 * Metrics.space8) / 2)

        Repeater {
            model: root.stacked ? ["left"] : ["left", "right"]

            TabStrip {
                required property string modelData
                required property int index

                x: index * (tabRow.cell + Metrics.space8)
                anchors.verticalCenter: parent.verticalCenter
                width: index === 0 ? tabRow.cell : tabRow.room - x
                // The panel with the keyboard has bright tabs.
                opacity: root.side === modelData ? 1 : 0.6
                model: modelData === "left" ? root._leftTabs : root._rightTabs
                current: (modelData === "left" ? root.leftSide.tab : root.rightSide.tab) ?? 0
                onPicked: root.side = modelData

                Accessible.name: modelData === "left" ? "Tabs of the left panel" : "Tabs of the right panel"
            }
        }

        // A tab on its way to the other panel: the tab, and the line of the place that it gets.
        // The tab is above the button for a new tab of that panel.
        Item {
            x: tabRow.cell + Metrics.space8
            height: parent.height
            visible: root.overlay === "tabdrag" && !root.stacked

            Rectangle {
                x: 220 + Metrics.space2 / 2 - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: Metrics.focusWidth
                height: Metrics.controlHeight
                radius: width / 2
                color: Theme.focus
            }

            WindowTab {
                x: 220 + Metrics.space12
                y: (parent.height - height) / 2 + Metrics.space6
                width: 150
                opacity: 0.9
                current: true
                closable: false
                // It is a picture of the tab, not a second tab.
                enabled: false
                text: "Downloads"

                Accessible.ignored: true
            }
        }

        tools: [
            // The queue. It shows only while a task runs or waits, with the state of the first task.
            Rectangle {
                id: queueChip

                anchors.verticalCenter: parent.verticalCenter
                visible: root.queue.length > 0
                width: queueRow.width + 2 * Metrics.space10
                height: Metrics.controlHeight
                radius: height / 2
                color: root.overlay === "queue" ? Theme.selected : queueHover.hovered ? Theme.hover : "transparent"

                Accessible.role: Accessible.Button
                Accessible.name: "Tasks"
                Accessible.onPressAction: root.overlay = root.overlay === "queue" ? "" : "queue"

                Row {
                    id: queueRow

                    anchors.centerIn: parent
                    spacing: Metrics.space6

                    StatusMark {
                        anchors.verticalCenter: parent.verticalCenter
                        status: (root.queue[0] ?? ({})).status === "failed" ? "failed" : "working"
                        value: (root.queue[0] ?? ({})).value ?? -1
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.queue.length
                        color: root.overlay === "queue" ? Theme.accent : Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textLabel
                    }
                }

                HoverHandler {
                    id: queueHover
                }

                TapHandler {
                    onTapped: root.overlay = root.overlay === "queue" ? "" : "queue"
                }
            },
            IconButton {
                iconName: "search"
                text: "Find files"
            },
            IconButton {
                iconName: "commands"
                text: "Commands"
                onClicked: root.overlay = root.overlay === "commands" ? "" : "commands"
            }
        ]
    }

    Item {
        id: area

        anchors.fill: parent
        anchors.margins: Metrics.space8
        anchors.topMargin: tabRow.height + Metrics.space8

        // The two panels.
        Loader {
            id: panels

            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width
            active: root.mode === "panels"

            sourceComponent: Grid {
                id: pair

                readonly property real gap: Metrics.space8
                readonly property real cellWidth: root.stacked ? width : Math.floor((width - gap) / 2)
                readonly property real cellHeight: root.stacked ? Math.floor((height - gap) / 2) : height

                columns: root.stacked ? 1 : 2
                spacing: gap

                FilePanel {
                    id: first

                    width: pair.cellWidth
                    height: pair.cellHeight
                    active: root.side === "left"
                    entries: root.leftSide.entries ?? FilesSamples.projects
                    cursor: root.leftSide.cursor ?? 2
                    marked: root.leftSide.marked ?? []
                    path: root.leftSide.path ?? root._leftPath
                    placeIcon: root.leftSide.placeIcon ?? "home"
                    pathText: root.leftSide.pathText ?? ""
                    pathChip: root.leftSide.pathChip ?? ""
                    pathMode: root.leftSide.pathMode ?? ""
                    pathAt: root.leftSide.pathAt ?? 0
                    pathItems: root.leftSide.pathItems ?? []
                    pathMessage: root.leftSide.pathMessage ?? ""
                    pathAlways: root.leftSide.pathAlways ?? false
                    free: root.leftSide.free ?? "182 GB"
                    freeLevel: root.leftSide.freeLevel ?? 0.64
                    filter: root.leftSide.filter ?? ""
                    view: root.leftSide.view ?? "details"
                    viewMenu: root.leftSide.viewMenu ?? false
                    iconSize: root.leftSide.iconSize ?? 0.4
                    showHidden: root.leftSide.showHidden ?? true
                    trail: root.leftSide.trail ?? []
                    preview: root.leftSide.preview ?? ({})
                    errorText: root.leftSide.errorText ?? ""
                    onPicked: index => {
                        root.side = "left";
                        root.overlay = "";
                    }
                    onPlacesRequested: {
                        root.side = "left";
                        root.overlay = "places";
                    }
                }

                FilePanel {
                    id: second

                    width: pair.cellWidth
                    height: pair.cellHeight
                    active: root.side === "right"
                    entries: root.rightSide.entries ?? FilesSamples.backup
                    cursor: root.rightSide.cursor ?? 0
                    marked: root.rightSide.marked ?? []
                    path: root.rightSide.path ?? root._rightPath
                    placeIcon: root.rightSide.placeIcon ?? "disk"
                    pathText: root.rightSide.pathText ?? ""
                    pathChip: root.rightSide.pathChip ?? ""
                    pathMode: root.rightSide.pathMode ?? ""
                    pathAt: root.rightSide.pathAt ?? 0
                    pathItems: root.rightSide.pathItems ?? []
                    pathMessage: root.rightSide.pathMessage ?? ""
                    pathAlways: root.rightSide.pathAlways ?? false
                    // The row of the window has the tabs of the top panel only.
                    tabs: root.stacked ? root._rightTabs : []
                    tab: root.rightSide.tab ?? 0
                    free: root.rightSide.free ?? "41 GB"
                    freeLevel: root.rightSide.freeLevel ?? 0.93
                    filter: root.rightSide.filter ?? ""
                    view: root.rightSide.view ?? "details"
                    viewMenu: root.rightSide.viewMenu ?? false
                    iconSize: root.rightSide.iconSize ?? 0.4
                    showHidden: root.rightSide.showHidden ?? true
                    trail: root.rightSide.trail ?? []
                    preview: root.rightSide.preview ?? ({})
                    errorText: root.rightSide.errorText ?? ""
                    onPicked: index => {
                        root.side = "right";
                        root.overlay = "";
                    }
                    onPlacesRequested: {
                        root.side = "right";
                        root.overlay = "places";
                    }
                }
            }
        }

        Loader {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width
            active: root.mode === "compare"

            sourceComponent: CompareView {
                show: root.overlayVariant === "different" ? "different" : "all"
                entries: root.overlayVariant === "ready" ? FilesSamples.differences.map(entry => entry.state === "differs" ? Object.assign({}, entry, {
                        "state": "newer"
                    }) : entry) : FilesSamples.differences
            }
        }
    }

    // The list of places. It opens from the place of the panel.
    Loader {
        x: Metrics.space8 + Metrics.space8 + (root.side === "right" && !root.stacked ? Math.floor((root.width - 2 * Metrics.space8 + Metrics.space8) / 2) : 0)
        y: tabRow.height + 2 * Metrics.space8 + Metrics.controlHeight + Metrics.space6
        active: root.overlay === "places"

        sourceComponent: Rectangle {
            width: 300
            height: places.height + 2 * Metrics.space6
            radius: Metrics.radiusCard
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            Column {
                id: places

                x: Metrics.space6
                y: Metrics.space6
                width: parent.width - 2 * Metrics.space6

                Repeater {
                    model: [
                        {
                            "icon": "home",
                            "text": "Home",
                            "on": true
                        },
                        {
                            "icon": "download",
                            "text": "Downloads"
                        },
                        {
                            "icon": "image",
                            "text": "Pictures"
                        },
                        {
                            "line": true
                        },
                        {
                            "icon": "disk",
                            "text": "System",
                            "value": "182 GB"
                        },
                        {
                            "icon": "disk",
                            "text": "Backup",
                            "value": "41 GB"
                        },
                        {
                            "line": true
                        },
                        {
                            "icon": "network",
                            "text": "nas",
                            "value": "SFTP"
                        },
                        {
                            "icon": "network",
                            "text": "build-server",
                            "value": "SMB",
                            "off": true
                        },
                        {
                            "icon": "plus",
                            "text": "Connect to a server"
                        }
                    ]

                    Column {
                        id: placeEntry

                        required property var modelData

                        width: parent.width

                        Item {
                            visible: placeEntry.modelData.line === true
                            width: parent.width
                            height: Metrics.space8

                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width - 2 * Metrics.space8
                                height: Metrics.lineWidth
                                color: Theme.line
                            }
                        }

                        ListRow {
                            width: parent.width
                            visible: placeEntry.modelData.line !== true
                            icon: placeEntry.modelData.icon ?? ""
                            iconOpacity: placeEntry.modelData.off === true ? 0.4 : 1
                            text: placeEntry.modelData.text ?? ""
                            value: placeEntry.modelData.value ?? ""
                            selected: placeEntry.modelData.on === true
                        }
                    }
                }
            }
        }
    }

    // The queue of tasks. It opens from its mark in the row.
    Loader {
        anchors.right: parent.right
        anchors.rightMargin: Metrics.space8
        y: tabRow.height + Metrics.space4
        active: root.overlay === "queue"

        sourceComponent: Rectangle {
            width: 420
            height: tasks.height + 2 * Metrics.space12
            radius: Metrics.radiusCard
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            Column {
                id: tasks

                x: Metrics.space12
                y: Metrics.space12
                width: parent.width - 2 * Metrics.space12
                spacing: Metrics.space12

                Repeater {
                    model: root.queue

                    Column {
                        id: task

                        required property int index
                        required property var modelData
                        readonly property bool runs: modelData.status === "working"
                        readonly property bool failed: modelData.status === "failed"

                        width: parent.width
                        spacing: Metrics.space6
                        opacity: runs || failed ? 1 : 0.6

                        Item {
                            width: parent.width
                            height: Metrics.controlHeight

                            Icon {
                                id: taskIcon

                                anchors.verticalCenter: parent.verticalCenter
                                name: task.modelData.icon
                                size: Metrics.iconSmall
                                color: task.failed ? Theme.danger : Theme.muted
                            }

                            Text {
                                anchors.left: taskIcon.right
                                anchors.leftMargin: Metrics.space8
                                anchors.right: taskTools.left
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideMiddle
                                text: task.modelData.text
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                            }

                            Row {
                                id: taskTools

                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Metrics.space2

                                Button {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: task.failed
                                    text: "Try again"
                                }

                                IconButton {
                                    visible: task.runs
                                    iconName: "pause"
                                    text: "Pause"
                                }

                                IconButton {
                                    iconName: "close"
                                    text: "Stop " + task.modelData.text
                                }
                            }
                        }

                        // The level of the task, the file that it is at, and its speed.
                        Item {
                            width: parent.width
                            height: Metrics.space16
                            visible: task.runs || task.failed

                            Meter {
                                id: level

                                anchors.verticalCenter: parent.verticalCenter
                                width: 120
                                visible: task.runs
                                value: task.modelData.value ?? 0
                            }

                            Text {
                                anchors.left: task.runs ? level.right : parent.left
                                anchors.leftMargin: task.runs ? Metrics.space8 : 0
                                anchors.right: rate.left
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideMiddle
                                text: task.modelData.detail ?? ""
                                color: task.failed ? Theme.danger : Theme.muted
                                font.family: task.failed ? Metrics.fontUi : Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                            }

                            Text {
                                id: rate

                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: task.modelData.rate ?? ""
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                            }
                        }
                    }
                }
            }
        }
    }

    // The list of commands, as in each app of the suite.
    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        y: tabRow.height + Metrics.space20
        active: root.overlay === "commands"

        sourceComponent: Rectangle {
            width: 520
            height: commands.height + 2 * Metrics.space8
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            Palette {
                id: commands

                x: Metrics.space8
                y: Metrics.space8
                width: parent.width - 2 * Metrics.space8
                height: implicitHeight
                rows: 7
                placeholderText: "Command"
                query: root.overlayVariant === "search" ? "comp" : root.overlayVariant === "path" ? "path" : ""
                model: root.overlayVariant === "path" ? [
                    {
                        "text": "Edit the path",
                        "icon": "edit",
                        "keys": ["Ctrl", "L"]
                    },
                    {
                        "text": "Copy the path",
                        "icon": "copy"
                    },
                    {
                        "text": "Show the path as text",
                        "icon": "text",
                        "detail": "Off",
                        "keys": ["Ctrl", "Shift", "L"]
                    },
                    {
                        "text": "Paste a path and go",
                        "icon": "paste"
                    }
                ] : root.overlayVariant === "search" ? [
                    {
                        "text": "Compare the two folders",
                        "icon": "sync",
                        "keys": ["Ctrl", "Shift", "C"]
                    },
                    {
                        "text": "Compare the two files",
                        "icon": "eye"
                    },
                    {
                        "text": "Pack into an archive",
                        "icon": "package",
                        "keys": ["Alt", "F5"]
                    }
                ] : [
                    {
                        "text": "Copy to the other panel",
                        "icon": "copy",
                        "keys": ["F5"]
                    },
                    {
                        "text": "Move to the other panel",
                        "icon": "arrowRight",
                        "keys": ["F6"]
                    },
                    {
                        "text": "New folder",
                        "icon": "folder",
                        "keys": ["F7"]
                    },
                    {
                        "text": "Delete",
                        "icon": "trash",
                        "keys": ["F8"]
                    },
                    {
                        "text": "View the file",
                        "icon": "eye",
                        "keys": ["F3"]
                    },
                    {
                        "text": "Edit the file",
                        "icon": "edit",
                        "keys": ["F4"]
                    },
                    {
                        "text": "Rename the marked files",
                        "icon": "edit",
                        "keys": ["Ctrl", "M"]
                    },
                    {
                        "text": "Compare the two folders",
                        "icon": "sync",
                        "keys": ["Ctrl", "Shift", "C"]
                    },
                    {
                        "text": "Pack into an archive",
                        "icon": "package",
                        "keys": ["Alt", "F5"]
                    },
                    {
                        "text": "Show the same folder in the other panel",
                        "icon": "swap",
                        "keys": ["Ctrl", "U"]
                    },
                    {
                        "text": "Folders in columns",
                        "icon": "equalize"
                    },
                    {
                        "text": "Show the hidden files",
                        "icon": "eye",
                        "keys": ["Ctrl", "H"]
                    },
                    {
                        "text": "Connect to a server",
                        "icon": "plug"
                    }
                ]
            }
        }
    }

    // A question, above a shade. The window asks one thing at a time.
    Loader {
        anchors.fill: parent
        active: root._dialog

        sourceComponent: Rectangle {
            radius: root.radius
            color: Theme.shade

            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            Loader {
                anchors.centerIn: parent
                active: root.overlay === "copy" || root.overlay === "move"

                sourceComponent: PzDialog {
                    width: 500
                    title: (root.overlay === "copy" ? "Copy " : "Move ") + root._what
                    acceptText: root.overlay === "copy" ? "Copy" : "Move"

                    SettingGroup {
                        width: parent.width

                        SettingRow {
                            text: "To"

                            TextField {
                                width: 300
                                text: "/run/media/backup"
                                font.family: Metrics.fontMono
                                Accessible.name: "Target folder"
                            }
                        }

                        SettingRow {
                            text: "A file with the same name"

                            Segmented {
                                label: "A file with the same name"
                                options: ["Ask", "Skip", "Replace"].map(name => ({
                                            "value": name,
                                            "text": name
                                        }))
                                value: "Ask"
                            }
                        }

                        SettingRow {
                            text: "After the tasks that run"

                            Switch {
                                checked: root.queue.length > 0
                                Accessible.name: "Start after the tasks that run"
                            }
                        }
                    }
                }
            }

            Loader {
                anchors.centerIn: parent
                active: root.overlay === "conflict"

                sourceComponent: PzDialog {
                    width: 520
                    title: "notes.txt is in Backup"
                    acceptText: "Replace"
                    cancelText: "Keep the two"
                    extra: Button {
                        flat: true
                        text: "Skip"
                    }

                    // The two files, with the facts that are different.
                    Row {
                        width: parent.width
                        spacing: Metrics.space8

                        Repeater {
                            model: [["Projects", "640 B", "2026-12-10 08:31", false], ["Backup", "702 B", "2026-12-10 09:15", true]]

                            Rectangle {
                                id: card

                                required property var modelData

                                width: (parent.width - Metrics.space8) / 2
                                height: facts.height + 2 * Metrics.space12
                                radius: Metrics.radiusCard
                                color: Theme.card

                                Column {
                                    id: facts

                                    x: Metrics.space12
                                    y: Metrics.space12
                                    width: parent.width - 2 * Metrics.space12
                                    spacing: Metrics.space6

                                    Item {
                                        width: parent.width
                                        height: Metrics.space20

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: card.modelData[0]
                                            color: Theme.text
                                            font.family: Metrics.fontUi
                                            font.pixelSize: Metrics.textBody
                                            font.weight: Metrics.weightStrong
                                        }

                                        Chip {
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            visible: card.modelData[3]
                                            text: "Newer"
                                            tone: "accent"
                                        }
                                    }

                                    Repeater {
                                        model: [card.modelData[1], card.modelData[2]]

                                        Text {
                                            required property string modelData

                                            text: modelData
                                            color: Theme.muted
                                            font.family: Metrics.fontMono
                                            font.pixelSize: Metrics.textLabel
                                        }
                                    }
                                }
                            }
                        }
                    }

                    SettingGroup {
                        width: parent.width

                        SettingRow {
                            text: "The same for the 2 next files"

                            Switch {
                                Accessible.name: "The same answer for the next files"
                            }
                        }
                    }
                }
            }

            Loader {
                anchors.centerIn: parent
                active: root.overlay === "delete"

                sourceComponent: PzDialog {
                    width: 420
                    title: root.overlayVariant === "forever" ? "Delete " + root._what + "? This has no undo." : "Move " + root._what + " to the trash?"
                    acceptText: root.overlayVariant === "forever" ? "Delete" : "Move to the trash"
                }
            }

            Loader {
                anchors.centerIn: parent
                active: root.overlay === "folder"

                sourceComponent: PzDialog {
                    width: 420
                    title: "New folder in Projects"
                    acceptText: "Create"

                    TextField {
                        width: parent.width
                        text: "screenshots"
                        placeholderText: "Name of the folder"
                        Accessible.name: placeholderText
                    }
                }
            }

            Loader {
                anchors.centerIn: parent
                active: root.overlay === "connect"

                sourceComponent: PzDialog {
                    width: 500
                    title: "Connect to a server"
                    acceptText: "Connect"

                    SettingGroup {
                        width: parent.width

                        SettingRow {
                            text: "Kind"

                            Segmented {
                                label: "Kind of server"
                                options: ["SFTP", "SMB", "WebDAV", "FTP"].map(name => ({
                                            "value": name,
                                            "text": name
                                        }))
                                value: "SFTP"
                            }
                        }

                        SettingRow {
                            text: "Address"

                            TextField {
                                width: 280
                                text: "nas.home.arpa"
                                font.family: Metrics.fontMono
                                Accessible.name: "Address"
                            }
                        }

                        SettingRow {
                            text: "User"

                            TextField {
                                width: 280
                                text: "nlavender"
                                font.family: Metrics.fontMono
                                Accessible.name: "User"
                            }
                        }

                        SettingRow {
                            text: "Sign in with"

                            Segmented {
                                label: "Sign in with"
                                options: ["Key", "Password"].map(name => ({
                                            "value": name,
                                            "text": name
                                        }))
                                value: "Key"
                            }
                        }

                        SettingRow {
                            text: "Keep in the places"

                            Switch {
                                checked: true
                                Accessible.name: "Keep in the places"
                            }
                        }
                    }
                }
            }

            Loader {
                anchors.centerIn: parent
                active: root.overlay === "rename"

                sourceComponent: RenameTool {
                    clash: root.overlayVariant === "clash"
                    names: root._marked.length > 0 ? root._marked : ["screenshot-bar.png", "screenshot-dock.png"]
                }
            }
        }
    }
}
