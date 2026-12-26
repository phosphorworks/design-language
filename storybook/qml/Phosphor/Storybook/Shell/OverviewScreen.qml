// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The overview: a view that covers the full screen below the bar. The selected workspace is large, so the user reads
// the titles of its windows and moves them. All workspaces are small pictures in a column at the right, in their
// order. The selected one is there too, with the selection tint, as in the window map. Thus no picture changes its
// place when the user selects a different workspace. On an upright monitor, the pictures are a row below the large
// workspace, which is then wider.
//
// The workspaces are dynamic, so the column has no button that adds or removes one. An empty workspace is always at
// the end. The column scrolls when the workspaces do not fit. Then the bar beside it shows the part in view.
//
// The large workspace and the mode keep their places and their sizes. The place below the large workspace is for
// the cards of the windows in no zone, or for the bar of the strip. It stays when it is empty.
//
// A small workspace shows a frame for each window that has a place. When its windows are all in no zone, it shows their
// icons in a row, so that it does not look empty. A number tells how many icons do not fit.
//
// A window that wants attention has a red dot. Its workspace has the dot too, but not the selected one, which shows
// the window. A workspace out of view has the dot on the bar of the column.
//
// The actions of the workspace are next to the mode: each mode has the actions that change its windows. An action is
// for the workspace or for the selected window. "off" is a workspace where the windows float. When the workspace does
// not get the mode that the user chose, a message next to the modes tells why.
//
// The keys: an arrow key goes to the next window in its direction. Left and Right go on to the next workspace at the
// edge, and Page Up and Page Down go to it directly. Enter opens the selected window, and closes
// the overview on an empty workspace. F2 gives the workspace a
// name. Escape closes the overview. Tab goes to the windows, the cards, the mode and the actions.
// The menu key opens the menu of the selected window.
//
// The overview has no title and no key hints.
FocusScope {
    id: root

    property int current: 0
    property int selected: _focusedOn(current)
    property string mode: "tiling" // snapping, tiling, scrolling, off
    // The space at the top that the bar takes.
    property real barSpace: Metrics.barHeight + 2 * Metrics.surfaceGap
    // Optional project session chip, active tag chips and drag preview.
    property string project
    property list<string> activeTags
    property int renamingWorkspace: -1
    property string draggingWindow
    property bool draggingAsTab: false
    property int dropTarget: -1
    // The zone below the window that the user moves. A value below 0 is no zone.
    property int zoneAt: -1
    // Why the shell cannot give the workspace the mode that the user chose. The mode stays.
    property string refusal: ""
    // The menu of the selected window is open at the start.
    property bool menuOpen: false
    readonly property var actions: ({
            "snapping": [["zones", "Snap all"], ["edit", "Edit the layout"]],
            "tiling": [["sync", "Arrange again"], ["star", "Make it the main window"]],
            "scrolling": [["fullscreen", "Fill the column"], ["scrolling", "Same width"]],
            "off": []
        })
    // Each workspace: { name, windows, mode?, zones? }. See SamplePlacement.place() for a window.
    property var workspaces: SamplePlacement.workspaces

    signal picked(int index)
    signal opened(int index)
    signal dismissed

    // A workspace has the shape of the screen below the bar.
    readonly property real _shape: Math.max(0.2, (height - barSpace) / Math.max(1, width))
    readonly property real _room: width - 2 * Metrics.pageMargin
    readonly property bool _upright: _shape > 1
    readonly property var _windows: SamplePlacement.place(workspaces[current], mode, false)
    // The place between the bar and the controls. It is the same in each mode, and it has space for a message
    // of two lines.
    readonly property real _top: barSpace + (chips.visible ? chips.height + Metrics.gapLoose : 0)
    readonly property real _bottom: (_oneLine ? placement.y + (placement.height - _messageSpace) / 2 : placement.y - Metrics.gapLoose - _messageSpace) - Metrics.gapLoose
    readonly property real _messageSpace: 2 * Metrics.lineBody + 2 * Metrics.space12
    // The place below the large workspace, for the cards and the bar of the strip.
    readonly property real _slot: Metrics.gap + cards.implicitHeight
    readonly property real _large: {
        const across = _upright ? _room : _room - 132 - Metrics.gapLoose;
        const down = _bottom - _top - _slot - (_upright ? _heightOf(_small) + 2 * Metrics.gapLoose : 0);
        return Math.floor(Math.max(200, Math.min(across, (down - 2 * Metrics.space8) / _shape + 2 * Metrics.space8)));
    }
    readonly property real _largeHeight: Math.round((_large - 2 * Metrics.space8) * _shape) + 2 * Metrics.space8
    // The place beside the large workspace.
    readonly property real _beside: Math.min(240, _room - _large - Metrics.gapLoose)
    // The width of a small workspace. Four of them fit. It is the same for each number of workspaces, so a workspace
    // that comes or goes does not change the others.
    readonly property real _small: _upright ? Math.floor(Math.max(96, Math.min(140, (_room + Metrics.gap) / 4 - Metrics.gap))) : Math.min(_beside, Math.max(132, _fitting))
    readonly property real _fitting: {
        const each = Math.floor((_largeHeight + _slot + Metrics.gap) / 4) - Metrics.gap;
        return Math.floor((each - _heightOf(2 * Metrics.space6)) / _shape) + 2 * Metrics.space6;
    }
    readonly property real _smallHeight: _heightOf(_small)
    // The message has a place beside the modes when the screen is wide enough.
    readonly property bool _oneLine: (width - placement.width) / 2 - Metrics.gapSection - Metrics.pageMargin >= Math.max(actionRows.width, refusalMessage.width)
    property bool _ready: false
    property bool _complete: false
    // A press beside the menu closes it. True until its release, because the same press must not go to the part below.
    property bool _menuCloses: false
    readonly property bool _takesPress: !menu.shown && !_menuCloses
    // The mode of each workspace that the user saw or changed here.
    property var _modes: ({})

    function _windowsOf(index: int): var {
        return workspaces[index]?.windows ?? [];
    }
    function _focusedOn(index: int): int {
        return Math.max(0, _windowsOf(index).findIndex(window => window.focused === true));
    }
    function modeOf(index: int): string {
        return _modes[index] ?? workspaces[index]?.mode ?? "tiling";
    }
    function _keepMode() {
        _modes = Object.assign({}, _modes, {
            [current]: mode
        });
    }
    function _nameOf(index: int): string {
        return workspaces[index]?.name || "Workspace " + (index + 1);
    }
    function _heightOf(small: real): real {
        return Math.round((small - 2 * Metrics.space6) * _shape) + Metrics.space4 + Metrics.lineCaption + 2 * Metrics.space6;
    }

    // Moves the column only as far as necessary. A part of the next workspace also comes into view.
    function _reveal() {
        const step = (_upright ? _small : _smallHeight) + Metrics.gap, size = step - Metrics.gap;
        const view = _upright ? column.width : column.height, content = _upright ? column.contentWidth : column.contentHeight;
        const now = _upright ? column.contentX : column.contentY;
        const next = Math.min(Math.max(now, current * step + size + Metrics.space24 - view), current * step - Metrics.space24);
        const at = Math.max(0, Math.min(content - view, next));
        if (_upright)
            column.contentX = at;
        else
            column.contentY = at;
    }

    function _go(by: int) {
        const next = current + by;
        if (next >= 0 && next < workspaces.length)
            picked(next);
    }

    // The next window in a direction. The cards are one row below the windows.
    function _move(dx: int, dy: int) {
        const at = index => {
            const window = _windows[index], card = cards.shown.indexOf(index);
            return card >= 0 ? Qt.point((card + 0.5) / cards.shown.length, 1.5) : Qt.point(window.x + window.w / 2, window.y + window.h / 2);
        };
        if (_windows[selected]) {
            const from = at(selected);
            let best = -1, least = Infinity;
            _windows.forEach((window, index) => {
                const to = at(index), along = dx * (to.x - from.x) + dy * (to.y - from.y);
                const across = Math.abs(dx !== 0 ? to.y - from.y : to.x - from.x);
                if (index !== selected && along > 0.01 && along + 2 * across < least && (dx === 0 || across < 0.9)) {
                    best = index;
                    least = along + 2 * across;
                }
            });
            if (best >= 0) {
                selected = best;
                if (!cards.focusCard(best))
                    windows.forceActiveFocus(Qt.TabFocusReason);
                return;
            }
        }
        if (dx !== 0)
            _go(dx);
    }

    // Enter on a workspace with no window goes to that workspace.
    function _openSelected() {
        if (_windows[selected])
            opened(selected);
        else
            dismissed();
    }

    function _endMenuPress() {
        if (!pointer.active)
            _menuCloses = false;
    }

    // The focus must not stay on a card or a name field that goes away.
    function _focusWindows() {
        // A hidden overview takes no keys from the desktop.
        if (visible)
            windows.forceActiveFocus(Qt.OtherFocusReason);
        else
            windows.focus = true;
    }

    // The cursor shows after a key, also when a pointer or a menu gave the focus. It is on the card of a selected window
    // in no zone.
    function _showCursor() {
        if (visible && windows.activeFocus && !cards.focusCard(selected))
            windows.focusReason = Qt.TabFocusReason;
    }

    function _fill(zone: int) {
        const all = workspaces.slice(), workspace = all[current];
        const from = workspace.windows[selected]?.zone;
        // The window in that zone takes the place of the selected one.
        all[current] = Object.assign({}, workspace, {
            "windows": workspace.windows.map((window, index) => Object.assign({}, window, {
                    "zone": index === selected ? zone : window.zone === zone ? from : window.zone
                }))
        });
        const kept = selected;
        workspaces = all;
        selected = kept;
        _focusWindows();
    }

    // The window goes to the end of a different workspace. One empty workspace is always at the end, and another
    // workspace goes away with its last window. Then the next one takes its place.
    function _moveTo(index: int) {
        const window = workspaces[current].windows[selected];
        if (index === current || !window)
            return;
        const all = workspaces.slice();
        all[current] = Object.assign({}, all[current], {
            "windows": all[current].windows.filter((other, at) => at !== selected)
        });
        all[index] = Object.assign({}, all[index], {
            "windows": all[index].windows.concat([Object.assign({}, window, {
                    "focused": false,
                    "zone": undefined
                })])
        });
        const goes = all[current].windows.length === 0;
        if (goes) {
            all.splice(current, 1);
            const modes = {};
            Object.keys(_modes).map(Number).filter(at => at !== current).forEach(at => modes[at > current ? at - 1 : at] = _modes[at]);
            _modes = modes;
        }
        if (all[all.length - 1].windows.length > 0)
            all.push({
                "name": "",
                "windows": []
            });
        workspaces = all;
        selected = _focusedOn(current);
        if (goes)
            mode = modeOf(current);
    }

    function _rename(index: int, name: string) {
        const all = workspaces.slice(), kept = selected;
        all[index] = Object.assign({}, all[index], {
            "name": name.trim()
        });
        workspaces = all;
        selected = kept;
        _endRename();
    }

    function _endRename() {
        renamingWorkspace = -1;
        _focusWindows();
    }

    function _openMenu(position: point) {
        const window = _windows[selected];
        if (!window)
            return;
        const entries = [
            {
                "section": true,
                "label": window.title
            },
            {
                "id": "open",
                "label": "Open",
                "icon": "window",
                "shortcut": "Enter"
            },
            {
                "id": "workspaces",
                "label": "Move to workspace",
                "icon": "arrowRight",
                "submenu": workspaces.map((workspace, index) => ({
                            "id": "workspace" + index,
                            "label": _nameOf(index),
                            "checkable": true,
                            "checked": index === current
                        }))
            }
        ];
        const zones = workspaces[current].zones ?? [];
        if (mode === "snapping" && zones.length > 0)
            entries.push({
                "id": "zones",
                "label": "Place in zone",
                "icon": "zones",
                "submenu": zones.map((zone, index) => ({
                            "id": "zone" + index,
                            "label": "Zone " + (index + 1),
                            "checkable": true,
                            "checked": index === window.zone
                        }))
            });
        menu.accessibleName = window.title;
        menu.open(position.x, position.y, entries);
    }

    implicitWidth: 1280
    implicitHeight: 720
    onModeChanged: {
        if (_complete)
            _keepMode();
        if (cards.activeFocus)
            _focusWindows();
    }
    onCurrentChanged: {
        if (_complete) {
            if (renamingWorkspace >= 0 || cards.activeFocus)
                _focusWindows();
            renamingWorkspace = -1;
            selected = _focusedOn(current);
            cards.restart();
            // Later, when the owner has set the mode of the workspace.
            Qt.callLater(_keepMode);
        }
        _reveal();
    }
    // A rename and a menu do not wait for the next time.
    onVisibleChanged: if (!visible && _complete) {
        renamingWorkspace = -1;
        menu.close();
        _focusWindows();
    }
    on_SmallHeightChanged: _reveal()
    onWidthChanged: _reveal()
    onHeightChanged: _reveal()
    Component.onCompleted: {
        _complete = true;
        _keepMode();
        _reveal();
        Qt.callLater(() => {
            root._ready = !Session.capture;
            if (root.menuOpen)
                root._openMenu(windows.mapToItem(root, windows.middle()));
        });
    }

    // A hidden item can keep the focus.
    Keys.enabled: visible
    Keys.onPressed: event => {
        // The name field or the menu has the keys.
        if (renamingWorkspace >= 0 || menu.shown)
            return;
        const steps = {
            [Qt.Key_Left]: () => _move(-1, 0),
            [Qt.Key_Right]: () => _move(1, 0),
            [Qt.Key_Up]: () => _move(0, -1),
            [Qt.Key_Down]: () => _move(0, 1),
            [Qt.Key_PageUp]: () => _go(-1),
            [Qt.Key_PageDown]: () => _go(1),
            [Qt.Key_F2]: () => renamingWorkspace = current,
            [Qt.Key_Menu]: () => _openMenu(windows.mapToItem(root, windows.middle())),
            [Qt.Key_Escape]: () => dismissed()
        };
        const step = steps[event.key];
        if (step) {
            step();
            Qt.callLater(_showCursor);
            event.accepted = true;
        }
    }

    PointHandler {
        id: pointer

        acceptedButtons: Qt.AllButtons
        onActiveChanged: if (!active)
            Qt.callLater(root._endMenuPress)
    }

    // The shade over the desktop. A press on it closes the overview.
    Rectangle {
        anchors.fill: parent
        color: Theme.shade

        TapHandler {
            enabled: root._takesPress
            // The handlers of the parts above do not take the press.
            onTapped: point => {
                const on = item => item.visible && item.contains(item.mapFromItem(null, point.scenePosition));
                if (![large, cards, column, columnBar, stripBar, placement, actionRows, refusalMessage, chips].some(on))
                    root.dismissed();
            }
        }
    }

    Row {
        id: chips

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.barSpace
        visible: root.project !== "" || root.activeTags.length > 0
        spacing: Metrics.space6

        Chip {
            visible: root.project !== ""
            iconName: "layers"
            text: root.project
            Accessible.name: "Project " + root.project
        }

        Repeater {
            model: root.activeTags

            Chip {
                required property string modelData

                iconName: "tag"
                text: modelData
                tone: "accent"
            }
        }
    }

    Rectangle {
        id: large
        objectName: "large"

        readonly property real _all: root._largeHeight + root._slot + (root._upright ? root._smallHeight + 2 * Metrics.gapLoose : 0)

        x: Math.round((root.width - width - (root._upright ? 0 : root._beside + Metrics.gapLoose)) / 2)
        y: Math.round(root._top + Math.max(0, (root._bottom - root._top - _all) / 2))
        width: root._large
        height: root._largeHeight
        radius: Metrics.radiusCard
        color: Theme.selected

        Accessible.role: Accessible.Grouping
        Accessible.name: root._nameOf(root.current) + ", " + (root.current + 1) + " of " + root.workspaces.length

        // The cursor of the arrow keys on a workspace with no window.
        FocusRing {
            target: windows
            around: parent.radius
            visible: windows.visualFocus && root._windows.length === 0
        }

        OverviewWindows {
            id: windows
            objectName: "windows"

            anchors.fill: parent
            anchors.margins: Metrics.space8
            focus: true
            windows: root._windows
            zones: root.mode === "snapping" ? root.workspaces[root.current]?.zones ?? [] : []
            mode: root.mode
            takesPress: root._takesPress
            selected: root.selected
            zoneAt: root.zoneAt
            // The keyboard cursor is on a window here, and not on a card.
            onVisualFocusChanged: if (visualFocus && root._windows[root.selected]?.floating === true)
                root.selected = Math.max(0, root._windows.findIndex(window => !window.floating))
            Keys.enabled: root.visible
            Keys.onReturnPressed: root._openSelected()
            Keys.onEnterPressed: root._openSelected()
            onOpened: index => {
                root.selected = index;
                root.opened(index);
            }
            onFilled: zone => root._fill(zone)
            onMenuAsked: (index, position) => {
                root.selected = index;
                root._openMenu(mapToItem(root, position));
            }
        }

        // An empty workspace has one quiet icon in the place of its windows.
        Icon {
            anchors.centerIn: parent
            visible: root._windows.length === 0 && windows.zones.length === 0
            name: "window"
            size: Metrics.iconLarge
            color: Theme.muted
        }
    }

    OverviewCards {
        id: cards
        objectName: "cardRow"

        x: large.x
        y: large.y + large.height + Metrics.gap
        width: large.width
        takesPress: root._takesPress
        windows: root._windows
        selected: root.selected
        onReached: index => root.selected = index
        onOpened: index => {
            root.selected = index;
            root.opened(index);
        }
        onMenuAsked: (index, position) => {
            root.selected = index;
            root._openMenu(mapToItem(root, position));
        }
    }

    OverviewScroll {
        id: stripBar
        objectName: "stripBar"

        x: large.x + (large.width - width) / 2
        y: large.y + large.height + Metrics.gapLoose
        visible: windows.scrolls
        start: windows.viewStart
        end: windows.viewEnd
        marks: windows.marks
    }

    // All workspaces in their order. The column is as high as the large workspace and its cards.
    Flickable {
        id: column
        objectName: "column"

        readonly property real step: (root._upright ? root._small : root._smallHeight) + Metrics.gap
        readonly property real length: root.workspaces.length * step - Metrics.gap

        x: root._upright ? Math.max(Metrics.pageMargin, (root.width - length) / 2) : large.x + large.width + Metrics.gapLoose
        y: root._upright ? large.y + large.height + root._slot + Metrics.gapLoose : large.y
        width: root._upright ? Math.min(length, root._room) : root._small
        height: root._upright ? root._smallHeight : Math.min(length, large.height + root._slot)
        contentWidth: root._upright ? length : width
        contentHeight: root._upright ? height : length
        interactive: length > (root._upright ? width : height) + 1
        flickableDirection: root._upright ? Flickable.HorizontalFlick : Flickable.VerticalFlick
        boundsBehavior: Flickable.StopAtBounds
        clip: interactive

        Behavior on contentX {
            enabled: root._ready && !column.dragging && !column.flicking

            FlowSpring {}
        }
        Behavior on contentY {
            enabled: root._ready && !column.dragging && !column.flicking

            FlowSpring {}
        }

        Repeater {
            model: root.workspaces

            SmallWorkspace {}
        }
    }

    // The part of the column in view.
    OverviewScroll {
        id: columnBar
        objectName: "columnBar"

        readonly property real view: root._upright ? column.width : column.height
        readonly property real at: root._upright ? column.contentX : column.contentY

        vertical: !root._upright
        x: vertical ? column.x + column.width + Metrics.gap : (root.width - width) / 2
        y: vertical ? column.y + (column.height - height) / 2 : column.y + column.height + Metrics.gap
        visible: column.interactive
        start: at / Math.max(1, column.length)
        end: (at + view) / Math.max(1, column.length)
        // The dot of a workspace is at its top right corner.
        marks: !column.interactive ? [] : root.workspaces.map((workspace, index) => index).filter(index => index !== root.current && root._windowsOf(index).some(SamplePlacement.asks)).map(index => {
            const from = index * column.step + (vertical ? Metrics.space4 : root._small - Metrics.space4 - Metrics.space8);
            return {
                "title": root._nameOf(index),
                "from": from / column.length,
                "to": (from + Metrics.space8) / column.length
            };
        })
    }

    // The modes and the message have fixed places. Only the actions change with the mode.
    InlineMessage {
        id: refusalMessage
        objectName: "refusal"

        x: root._oneLine ? placement.x - Metrics.gapSection - width : (root.width - width) / 2
        y: root._oneLine ? placement.y + (placement.height - height) / 2 : placement.y - Metrics.gapLoose - height
        width: 320
        visible: root.refusal !== ""
        kind: "error"
        text: root.refusal
        dismissable: true
        onDismissed: {
            root.refusal = "";
            placement.forceActiveFocus(Qt.OtherFocusReason);
        }
    }

    Segmented {
        id: placement
        objectName: "placement"

        x: Math.round(root._oneLine ? (root.width - width) / 2 : (root.width - width - Metrics.gapSection - actionRows.width) / 2)
        y: root.height - Metrics.pageMargin - height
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
            },
            {
                "value": "off",
                "text": "Off"
            }
        ]
        onPicked: value => {
            if (root._menuCloses) {
                placement.value = root.mode;
                return;
            }
            root.refusal = "";
            root.mode = value;
        }
    }

    // A press gives the control its own value, and that ends a plain binding.
    Binding {
        target: placement
        property: "value"
        value: root.mode
    }

    // As wide as the longest row of actions.
    Item {
        id: actionRows

        x: placement.x + placement.width + Metrics.gapSection
        y: placement.y
        width: {
            let widest = 0;
            for (let at = 0; at < rows.count; ++at)
                widest = Math.max(widest, rows.itemAt(at)?.implicitWidth ?? 0);
            return widest;
        }
        height: placement.height

        Repeater {
            id: rows

            model: Object.keys(root.actions)

            Row {
                id: actionRow

                required property string modelData

                anchors.verticalCenter: parent.verticalCenter
                // An item with `visible` false gets no width, so the row of a different mode is only transparent.
                opacity: enabled ? 1 : 0
                enabled: modelData === root.mode
                spacing: Metrics.space4

                Repeater {
                    model: root.actions[actionRow.modelData]

                    Button {
                        required property var modelData

                        flat: true
                        icon.name: modelData[0]
                        text: modelData[1]

                        Accessible.ignored: !actionRow.enabled
                        // The row of a different mode takes the place of this one.
                        onActiveFocusChanged: if (!activeFocus && !actionRow.enabled)
                            placement.forceActiveFocus(focusReason)
                    }
                }
            }
        }
    }

    // The window that the user moves over a zone.
    DragCard {
        readonly property var zone: root.workspaces[root.current]?.zones?.[root.zoneAt] ?? null

        visible: zone !== null && root.draggingWindow !== ""
        x: large.x + windows.x + ((zone?.[0] ?? 0) + (zone?.[2] ?? 0) / 2) * windows.width - width / 2
        y: large.y + windows.y + ((zone?.[1] ?? 0) + (zone?.[3] ?? 0) * 0.7) * windows.height
    }

    ContextMenu {
        id: menu

        anchors.fill: parent
        boundsMargin: Metrics.space8
        onClosed: {
            root._menuCloses = true;
            Qt.callLater(root._endMenuPress);
            root._focusWindows();
        }
        onTriggered: id => {
            if (id === "open")
                root.opened(root.selected);
            else if (id.startsWith("workspace") && id !== "workspaces")
                root._moveTo(Number(id.slice(9)));
            else if (id.startsWith("zone") && id !== "zones")
                root._fill(Number(id.slice(4)));
        }
    }

    // A workspace of the column: a small picture of its windows, and its name or its number, as in the window map. A
    // press selects it.
    component SmallWorkspace: T.AbstractButton {
        id: small

        required property var modelData
        required property int index
        readonly property bool isCurrent: index === root.current
        readonly property bool isTarget: root.dropTarget === index
        readonly property bool asks: !isCurrent && root._windowsOf(index).some(SamplePlacement.asks)

        objectName: "workspace"
        x: root._upright ? index * column.step : 0
        y: root._upright ? 0 : index * column.step
        width: root._small
        height: root._smallHeight
        padding: Metrics.space6
        // The keys go to each workspace, so Tab does not stop at ten of them.
        focusPolicy: Qt.NoFocus
        onClicked: root.picked(index)

        Accessible.name: root._nameOf(index) + ", " + (index + 1) + " of " + root.workspaces.length
        Accessible.description: asks ? "A window needs attention" : ""
        Accessible.selected: isCurrent

        contentItem: Item {
            LayoutPreview {
                id: picture

                readonly property var all: SamplePlacement.place(small.modelData, small.isCurrent ? root.mode : root.modeOf(small.index), root._windowsOf(small.index).length > 2)
                // The selected workspace shows its selected window.
                readonly property var placed: {
                    const shown = all.map((window, index) => Object.assign(window, {
                            "focused": small.isCurrent && index === root.selected
                        })).filter(window => !window.floating);
                    // The last one is on top.
                    return shown.filter(window => !window.focused).concat(shown.filter(window => window.focused));
                }

                width: parent.width
                height: parent.height - Metrics.space4 - (field.visible ? field.height : Metrics.lineCaption)
                windows: placed.map(window => Object.assign({}, window, {
                        "icon": undefined
                    }))

                // LayoutPreview shows no icon in a low window, such as one of five in a stack. This icon fits there.
                Repeater {
                    model: picture.placed

                    Icon {
                        required property var modelData
                        required property int index
                        // A window that is on top of this one can hide its middle.
                        readonly property bool hidden: picture.placed.slice(index + 1).some(top => Math.abs(top.x + top.w / 2 - modelData.x - modelData.w / 2) < top.w / 2 && Math.abs(top.y + top.h / 2 - modelData.y - modelData.h / 2) < top.h / 2)
                        readonly property real down: small.y + small.topPadding + y - column.contentY
                        readonly property real along: small.x + small.leftPadding + x - column.contentX

                        x: Math.round((modelData.x + modelData.w / 2) * picture.width - width / 2)
                        y: Math.round((modelData.y + modelData.h / 2) * picture.height - height / 2)
                        // Some renderers do not clip an icon that is past the edge of the column.
                        visible: !hidden && !(small.isTarget && root.draggingWindow !== "") && size >= 8 && down >= 0 && down + height <= column.height && along >= 0 && along + width <= column.width
                        name: modelData.icon
                        size: Math.floor(Math.min(Metrics.iconSmall, modelData.w * picture.width - Metrics.space8, modelData.h * picture.height - Metrics.space6))
                        color: modelData.focused ? Theme.text : Theme.muted
                    }
                }
            }

            // The windows in no zone, when no window has a place. The number takes the place of one icon.
            Row {
                id: looseIcons

                readonly property int count: picture.placed.length > 0 ? 0 : picture.all.length
                readonly property bool isTight: count > _fitting(Metrics.space12)
                readonly property int places: _fitting(spacing)
                readonly property int shown: count > places ? Math.max(0, places - 1) : count

                function _fitting(gap: int): int {
                    return Math.floor((picture.width + gap) / (Metrics.iconLarge + gap));
                }

                objectName: "looseIcons"
                anchors.centerIn: picture
                spacing: isTight ? Metrics.space8 : Metrics.space12
                visible: count > 0 && !(small.isTarget && root.draggingWindow !== "")

                Repeater {
                    model: looseIcons.shown

                    Icon {
                        required property int index
                        readonly property real down: small.y + small.topPadding + looseIcons.y - column.contentY
                        readonly property real along: small.x + small.leftPadding + looseIcons.x + x - column.contentX

                        // Some renderers do not clip an icon that is past the edge of the column.
                        opacity: down >= 0 && down + height <= column.height && along >= 0 && along + width <= column.width ? 1 : 0
                        name: picture.all[index]?.icon ?? ""
                        size: Metrics.iconLarge
                        color: Theme.muted
                    }
                }

                Text {
                    readonly property real down: small.y + small.topPadding + looseIcons.y - column.contentY
                    readonly property real along: small.x + small.leftPadding + looseIcons.x + x - column.contentX

                    objectName: "moreIcons"
                    opacity: down >= 0 && down + height <= column.height && along >= 0 && along + width <= column.width ? 1 : 0
                    width: Metrics.iconLarge
                    height: Metrics.iconLarge
                    visible: looseIcons.count > looseIcons.shown
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "+" + (looseIcons.count - looseIcons.shown)
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }
            }

            Text {
                anchors.bottom: parent.bottom
                width: parent.width
                visible: !field.visible
                horizontalAlignment: Text.AlignHCenter
                text: small.modelData.name || small.index + 1
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: small.isCurrent ? Theme.text : Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: small.isCurrent ? Metrics.weightStrong : Metrics.weightBody
            }

            TextField {
                id: field

                anchors.bottom: parent.bottom
                width: parent.width
                implicitHeight: Metrics.controlHeight
                visible: small.index === root.renamingWorkspace
                text: small.modelData.name
                placeholderText: "Name"
                font.pixelSize: Metrics.textLabel
                onVisibleChanged: _start()
                Component.onCompleted: _start()
                // Another part of this overview got the focus. A different window or view does not end the rename.
                onFocusChanged: if (!focus && root.renamingWorkspace === small.index)
                    root.renamingWorkspace = -1
                Keys.onReturnPressed: root._rename(small.index, text)
                Keys.onEnterPressed: root._rename(small.index, text)
                Keys.onEscapePressed: root._endRename()

                Accessible.name: "Workspace name"

                function _start() {
                    if (!visible)
                        return;
                    // The text of a rename that the user canceled goes away.
                    text = small.modelData.name;
                    selectAll();
                    forceActiveFocus(Qt.OtherFocusReason);
                }
            }

            DragCard {
                anchors.centerIn: picture
                visible: root.draggingWindow !== "" && small.isTarget
                maximumWidth: parent.width
            }
        }

        background: Rectangle {
            radius: Metrics.radiusCard
            color: small.isCurrent ? Theme.selected : small.hovered ? Theme.hover : Theme.card
            border.width: small.isTarget ? Metrics.focusWidth : 0
            border.color: root.draggingAsTab ? Theme.accent : Theme.target

            Behavior on color {
                Tint {}
            }
        }

        // Above the picture, as in the window map.
        Badge {
            objectName: "workspaceDot"
            z: 1
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Metrics.space4
            visible: small.asks
        }
    }

    // The window that the user moves, below the pointer.
    component DragCard: Rectangle {
        id: dragCard

        property real maximumWidth: 200

        width: Math.min(maximumWidth, dragRow.implicitWidth + 2 * Metrics.gapLoose)
        height: dragRow.implicitHeight + 2 * Metrics.gap
        radius: Metrics.radiusControl
        color: Theme.surface
        border.width: Metrics.lineWidth
        border.color: root.draggingAsTab ? Theme.accent : Theme.target

        Row {
            id: dragRow

            anchors.centerIn: parent
            spacing: Metrics.space6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: root.draggingAsTab ? "tabs" : "window"
                size: Metrics.iconSmall
                color: root.draggingAsTab ? Theme.accent : Theme.target
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, dragCard.maximumWidth - 2 * Metrics.gapLoose - Metrics.iconSmall - Metrics.space6)
                text: root.draggingAsTab ? "Tab " + root.draggingWindow : root.draggingWindow
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }
        }
    }
}
