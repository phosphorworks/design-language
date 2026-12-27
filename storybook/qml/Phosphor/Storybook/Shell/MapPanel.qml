// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The window map: the windows of a workspace in their positions, and the workspaces below them.
//
// The layout chip of the bar opens this panel. In the shell, a press on a window gives it the focus
// and closes the panel. The arrow keys move a cursor through the windows, and Enter gives the focus.
// The user also moves a window with a drag. In the scrolling mode the strip is wider than the panel,
// and the bar below it shows the part in view.
//
// In this sample a press on a window only selects it, and a press on an empty zone puts the selected
// window there. A minimized window does not go to a zone, because the zone cannot show it. The sample
// has no arrow keys and no drag. `cursor`, `dragged`, `dropAt`, `dropWorkspace` and `dropAsTab` show
// how they look.
//
// A window that needs the user has the red dot, on its picture and on its icon in the list. A
// workspace with such a window has the dot too, but not the current workspace, which shows the window.
//
// A minimized window is not on the screen. Thus it has no place in the map, and its row has a dim
// icon and the minimize icon. In the scrolling mode, the row of a window off the screen has an arrow to its side.
// A strip that goes down the screen (`vertical`) has the arrows up and down in place of left and right.
// When the user moves the strip, a frame shows the screen, and the windows outside it are dim.
//
// While the user drags a window, a card with its name is below the pointer, and its picture is small
// and dim. The place that gets the window has the frame of a zone in the accent color. In the
// snapping mode, each zone shows its number then, and the windows are dim, so that it is easy to read.
//
// The pen gives the current workspace a new name, in a field on its picture. Enter saves the name, and Escape
// keeps the old one. While the compositor has not answered, the field is read-only and has a spinner. In the shell,
// the spinner comes only after 300 ms. A refusal keeps the field, and its reason is below the workspaces.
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
    // Each workspace: { name, windows }. A window can have `urgent`, `minimized`, and `picture` with
    // the value false for a window that has no live picture. A window with `tabOf` is a tab of the window
    // with that index in the scrolling mode. It is behind that window until the user selects it or
    // that window is minimized.
    property var workspaces: SamplePlacement.workspaces
    // The start of the screen on the strip, as a part of the screen.
    property real screenAt: 0
    // The strip goes from the top to the bottom.
    property bool vertical: false
    // The window that the user drags, and the place or the workspace below the pointer. A value
    // below 0 is none. With Shift, the window becomes a tab of the column: `dropAsTab`.
    property int dragged: -1
    property int dropAt: -1
    property int dropWorkspace: -1
    property bool dropAsTab: false
    // Each zone shows its number while the user drags a window above the map.
    readonly property bool _numbered: mode === "snapping" && dragged >= 0 && dropAt >= 0
    property var layoutNames: ["Main and stack", "Columns", "Grid"]
    property string layoutName: "Main and stack"
    // The user edits the name of the current workspace, and `renameWaits` when the answer is not there.
    property bool renaming: false
    property bool renameWaits: false
    property string renamedText: _workspace.name
    // The pen gives the focus to the field.
    property bool _focusesName: false
    // The part of a picture that the field and its distance to the windows take.
    readonly property real _nameOverlap: Metrics.controlHeight + 2 * Metrics.space4 - (Metrics.space6 + Metrics.lineCaption + Metrics.space4)
    // Why the workspace does not get the new name.
    property string renameFault: ""
    // Why the shell cannot give the workspace the mode that the user chose. The mode stays.
    property string refusal: ""
    // The scrolling mode has no layouts, and neither has a workspace with no mode.
    readonly property var layouts: mode === "snapping" || mode === "tiling" ? layoutNames : []
    readonly property var actions: mode === "snapping" ? ["Edit layout", "Snap all windows"] : mode === "scrolling" ? ["Maximize column"] : mode === "tiling" ? ["Retile", "Promote to master"] : []

    readonly property var _workspace: workspaces[current] ?? ({
            "name": "",
            "windows": []
        })
    // The selected window when it is a tab of a different window, or else -1.
    readonly property int _tab: mode === "scrolling" && _workspace.windows[selected]?.tabOf >= 0 ? selected : -1
    // The windows that have a place in the map. A window behind a tab has none.
    readonly property var _shown: _inPlaces(_workspace.windows, _tab)
    readonly property int _zones: _shown.length + (mode === "snapping" ? emptyZones : 0)
    // The window of each zone. -1 is an empty zone.
    property var _placed: []
    readonly property var _windowOf: _placed.length === _zones ? _placed : Array.from({
        "length": _zones
    }, (unused, index) => _shown[index] ?? -1)
    readonly property var _boxes: _arrange(_windowOf.map(window => _workspace.windows[window] ?? ({
                "icon": "",
                "title": ""
            })), mode, false)
    readonly property real _inner: width - 2 * Metrics.pad

    signal closed
    signal overviewRequested

    implicitWidth: 640
    width: implicitWidth
    implicitHeight: layout.implicitHeight

    // The positions of the windows. A strip that goes down has the axes of a strip that goes across,
    // in the other order.
    function _arrange(windows: var, mode: string, fit: bool): var {
        const boxes = SamplePlacement.arrange(windows, mode, fit);
        return mode !== "scrolling" || !vertical ? boxes : boxes.map(box => Object.assign({}, box, {
                "x": box.y,
                "y": box.x,
                "w": box.h,
                "h": box.w
            }));
    }

    // Shows the part of the strip that starts at `at`, as a part of the screen.
    function _show(at: real) {
        strip.contentX = vertical ? 0 : at * strip.width;
        strip.contentY = vertical ? at * strip.height : 0;
    }

    // The window that shows in the column of the window `column`. It is the selected tab `tab`, or else
    // the first window that is not minimized. -1 is none.
    function _frontOf(windows: var, column: int, tab: int): int {
        const shown = windows.map((window, index) => window.minimized !== true && (window.tabOf ?? index) === column ? index : -1).filter(index => index >= 0);
        return shown.includes(tab) ? tab : shown.includes(column) ? column : shown[0] ?? -1;
    }

    // The window that shows in the column of the window `index`.
    function _front(index: int): int {
        return mode === "scrolling" ? _frontOf(_workspace.windows, _workspace.windows[index]?.tabOf ?? index, _tab) : index;
    }

    // The windows that have a place, in the order of the places. A tab group has one place, that of its column.
    function _inPlaces(windows: var, tab: int): var {
        return windows.map((window, index) => mode !== "scrolling" ? (window.minimized === true ? -1 : index) : window.tabOf >= 0 ? -1 : _frontOf(windows, index, tab)).filter(index => index >= 0);
    }

    function _select(index: int) {
        selected = Math.max(0, Math.min(_workspace.windows.length - 1, index));
        const box = _boxes[_windowOf.indexOf(selected)];
        if (mode !== "scrolling") {
            _show(0);
            return;
        }
        // A minimized window has no place, so the strip stays.
        if (!box)
            return;
        const start = vertical ? box.y : box.x, end = vertical ? box.y + box.h : box.x + box.w;
        _show(Math.max(0, Math.min(start, Math.max(strip.at, end - 1))));
    }

    // The side of the screen that a window is off: -1 is before the screen, 1 is after it,
    // and 0 is on the screen.
    function _side(box: var): int {
        if (mode !== "scrolling" || !box)
            return 0;
        const start = vertical ? box.y : box.x, end = vertical ? box.y + box.h : box.x + box.w;
        return end <= screenAt + 0.001 ? -1 : start >= screenAt + 0.999 ? 1 : 0;
    }

    // The selected window goes to an empty zone, and its old zone is empty then.
    function _place(zone: int) {
        const from = _windowOf.indexOf(selected);
        if (from < 0)
            return;
        const next = _windowOf.slice();
        next[from] = -1;
        next[zone] = selected;
        // The map makes its places again. The keyboard focus goes with the window.
        const place = places.itemAt(zone);
        const reason = place?.visualFocus ? Qt.TabFocusReason : Qt.MouseFocusReason;
        const focused = place?.activeFocus === true;
        _placed = next;
        if (focused)
            places.itemAt(zone).forceActiveFocus(reason);
    }

    // The windows of a workspace in its small picture. The current one has the zones of the map.
    function _pictureOf(index: int): var {
        if (index !== current) {
            const others = workspaces[index].windows;
            return _arrange(SamplePlacement.focusAt(_inPlaces(others, -1).map(at => others[at]), -1), mode, true);
        }
        const windows = SamplePlacement.focusAt(_workspace.windows, selected);
        const zones = _windowOf.map(window => windows[window] ?? ({
                    "icon": ""
                }));
        const boxes = _arrange(zones, mode, true).filter(box => box.icon !== "");
        // The last one is on top.
        return mode === "off" ? boxes.filter(box => !box.focused).concat(boxes.filter(box => box.focused)) : boxes;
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

    // The values that the owner sets at the start stay.
    property bool _started: false

    onCurrentChanged: if (_started) {
        _placed = [];
        screenAt = 0;
        _show(0);
        _select(0);
    }
    // `_placed` is first: its change gives `_boxes` the positions of the new mode.
    onModeChanged: if (_started) {
        _placed = [];
        _show(mode === "scrolling" ? screenAt : 0);
        _select(selected);
    }

    // Later, when `_boxes` and the strip have the new direction.
    onVerticalChanged: if (_started)
        Qt.callLater(_turn)

    function _turn() {
        _show(mode === "scrolling" ? screenAt : 0);
        _select(selected);
    }

    Component.onCompleted: {
        _started = true;
        _show(mode === "scrolling" ? screenAt : 0);
        _select(selected);
    }

    // The bar of a list that scrolls. It is in the margin of the panel, so it covers no row.
    component ListBar: ScrollBar {
        required property ListView list

        parent: list.parent
        x: list.x + list.width
        y: list.y
        width: Metrics.pad - Metrics.space2
        height: list.height
        padding: Metrics.space2
        policy: list.interactive ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
    }

    // The window that the user drags, below the pointer.
    component DragCard: Rectangle {
        id: card

        readonly property var window: root._workspace.windows[root.dragged] ?? null

        width: Math.min(parent.width - Metrics.space16, cardRow.implicitWidth + 2 * Metrics.gapLoose)
        height: cardRow.implicitHeight + 2 * Metrics.gap
        radius: Metrics.radiusControl
        color: Theme.surface
        border.width: Metrics.lineWidth
        border.color: Theme.accent

        Row {
            id: cardRow

            anchors.centerIn: parent
            spacing: Metrics.space6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: card.window?.icon ?? ""
                size: Metrics.iconSmall
                color: Theme.accent
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, card.parent.width - Metrics.space16 - 2 * Metrics.gapLoose - Metrics.iconSmall - Metrics.space6)
                text: card.window?.title ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }
        }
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
                onPicked: value => {
                    root.refusal = "";
                    root.mode = value;
                }
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "edit"
                text: "Rename the workspace"
                onClicked: {
                    root.renamedText = root._workspace.name;
                    root._focusesName = true;
                    root.renaming = true;
                }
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

        InlineMessage {
            objectName: "refusal"
            width: root._inner
            visible: root.refusal !== ""
            kind: "error"
            text: root.refusal
            dismissable: true
            onDismissed: root.refusal = ""
        }

        // The layouts and the actions of the mode.
        Column {
            visible: root.page === "menu"
            width: root._inner

            // A long list scrolls, and the actions stay in view.
            Item {
                width: root._inner
                height: layoutList.height
                visible: root.layouts.length > 0

                ListView {
                    id: layoutList

                    objectName: "layouts"
                    width: parent.width
                    height: Math.min(8, count) * Metrics.listRowHeight
                    interactive: contentHeight > height
                    clip: interactive
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.layouts
                    ScrollBar.vertical: ListBar {
                        objectName: "layoutsBar"
                        list: layoutList
                    }

                    delegate: ListRow {
                        required property string modelData

                        width: ListView.view.width
                        text: modelData
                        selected: modelData === root.layoutName
                        onClicked: {
                            root.layoutName = modelData;
                            root.page = "windows";
                        }
                    }
                }
            }

            // A mode with no layouts and no actions, or a mode whose layouts the user deleted.
            EmptyState {
                objectName: "noLayouts"
                visible: root.layouts.length === 0 && root.mode !== "scrolling"
                width: parent.width
                iconName: "zones"
                text: "No layouts"
            }

            Item {
                width: root._inner
                height: 2 * Metrics.space8 + Metrics.lineWidth
                visible: root.actions.length > 0 && root.mode !== "scrolling"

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
                    // The part inside the margins has the shape of the sample screen, 16:10.
                    height: Math.round((width - 2 * Metrics.space6) * 10 / 16) + 2 * Metrics.space6
                    radius: Metrics.radiusCard
                    color: Theme.card

                    Flickable {
                        id: strip

                        anchors.fill: parent
                        anchors.margins: Metrics.space6
                        // The length of the strip, and the start of the part in view, as parts of the screen.
                        readonly property real length: Math.max(1, ...root._boxes.map(box => root.vertical ? box.y + box.h : box.x + box.w))
                        readonly property real at: root.vertical ? contentY / height : contentX / width

                        contentWidth: root.vertical ? width : length * width
                        contentHeight: root.vertical ? length * height : height
                        interactive: length > 1.001
                        boundsBehavior: Flickable.StopAtBounds
                        // The ring of the cursor stands outside its window.
                        clip: interactive

                        Repeater {
                            id: places

                            model: root._boxes

                            T.AbstractButton {
                                id: tile

                                required property var modelData
                                required property int index
                                readonly property bool empty: modelData.icon === ""
                                readonly property bool chosen: !empty && root._windowOf[index] === root.selected
                                readonly property var window: root._workspace.windows[root._windowOf[index]] ?? null
                                // The map has no tabs, so the window in front has the dot of its tab group.
                                readonly property var asking: empty ? [] : root._workspace.windows.filter((other, at) => other.urgent === true && other.minimized !== true && at !== root._windowOf[index] && root._front(at) === root._windowOf[index])
                                readonly property bool urgent: window?.urgent === true || asking.length > 0
                                readonly property bool off: root._side(modelData) !== 0
                                readonly property bool moving: !empty && root._windowOf[index] === root.dragged
                                readonly property bool target: root.dragged >= 0 && index === root.dropAt

                                x: modelData.x * strip.width + Metrics.space4
                                y: modelData.y * strip.height + Metrics.space4
                                width: modelData.w * strip.width - 2 * Metrics.space4
                                height: modelData.h * strip.height - 2 * Metrics.space4
                                // Windows with no zones can cover each other. The focused one is on top.
                                z: root.mode === "off" && chosen ? 1 : 0
                                // The rows of the list have the windows for the keyboard. An empty zone has no row.
                                focusPolicy: empty ? Qt.StrongFocus : Qt.NoFocus
                                onClicked: empty ? root._place(index) : root._select(root._windowOf[index])

                                Accessible.name: empty ? "Zone " + (index + 1) + ", empty" : modelData.title + (window?.urgent === true ? ", needs you" : "") + (asking.length > 0 ? ", tabs that need you: " + asking.map(other => other.title).join(", ") : "") + (off ? ", off the screen" : "")
                                Accessible.selected: chosen

                                contentItem: Item {
                                    // The window that the user drags is small and dim.
                                    Item {
                                        anchors.fill: parent
                                        visible: !tile.empty
                                        opacity: root._numbered ? 0.25 : tile.moving ? 0.55 : tile.off ? 0.5 : 1
                                        scale: tile.moving ? 0.86 : 1

                                        WindowPicture {
                                            anchors.fill: parent
                                            visible: tile.window?.picture !== false
                                            kind: root._kind(tile.modelData.icon)
                                            look: Math.max(0, root._windowOf[tile.index])
                                        }

                                        // A window with no live picture shows the icon of its app.
                                        Rectangle {
                                            objectName: "noPicture"
                                            anchors.fill: parent
                                            visible: tile.window?.picture === false
                                            radius: Metrics.radiusInner
                                            color: Theme.surface
                                            border.width: Metrics.lineWidth
                                            border.color: Theme.line

                                            AppIconSample {
                                                anchors.centerIn: parent
                                                kind: root._kind(tile.modelData.icon)
                                                size: Math.round(Math.min(Metrics.iconLarge * 1.5, Math.min(parent.width, parent.height) * 0.4))
                                            }
                                        }
                                    }

                                    // An empty zone, and the zones while the user drags a window.
                                    ZoneFrame {
                                        objectName: "zone"
                                        anchors.fill: parent
                                        visible: tile.empty || tile.target || root._numbered
                                        radius: Metrics.radiusInner
                                        label: root.mode === "snapping" ? tile.index + 1 : ""
                                        active: tile.target
                                    }

                                    // The pointer. A click on an empty zone puts the selected window there.
                                    // The picture can have the color of the cover, so the cover has an edge. The edge is
                                    // inside the one of the selected window.
                                    Rectangle {
                                        readonly property bool shown: tile.enabled && tile.hovered && !tile.moving && !tile.target && (!tile.empty || root._windowOf.includes(root.selected))

                                        anchors.fill: parent
                                        anchors.margins: tile.chosen && !root.cursor ? Metrics.focusWidth : 0
                                        radius: Metrics.radiusInner - anchors.margins
                                        color: shown ? Theme.hover : "transparent"
                                        border.width: shown ? Metrics.focusWidth : 0
                                        border.color: Theme.muted

                                        Behavior on color {
                                            Tint {}
                                        }
                                    }

                                    Chip {
                                        objectName: "tabTarget"
                                        anchors.centerIn: parent
                                        visible: tile.target && root.dropAsTab
                                        iconName: "tabs"
                                        text: "Add as tab"
                                        tone: "accent"
                                    }

                                    FocusRing {
                                        objectName: "placeFocus"
                                        target: tile
                                        around: Metrics.radiusInner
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

                                    Badge {
                                        objectName: "urgentWindow"
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: Metrics.space4
                                        visible: tile.urgent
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

                        // The screen, while the strip shows a different part.
                        Rectangle {
                            objectName: "screen"
                            x: root.vertical ? 0 : root.screenAt * strip.width
                            y: root.vertical ? root.screenAt * strip.height : 0
                            width: strip.width
                            height: strip.height
                            visible: root.mode === "scrolling" && Math.abs(strip.at - root.screenAt) > 0.005
                            radius: Metrics.radiusControl
                            color: "transparent"
                            border.width: Metrics.lineWidth
                            border.color: Theme.tint(Theme.text, 0.4)
                        }
                    }

                    EmptyState {
                        objectName: "noWindows"
                        anchors.centerIn: parent
                        visible: root._boxes.length === 0
                        iconName: "window"
                        text: root._workspace.windows.length === 0 ? "No windows" : "No windows on the screen"
                    }

                    DragCard {
                        readonly property var place: root._boxes[root.dropAt] ?? null

                        objectName: "dragCard"
                        visible: root.dragged >= 0 && place !== null
                        x: place ? Math.max(Metrics.space8, Math.min(parent.width - width - Metrics.space8, strip.x + (place.x + place.w / 2) * strip.width - strip.contentX - width / 2)) : 0
                        y: place ? strip.y + (place.y + place.h) * strip.height - strip.contentY - height - Metrics.space12 : 0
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
                        rotation: root.vertical ? 90 : 0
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
                            x: parent.width * strip.at / strip.length
                            width: parent.width / strip.length
                            height: parent.height
                            radius: 2
                            color: Theme.accent
                        }
                    }

                    IconButton {
                        anchors.right: parent.right
                        iconName: "chevronRight"
                        rotation: root.vertical ? 90 : 0
                        text: "Next window"
                        enabled: root.selected + 1 < root._workspace.windows.length
                        opacity: enabled ? 1 : Theme.disabled
                        onClicked: root._select(root.selected + 1)
                    }
                }
            }

            // The names of the windows. A long list scrolls.
            Item {
                width: root._inner - map.width - parent.spacing
                height: map.height

                ListView {
                    id: names

                    objectName: "names"
                    anchors.fill: parent
                    clip: true
                    interactive: contentHeight > height
                    boundsBehavior: Flickable.StopAtBounds
                    model: root._workspace.windows
                    // The list has no row of its own as the current one. It would take the focus from the
                    // button in the row. It would also hide the first rows, because the list gets its
                    // height from the map after its rows.
                    currentIndex: -1
                    keyNavigationEnabled: false
                    onSelectedChanged: Qt.callLater(showSelected)
                    onModelChanged: Qt.callLater(showSelected)
                    onHeightChanged: Qt.callLater(showSelected)

                    readonly property int selected: root.selected

                    Accessible.role: Accessible.List
                    Accessible.name: "Windows"

                    function showSelected() {
                        positionViewAtIndex(selected, ListView.Contain);
                    }

                    ScrollBar.vertical: ListBar {
                        objectName: "namesBar"
                        list: names
                    }

                    delegate: Item {
                        id: entry

                        required property var modelData
                        required property int index
                        readonly property bool minimized: modelData.minimized === true
                        readonly property int side: root._side(root._boxes[root._windowOf.indexOf(root._front(index))])

                        width: ListView.view.width
                        height: line.height

                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.title
                        Accessible.selected: index === root.selected

                        ListRow {
                            id: line

                            icon: entry.modelData.icon
                            iconOpacity: entry.minimized ? Theme.disabled : 1
                            text: entry.modelData.title
                            highlighted: entry.index === root.selected
                            onClicked: root._select(entry.index)
                        }

                        // The badge is at the corner of the icon, as on an app in the dock.
                        Badge {
                            objectName: "urgentRow"
                            x: Metrics.padRow + Metrics.iconSize + 3 - width
                            y: (Metrics.listRowHeight - Metrics.iconSize) / 2 - 2
                            visible: entry.modelData.urgent === true

                            Accessible.role: Accessible.Indicator
                            Accessible.name: "Needs you"
                        }

                        // Where the window is, when it is not on the screen. The row keeps this place free.
                        Icon {
                            objectName: "away"
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.padRow
                            anchors.verticalCenter: parent.verticalCenter
                            visible: name !== ""
                            name: entry.minimized ? "minimize" : entry.side < 0 ? (root.vertical ? "arrowUp" : "arrowLeft") : entry.side > 0 ? (root.vertical ? "arrowDown" : "arrowRight") : ""
                            size: Metrics.iconSmall
                            color: Theme.muted

                            Accessible.role: Accessible.Indicator
                            Accessible.name: entry.minimized ? "Minimized" : "Off the screen"
                        }
                    }
                }
            }
        }

        Rectangle {
            width: root._inner
            height: Metrics.lineWidth
            color: Theme.line
        }

        // The workspaces. The current one has the selected color.
        Row {
            spacing: Metrics.gap

            Repeater {
                model: root.workspaces

                T.AbstractButton {
                    id: space

                    required property var modelData
                    required property int index
                    readonly property bool isCurrent: index === root.current
                    readonly property bool isTarget: root.dragged >= 0 && index === root.dropWorkspace
                    readonly property bool urgent: !isCurrent && modelData.windows.some(window => window.urgent === true)

                    width: (root._inner - (root.workspaces.length - 1) * Metrics.gap) / Math.max(1, root.workspaces.length)
                    implicitHeight: implicitContentHeight + 2 * padding
                    padding: Metrics.space6
                    onClicked: root.current = index

                    Accessible.name: (modelData.name || "Workspace " + (index + 1)) + ", " + modelData.windows.length + (modelData.windows.length === 1 ? " window" : " windows") + (urgent ? ", needs you" : "")
                    Accessible.selected: isCurrent

                    contentItem: Column {
                        spacing: Metrics.space4

                        Item {
                            width: parent.width
                            height: 56

                            LayoutPreview {
                                width: parent.width
                                // The windows end above the field, and the workspace keeps its height.
                                height: parent.height - (nameEditor.active ? root._nameOverlap : 0)
                                windows: root._pictureOf(space.index)

                                DragCard {
                                    objectName: "workspaceCard"
                                    anchors.centerIn: parent
                                    visible: space.isTarget
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            height: Metrics.lineCaption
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
                        color: space.isCurrent ? Theme.selected : space.hovered && !space.isTarget ? Theme.hover : Theme.card

                        Behavior on color {
                            Tint {}
                        }

                        ZoneFrame {
                            objectName: "workspaceTarget"
                            anchors.fill: parent
                            visible: space.isTarget
                            active: true
                        }

                        FocusRing {
                            target: space
                            around: parent.radius
                        }
                    }

                    // Above the picture.
                    Badge {
                        objectName: "urgentWorkspace"
                        z: 1
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Metrics.space4
                        visible: space.urgent
                    }

                    // The field for the name, on the lower edge of the picture.
                    Loader {
                        id: nameEditor

                        z: 1
                        active: root.renaming && space.isCurrent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: Metrics.space4
                        sourceComponent: InputField {
                            objectName: "nameField"
                            implicitHeight: Metrics.controlHeight
                            leftPadding: Metrics.space8
                            rightPadding: Metrics.space8 + (root.renameWaits ? wait.width + Metrics.space4 : 0)
                            font.pixelSize: Metrics.textLabel
                            text: root.renamedText
                            placeholderText: "Name"
                            readOnly: root.renameWaits
                            Accessible.name: "Workspace name"
                            Accessible.description: root.renameWaits ? "Saving the name" : root.renameFault
                            onTextEdited: root.renameFault = ""
                            onAccepted: root.renaming = false
                            Keys.onEscapePressed: root.renaming = false
                            persistentSelection: true
                            Component.onCompleted: {
                                if (root._focusesName)
                                    forceActiveFocus();
                                if (text === root._workspace.name)
                                    selectAll();
                                else
                                    cursorPosition = length;
                            }

                            // In the shell the field has the focus. A window has one focus, so the story draws it.
                            Rectangle {
                                anchors.fill: parent
                                visible: !parent.activeFocus
                                radius: parent.background.radius
                                color: "transparent"
                                border.width: 1.5
                                border.color: Theme.focus

                                Rectangle {
                                    visible: !root.renameWaits
                                    x: parent.parent.cursorRectangle.x
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 2
                                    height: parent.parent.cursorRectangle.height
                                    radius: 1
                                    color: Theme.focus
                                }
                            }

                            Spinner {
                                id: wait

                                objectName: "nameWait"
                                anchors.right: parent.right
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                visible: root.renameWaits
                            }
                        }
                    }
                }
            }
        }

        InlineMessage {
            objectName: "renameFault"
            width: root._inner
            visible: root.renameFault !== ""
            kind: "error"
            text: root.renameFault
        }
    }
}
