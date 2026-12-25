// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The overview: a view that covers the full screen below the bar. It has the workspaces in one row. The selected
// workspace is large, so the user reads the titles of its windows and moves them. The other workspaces are small
// pictures beside it, in their order.
//
// The workspaces are dynamic, so the row has no button that adds or removes one. An empty workspace is always at the
// end. The row never becomes a grid. When the workspaces do not fit, the row scrolls, and the bar below it shows the
// part that the screen shows.
//
// The ground of the selected workspace has the selection tint. This ground has the windows of that workspace, the
// cards of its windows in no zone, and the bar of its strip. The selected window has the accent edge. A
// workspace shows its name only when the user gave it a name.
//
// A window that wants attention has a red dot. A small workspace with such a window has the dot at its corner. A
// workspace out of view has it on the bar of the row.
//
// On an upright monitor, the small workspaces are in a row below the large one, which then gets the full width.
//
// The actions of the workspace are next to the mode: each mode has the actions that change its windows. An action is
// for the workspace or for the selected window. "off" is a workspace where the windows float.
//
// The keys: an arrow key goes to the next window in its direction. Left and Right go on to the next workspace at the
// edge, and Page Up and Page Down go to it directly. Enter opens the selected window. Escape closes the overview. Tab
// goes to the windows, the cards, the mode and the actions.
//
// The overview has no title, no second list of the same windows and no key hints.
Item {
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
    readonly property int _others: workspaces.length - 1
    // The smallest width that still shows the windows of a workspace.
    readonly property real _smallMin: _upright ? 96 : 132
    readonly property var _windows: SamplePlacement.place(workspaces[current], mode, false)
    readonly property bool _cards: _windows.some(window => window.floating)
    // What the ground of the selected workspace has below the windows.
    readonly property real _below: (_cards ? cards.implicitHeight + Metrics.gap : 0) + (mode === "scrolling" ? stripBar.implicitHeight + Metrics.gapLoose : 0)
    readonly property real _nameSpace: workspaces.some(workspace => (workspace.name ?? "") !== "") || renamingWorkspace >= 0 ? Metrics.space6 + Metrics.controlHeight : 0
    readonly property real _refusalSpace: refusalMessage.visible ? refusalMessage.height + Metrics.gapLoose : 0
    readonly property real _heightLeft: height - barSpace - _refusalSpace - (chips.visible ? chips.height + Metrics.gapSection : 0) - _nameSpace - rowBar.implicitHeight - controls.height - 3 * Metrics.gapLoose - Metrics.pageMargin
    // The selected workspace takes what the small ones leave. It is never less than the half of the row.
    readonly property real _large: {
        const byHeight = (_heightLeft - _smallRow - _below - 2 * Metrics.space8) / _shape + 2 * Metrics.space8;
        const shared = (_room - _others * Metrics.gapLoose) / (1 + _others * 0.17);
        const enough = _room - _others * (_smallMin + Metrics.gapLoose);
        const wanted = _upright ? _room : enough >= _room / 2 ? Math.min(Math.max(shared, _room / 2), enough) : _room - 3 * (_smallMin + Metrics.gapLoose);
        return Math.floor(Math.max(Math.min(320, _room), Math.min(byHeight, wanted)));
    }
    readonly property real _small: _others === 0 ? 0 : _upright ? _uprightSmall : Math.floor(Math.max(_smallMin, Math.min(0.3 * _large, (_room - _large - _others * Metrics.gapLoose) / _others)))
    readonly property real _rowWidth: _upright ? Math.max(_large, _others * (_small + Metrics.gapLoose) - Metrics.gapLoose) : _large + _others * (_small + Metrics.gapLoose)
    readonly property real _picture: Math.round((_large - 2 * Metrics.space8) * _shape)
    readonly property real _largeHeight: _picture + 2 * Metrics.space8 + _below
    readonly property real _smallHeight: _heightOf(_small)
    // The row of the small workspaces below the large one, on an upright monitor.
    readonly property real _uprightSmall: Math.max(_smallMin, Math.min(140, (_room + Metrics.gapLoose) / Math.max(1, _others) - Metrics.gapLoose))
    readonly property real _smallRow: _upright && _others > 0 ? _heightOf(_uprightSmall) + _nameSpace + Metrics.gapLoose : 0
    property bool _ready: false
    property bool _complete: false

    function _windowsOf(index: int): var {
        return workspaces[index]?.windows ?? [];
    }
    function _focusedOn(index: int): int {
        return Math.max(0, _windowsOf(index).findIndex(window => window.focused === true));
    }
    function _nameOf(index: int): string {
        return workspaces[index]?.name || "Workspace " + (index + 1);
    }
    function _heightOf(small: real): real {
        return Math.round((small - 2 * Metrics.space6) * _shape) + 2 * Metrics.space6;
    }
    // The left edge of a workspace in the row.
    function _leftOf(index: int): real {
        if (_upright) {
            const middle = (_rowWidth - _others * (_small + Metrics.gapLoose) + Metrics.gapLoose) / 2;
            return Math.max(0, middle) + (index > current ? index - 1 : index) * (_small + Metrics.gapLoose);
        }
        return index * (_small + Metrics.gapLoose) + (index > current ? _large - _small : 0);
    }

    // Moves the row so that the selected workspace is in the middle.
    function _reveal() {
        const middle = Metrics.pageMargin + _leftOf(current) + (_upright ? _small : _large) / 2 - row.width / 2;
        row.contentX = Math.max(0, Math.min(row.contentWidth - row.width, middle));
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
                return;
            }
        }
        if (dx !== 0)
            _go(dx);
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
                "submenu": workspaces.map((workspace, index) => ({
                            "id": "workspace" + index,
                            "label": _nameOf(index),
                            "enabled": index !== current
                        }))
            }
        ];
        const zones = workspaces[current].zones ?? [];
        if (mode === "snapping" && zones.length > 0)
            entries.push({
                "id": "zones",
                "label": "Place in zone",
                "submenu": zones.map((zone, index) => ({
                            "id": "zone" + index,
                            "label": "Zone " + (index + 1),
                            "enabled": window.zone !== index
                        }))
            });
        menu.accessibleName = window.title;
        menu.open(position.x, position.y, entries);
    }

    implicitWidth: 1280
    implicitHeight: 720
    onCurrentChanged: {
        if (_complete)
            selected = _focusedOn(current);
        _reveal();
    }
    on_RowWidthChanged: _reveal()
    onWidthChanged: _reveal()
    Component.onCompleted: {
        _complete = true;
        _reveal();
        Qt.callLater(() => {
            root._ready = !Session.capture;
            if (root.menuOpen)
                root._openMenu(windows.mapToItem(root, windows.middle()));
        });
    }

    Keys.onPressed: event => {
        const steps = {
            [Qt.Key_Left]: () => _move(-1, 0),
            [Qt.Key_Right]: () => _move(1, 0),
            [Qt.Key_Up]: () => _move(0, -1),
            [Qt.Key_Down]: () => _move(0, 1),
            [Qt.Key_PageUp]: () => _go(-1),
            [Qt.Key_PageDown]: () => _go(1),
            [Qt.Key_Return]: () => opened(selected),
            [Qt.Key_Enter]: () => opened(selected),
            [Qt.Key_Escape]: () => dismissed()
        };
        const step = steps[event.key];
        if (step) {
            step();
            event.accepted = true;
        }
    }

    // The shade over the desktop. A press on it closes the overview.
    Rectangle {
        anchors.fill: parent
        color: Theme.shade

        TapHandler {
            onTapped: root.dismissed()
        }
    }

    Column {
        id: content

        // The message of a refused mode takes its space above, so that the mode stays below the pointer.
        y: root.barSpace + Math.max(0, (root.height - root.barSpace - Metrics.pageMargin - height - root._refusalSpace) / 2)
        width: root.width
        spacing: Metrics.gapLoose

        Row {
            id: chips

            visible: root.project !== "" || root.activeTags.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            bottomPadding: Metrics.gapLoose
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

        // The row goes to the edges of the screen, so a workspace that is only in part in view shows that there is more.
        Flickable {
            id: row
            objectName: "row"

            width: parent.width
            // The dot at the corner of a workspace has its place here.
            topMargin: Metrics.space4
            height: Metrics.space4 + spaces.height
            contentY: -Metrics.space4
            contentWidth: root._rowWidth + 2 * Metrics.pageMargin
            contentHeight: spaces.height
            interactive: contentWidth > width + 1
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            clip: interactive

            Behavior on contentX {
                enabled: root._ready && !row.dragging && !row.flicking

                FlowSpring {}
            }

            Item {
                id: spaces

                x: Metrics.pageMargin + Math.max(0, (root._room - root._rowWidth) / 2)
                width: root._rowWidth
                height: root._largeHeight + root._nameSpace + root._smallRow

                Repeater {
                    model: root.workspaces

                    SmallWorkspace {}
                }

                Rectangle {
                    id: large

                    // The row below it moves, and it stays in the middle of the screen.
                    x: root._upright ? row.contentX + (row.width - width) / 2 - spaces.x : root._leftOf(root.current)
                    width: root._large
                    height: root._largeHeight
                    radius: Metrics.radiusCard
                    color: Theme.selected
                    border.width: root.dropTarget === root.current ? Metrics.focusWidth : 0
                    border.color: root.draggingAsTab ? Theme.accent : Theme.target

                    Accessible.role: Accessible.Grouping
                    Accessible.name: root._nameOf(root.current) + ", " + (root.current + 1) + " of " + root.workspaces.length

                    Behavior on x {
                        enabled: root._ready && !root._upright

                        FlowSpring {}
                    }

                    // The cursor of the arrow keys on a workspace with no window.
                    FocusRing {
                        target: windows
                        around: parent.radius
                        visible: windows.visualFocus && root._windows.length === 0
                    }

                    OverviewWindows {
                        id: windows
                        objectName: "windows"

                        x: Metrics.space8
                        y: Metrics.space8
                        width: parent.width - 2 * Metrics.space8
                        height: root._picture
                        focus: true
                        windows: root._windows
                        zones: root.mode === "snapping" ? root.workspaces[root.current]?.zones ?? [] : []
                        mode: root.mode
                        selected: root.selected
                        zoneAt: root.zoneAt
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
                        anchors.centerIn: windows
                        visible: root._windows.length === 0 && windows.zones.length === 0
                        name: "window"
                        size: Metrics.iconLarge
                        color: Theme.muted
                    }

                    OverviewCards {
                        id: cards
                        objectName: "cardRow"

                        x: 2 * Metrics.space8
                        y: windows.y + windows.height + Metrics.gap
                        width: parent.width - 2 * x
                        windows: root._windows
                        selected: root.selected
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

                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height - Metrics.gapLoose - height
                        visible: windows.scrolls
                        start: windows.viewStart
                        end: windows.viewEnd
                        marks: windows.marks
                        ground: large.color
                    }
                }

                NameLabel {
                    x: large.x
                    y: large.height + Metrics.space6
                    width: large.width
                    workspace: root.current
                }
            }
        }

        // The part of the row that the screen shows.
        OverviewScroll {
            id: rowBar
            objectName: "rowBar"

            anchors.horizontalCenter: parent.horizontalCenter
            opacity: row.interactive ? 1 : 0
            start: row.contentX / Math.max(1, row.contentWidth)
            end: (row.contentX + row.width) / Math.max(1, row.contentWidth)
            // The dot of a workspace is at its right corner.
            marks: !row.interactive ? [] : root.workspaces.map((workspace, index) => index).filter(index => index !== root.current && root._windowsOf(index).some(SamplePlacement.asks)).map(index => {
                const right = Metrics.pageMargin + root._leftOf(index) + root._small;
                return {
                    "title": root._nameOf(index),
                    "from": (right - Metrics.space8) / row.contentWidth,
                    "to": right / row.contentWidth
                };
            })
        }

        InlineMessage {
            id: refusalMessage
            objectName: "refusal"

            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(placement.width, 320)
            visible: root.refusal !== ""
            kind: "error"
            text: root.refusal
            dismissable: true
            onDismissed: {
                root.refusal = "";
                placement.forceActiveFocus(Qt.OtherFocusReason);
            }
        }

        Row {
            id: controls

            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Metrics.gapSection

            Segmented {
                id: placement
                objectName: "placement"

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
                    },
                    {
                        "value": "off",
                        "text": "Off"
                    }
                ]
                value: root.mode
                onPicked: value => {
                    root.refusal = "";
                    root.mode = value;
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                visible: actionButtons.count > 0
                spacing: Metrics.space4

                Repeater {
                    id: actionButtons

                    model: root.actions[root.mode] ?? []

                    Button {
                        required property var modelData

                        flat: true
                        icon.name: modelData[0]
                        text: modelData[1]
                    }
                }
            }
        }
    }

    // The window that the user moves over a zone.
    DragCard {
        readonly property var zone: root.workspaces[root.current]?.zones?.[root.zoneAt] ?? null
        visible: zone !== null && root.draggingWindow !== ""
        x: spaces.x + large.x + windows.x - row.contentX + ((zone?.[0] ?? 0) + (zone?.[2] ?? 0) / 2) * windows.width - width / 2
        y: content.y + row.y + Metrics.space4 + windows.y + ((zone?.[1] ?? 0) + (zone?.[3] ?? 0) * 0.7) * windows.height
    }

    ContextMenu {
        id: menu

        anchors.fill: parent
        boundsMargin: Metrics.space8
        onTriggered: id => {
            if (id.startsWith("zone") && id !== "zones")
                root._fill(Number(id.slice(4)));
        }
    }

    // A workspace that is not selected: a small picture of its windows. A press selects it.
    component SmallWorkspace: Item {
        id: small

        required property var modelData
        required property int index
        readonly property bool asks: (modelData.windows ?? []).some(SamplePlacement.asks)

        // Some renderers do not clip the icons of a workspace that is out of view.
        visible: index !== root.current && spaces.x + x + width > row.contentX && spaces.x + x < row.contentX + row.width
        x: root._leftOf(index)
        y: root._upright ? root._largeHeight + root._nameSpace + Metrics.gapLoose : Math.round((root._largeHeight - root._smallHeight) / 2)
        width: root._small
        height: root._smallHeight

        Behavior on x {
            enabled: root._ready

            FlowSpring {}
        }

        T.AbstractButton {
            id: button

            anchors.fill: parent
            padding: Metrics.space6
            scale: down ? Metrics.pressScale : 1
            // The arrow keys go to each workspace, so Tab does not stop at ten of them.
            focusPolicy: Qt.NoFocus
            onClicked: root.picked(small.index)

            Accessible.name: root._nameOf(small.index) + ", " + (small.index + 1) + " of " + root.workspaces.length
            Accessible.description: small.asks ? "A window needs attention" : ""

            Behavior on scale {
                enabled: root._ready

                SnapSpring {
                    epsilon: 0.002
                }
            }

            contentItem: LayoutPreview {
                // One window has the focus, and it is on the selected workspace.
                windows: SamplePlacement.place(small.modelData, small.modelData.mode ?? "tiling").filter(window => !window.floating).map(window => Object.assign(window, {
                        "focused": false
                    }))
            }

            background: Rectangle {
                radius: Metrics.radiusCard
                color: button.hovered ? Theme.hover : Theme.card
                border.width: root.dropTarget === small.index ? Metrics.focusWidth : 0
                border.color: root.draggingAsTab ? Theme.accent : Theme.target

                Behavior on color {
                    Tint {}
                }
            }
        }

        DragCard {
            anchors.centerIn: parent
            visible: root.draggingWindow !== "" && root.dropTarget === small.index
            maximumWidth: parent.width - Metrics.space16
        }

        // At the corner, as on an app in the dock.
        Badge {
            objectName: "workspaceDot"
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: -Metrics.space2
            visible: small.asks
        }

        NameLabel {
            y: parent.height + Metrics.space6
            width: parent.width
            workspace: small.index
        }
    }

    // The name that the user gave to a workspace, or the field for it.
    component NameLabel: Item {
        id: label

        property int workspace: 0
        readonly property string name: root.workspaces[workspace]?.name ?? ""
        readonly property bool renaming: workspace === root.renamingWorkspace

        height: Metrics.controlHeight

        Text {
            visible: !label.renaming
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: label.name
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: label.workspace === root.current ? Theme.text : Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: label.workspace === root.current ? Metrics.weightStrong : Metrics.weightBody
        }

        TextField {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: label.renaming
            width: Math.min(parent.width, 240)
            implicitHeight: Metrics.controlHeight
            text: label.name
            placeholderText: "Name"
            font.pixelSize: Metrics.textLabel

            Accessible.name: "Workspace name"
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
