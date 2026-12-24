// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The window map: the windows of a workspace in their positions, and the workspaces below them.
//
// The layout chip of the bar opens this panel. A press on a window gives it the focus and closes
// the panel. The arrow keys move a cursor through the windows, and Enter gives the focus. A press
// on an empty zone puts the selected window there, and the user also moves a window with a drag. In
// the scrolling mode the strip is wider than the panel, and the bar below it shows the part in view.
//
// The other button of the chip opens the page of the layouts and the actions (`page` is "menu").
Item {
    id: root

    property string mode: "tiling" // snapping, tiling, scrolling, off
    property string page: "windows" // windows, menu
    property int current: 0
    property int selected: 0
    // The selected window has the cursor of the arrow keys.
    property bool cursor: false
    // The zones that have no window, in the snapping mode.
    property int emptyZones: 0
    property var workspaces: SamplePlacement.workspaces
    property string layoutName: "Main and stack"
    // The scrolling mode has no layouts, and neither has a workspace with no mode.
    readonly property var layouts: mode === "snapping" || mode === "tiling" ? ["Main and stack", "Columns", "Grid"] : []
    readonly property var actions: mode === "snapping" ? ["Edit layout", "Snap all windows"] : mode === "scrolling" ? ["Maximize column"] : mode === "tiling" ? ["Retile", "Promote to master"] : []

    readonly property var _workspace: workspaces[current] ?? ({
            "name": "",
            "windows": []
        })
    readonly property int _zones: _workspace.windows.length + (mode === "snapping" ? emptyZones : 0)
    // The window of each zone. -1 is an empty zone.
    property var _placed: []
    readonly property var _windowOf: _placed.length === _zones ? _placed : Array.from({
        "length": _zones
    }, (unused, index) => index < _workspace.windows.length ? index : -1)
    readonly property var _boxes: SamplePlacement.arrange(_windowOf.map(window => _workspace.windows[window] ?? ({
                "icon": "",
                "title": ""
            })), mode, false)
    readonly property real _inner: width - 2 * Metrics.pad

    signal closed
    signal overviewRequested

    implicitWidth: 640
    width: implicitWidth
    implicitHeight: layout.implicitHeight

    function _select(index: int) {
        selected = Math.max(0, Math.min(_workspace.windows.length - 1, index));
        const box = _boxes[_windowOf.indexOf(selected)];
        if (mode !== "scrolling" || !box) {
            strip.contentX = 0;
            return;
        }
        const left = box.x * strip.width, right = (box.x + box.w) * strip.width;
        strip.contentX = Math.max(0, Math.min(left, Math.max(strip.contentX, right - strip.width)));
    }

    // The selected window goes to an empty zone, and its old zone is empty then.
    function _place(zone: int) {
        const from = _windowOf.indexOf(selected);
        if (from < 0)
            return;
        const next = _windowOf.slice();
        next[from] = -1;
        next[zone] = selected;
        _placed = next;
    }

    // The windows of a workspace in its small picture. The current one has the zones of the map.
    function _pictureOf(index: int): var {
        if (index !== current)
            return SamplePlacement.arrange(SamplePlacement.focusAt(workspaces[index].windows, -1), mode);
        const windows = SamplePlacement.focusAt(_workspace.windows, selected);
        const zones = _windowOf.map(window => windows[window] ?? ({
                    "icon": ""
                }));
        return SamplePlacement.arrange(zones, mode).filter(box => box.icon !== "");
    }

    function _kind(icon: string): string {
        return ({
                "edit": "editor",
                "terminal": "terminal",
                "folder": "files",
                "chat": "chat",
                "music": "music"
            })[icon] ?? "browser";
    }

    onCurrentChanged: {
        _placed = [];
        _select(0);
    }
    onModeChanged: {
        _placed = [];
        _select(selected);
    }

    Column {
        id: layout

        width: root.width
        padding: Metrics.pad
        topPadding: Metrics.space8
        spacing: Metrics.gapLoose

        PanelHeader {
            width: root._inner
            text: root.page === "menu" ? "Layout" : root._workspace.name || "Windows"
            canGoBack: root.page === "menu"
            onBack: root.page = "windows"

            Segmented {
                anchors.verticalCenter: parent.verticalCenter
                label: "Placement"
                options: [
                    {
                        "value": "snapping",
                        "text": "Snapping"
                    },
                    {
                        "value": "tiling",
                        "text": "Tiling"
                    },
                    {
                        "value": "scrolling",
                        "text": "Scrolling"
                    }
                ]
                value: root.mode
                onPicked: value => root.mode = value
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "grid"
                text: "Open the overview"
                onClicked: root.overviewRequested()
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "close"
                text: "Close"
                onClicked: root.closed()
            }
        }

        // The layouts and the actions of the mode.
        Column {
            visible: root.page === "menu"
            width: root._inner

            Repeater {
                model: root.layouts

                ListRow {
                    required property string modelData

                    width: root._inner
                    text: modelData
                    selected: modelData === root.layoutName
                    onClicked: {
                        root.layoutName = modelData;
                        root.page = "windows";
                    }
                }
            }

            Item {
                width: root._inner
                height: 2 * Metrics.space8 + Metrics.lineWidth
                visible: root.layouts.length > 0

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: Metrics.lineWidth
                    color: Theme.line
                }
            }

            Repeater {
                model: root.actions

                ListRow {
                    required property string modelData

                    width: root._inner
                    text: modelData
                    onClicked: root.page = "windows"
                }
            }
        }

        Row {
            visible: root.page === "windows"
            spacing: Metrics.gapLoose

            // The screen, smaller.
            Column {
                id: map

                width: Math.round((root._inner - parent.spacing) * 0.64)
                spacing: Metrics.gap

                Rectangle {
                    width: parent.width
                    height: Math.round(width * 10 / 16)
                    radius: Metrics.radiusCard
                    color: Theme.card

                    Flickable {
                        id: strip

                        anchors.fill: parent
                        anchors.margins: Metrics.space6
                        contentWidth: Math.max(1, ...root._boxes.map(box => box.x + box.w)) * width
                        contentHeight: height
                        interactive: contentWidth > width + 1
                        boundsBehavior: Flickable.StopAtBounds
                        // The ring of the cursor stands outside its window.
                        clip: interactive

                        Repeater {
                            model: root._boxes

                            T.AbstractButton {
                                id: tile

                                required property var modelData
                                required property int index
                                readonly property bool empty: modelData.icon === ""
                                readonly property bool chosen: !empty && root._windowOf[index] === root.selected

                                x: modelData.x * strip.width + Metrics.space4
                                y: modelData.y * strip.height + Metrics.space4
                                width: modelData.w * strip.width - 2 * Metrics.space4
                                height: modelData.h * strip.height - 2 * Metrics.space4
                                focusPolicy: Qt.NoFocus
                                onClicked: empty ? root._place(index) : root._select(root._windowOf[index])

                                Accessible.name: empty ? "Zone " + (index + 1) + ", empty" : modelData.title
                                Accessible.selected: chosen

                                contentItem: Item {
                                    WindowPicture {
                                        anchors.fill: parent
                                        visible: !tile.empty
                                        kind: root._kind(tile.modelData.icon)
                                        look: Math.max(0, root._windowOf[tile.index])
                                    }

                                    ZoneFrame {
                                        anchors.fill: parent
                                        visible: tile.empty
                                        radius: Metrics.radiusInner
                                        label: tile.index + 1
                                    }

                                    // The selected window has the edge of the focused window.
                                    Rectangle {
                                        anchors.fill: parent
                                        visible: tile.chosen && !root.cursor
                                        radius: Metrics.radiusInner
                                        color: "transparent"
                                        border.width: Metrics.focusWidth
                                        border.color: Theme.accent
                                    }
                                }

                                background: Rectangle {
                                    visible: tile.chosen && root.cursor
                                    anchors.fill: parent
                                    anchors.margins: -Metrics.focusWidth
                                    radius: Metrics.radiusInner + Metrics.focusWidth
                                    color: "transparent"
                                    border.width: Metrics.focusWidth
                                    border.color: Theme.focus
                                }
                            }
                        }
                    }

                    EmptyState {
                        anchors.centerIn: parent
                        visible: root._boxes.length === 0
                        iconName: "window"
                        text: "No windows"
                    }
                }

                // The part of the strip in view, and the steps to the window before and after.
                Item {
                    visible: root.mode === "scrolling" && root._boxes.length > 0
                    width: parent.width
                    height: Metrics.controlHeight

                    IconButton {
                        id: before

                        iconName: "chevronLeft"
                        text: "Previous window"
                        enabled: root.selected > 0
                        opacity: enabled ? 1 : Theme.disabled
                        onClicked: root._select(root.selected - 1)
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 160
                        height: 4
                        radius: 2
                        color: Theme.track

                        Rectangle {
                            x: parent.width * strip.contentX / Math.max(1, strip.contentWidth)
                            width: parent.width * strip.width / Math.max(1, strip.contentWidth)
                            height: parent.height
                            radius: 2
                            color: Theme.accent
                        }
                    }

                    IconButton {
                        anchors.right: parent.right
                        iconName: "chevronRight"
                        text: "Next window"
                        enabled: root.selected + 1 < root._workspace.windows.length
                        opacity: enabled ? 1 : Theme.disabled
                        onClicked: root._select(root.selected + 1)
                    }
                }
            }

            // The names of the windows. A long list scrolls.
            ListView {
                width: root._inner - map.width - parent.spacing
                height: map.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root._workspace.windows
                currentIndex: root.selected

                delegate: ListRow {
                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    icon: modelData.icon
                    text: modelData.title
                    highlighted: index === root.selected
                    onClicked: root._select(index)
                }
            }
        }

        Rectangle {
            width: root._inner
            height: Metrics.lineWidth
            color: Theme.line
        }

        // The workspaces. The current one has the selected color, as in the stage.
        Row {
            spacing: Metrics.gap

            Repeater {
                model: root.workspaces

                T.AbstractButton {
                    id: space

                    required property var modelData
                    required property int index
                    readonly property bool isCurrent: index === root.current

                    width: (root._inner - (root.workspaces.length - 1) * Metrics.gap) / Math.max(1, root.workspaces.length)
                    implicitHeight: implicitContentHeight + 2 * padding
                    padding: Metrics.space6
                    onClicked: root.current = index

                    Accessible.name: (modelData.name || "Workspace " + (index + 1)) + ", " + modelData.windows.length + " windows"
                    Accessible.selected: isCurrent

                    contentItem: Column {
                        spacing: Metrics.space4

                        LayoutPreview {
                            width: parent.width
                            height: 56
                            windows: root._pictureOf(space.index)
                        }

                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: space.modelData.name || space.index + 1
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: space.isCurrent ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: space.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                        }
                    }

                    background: Rectangle {
                        radius: Metrics.radiusCard
                        color: space.isCurrent ? Theme.selected : space.hovered ? Theme.hover : Theme.card

                        Behavior on color {
                            Tint {}
                        }

                        FocusRing {
                            target: space
                            around: parent.radius
                        }
                    }
                }
            }
        }
    }
}
