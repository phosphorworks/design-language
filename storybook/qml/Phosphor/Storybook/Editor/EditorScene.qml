// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The layout editor. It covers one screen, and the screen is the canvas: a zone is in the place
// and has the size that a window gets. Thus the editor has no frame around the canvas. Its bar is
// above the canvas, as the bar of the shell is above the desktop. Each panel opens from its
// control in the bar.
//
// `mode` is "layout" for a layout of zones and "template" for a template of a scrolling strip.
// The mode "preview" is for a layout that the user cannot change, for example a layout of a
// tiling algorithm.
//
// A zone is { x, y, w, h, name } with the geometry from 0 to 1. `selection` is the list of the
// selected zones, by position in `zones`.
Rectangle {
    id: root

    property string mode: "layout"
    property string name: "Priority"
    property var zones: [
        {
            "x": 0,
            "y": 0,
            "w": 0.6,
            "h": 1,
            "name": "Main"
        },
        {
            "x": 0.6,
            "y": 0,
            "w": 0.4,
            "h": 0.5,
            "name": ""
        },
        {
            "x": 0.6,
            "y": 0.5,
            "w": 0.4,
            "h": 0.5,
            "name": ""
        }
    ]
    property var columns: [
        {
            "w": 0.25,
            "tabbed": false
        },
        {
            "w": 0.5,
            "tabbed": false
        },
        {
            "w": 0.25,
            "tabbed": true
        },
        {
            "w": 0.4,
            "tabbed": false
        }
    ]
    property var selection: []
    property int column: -1
    // The panel of the bar that is open: see EditorPanels.
    property string panel
    property bool inspector: false
    property string inspectorTab: "zone"
    property bool ownColors: false
    property bool dirty: false
    property bool barHidden: false
    property bool grid: false
    // The lines that a zone stopped at during a move, as shares of the screen, and the value that
    // the move shows.
    property var guides: ({
            "x": [],
            "y": []
        })
    property string readout
    // The frame that the user draws on the canvas to select zones.
    property rect band
    property point menuAt: Qt.point(-1, -1)
    property bool confirm: false
    // The states that the stories show: see EditorPanels, StripCanvas and ZoneInspector.
    property var screens: null
    property bool saved: true
    property bool builtIn: false
    property string widthMode: "Share"
    property var widths: [33, 50, 67]
    property bool vertical: false
    property bool fixed: false
    property int picking: -1
    property string toastAction
    // The space that the zone takes when the user lets it go with the fill key, as shares of the
    // screen.
    property rect ghost
    // What the editor does after the answer: it closes when this is empty. The question tells
    // the user the other cases, for example "the editor goes to DP-2".
    property string next
    property string toast

    readonly property bool editable: mode !== "preview"
    readonly property bool isTemplate: mode === "template"
    readonly property real gap: Metrics.space8
    // The frame around the selected zones.
    readonly property rect _box: {
        if (selection.length === 0)
            return Qt.rect(0, 0, 0, 0);
        let left = width, top = height, right = 0, bottom = 0;
        for (const index of selection) {
            const frame = rectOf(index);
            left = Math.min(left, frame.x);
            top = Math.min(top, frame.y);
            right = Math.max(right, frame.x + frame.width);
            bottom = Math.max(bottom, frame.y + frame.height);
        }
        return Qt.rect(left, top, right - left, bottom - top);
    }
    // The edges that two zones have in common. One handle moves each of them.
    readonly property var _dividers: {
        const found = {};
        const near = (a, b) => Math.abs(a - b) < 0.002;
        for (const a of zones) {
            for (const b of zones) {
                if (near(a.x + a.w, b.x)) {
                    const from = Math.max(a.y, b.y), to = Math.min(a.y + a.h, b.y + b.h);
                    if (to - from > 0.01) {
                        const key = "v" + b.x.toFixed(3);
                        const old = found[key];
                        found[key] = {
                            "upright": true,
                            "at": b.x,
                            "from": old ? Math.min(old.from, from) : from,
                            "to": old ? Math.max(old.to, to) : to
                        };
                    }
                }
                if (near(a.y + a.h, b.y)) {
                    const from = Math.max(a.x, b.x), to = Math.min(a.x + a.w, b.x + b.w);
                    if (to - from > 0.01) {
                        const key = "h" + b.y.toFixed(3);
                        const old = found[key];
                        found[key] = {
                            "upright": false,
                            "at": b.y,
                            "from": old ? Math.min(old.from, from) : from,
                            "to": old ? Math.max(old.to, to) : to
                        };
                    }
                }
            }
        }
        return Object.values(found);
    }

    // The frame of a zone on the canvas, in pixels. A zone at an edge of the screen has the gap
    // of the edge, and two zones have one gap between them.
    function rectOf(index: int): rect {
        const zone = zones[index];
        if (!zone)
            return Qt.rect(0, 0, 0, 0);
        const left = Math.round(zone.x * width) + (zone.x < 0.002 ? gap : gap / 2);
        const top = Math.round(zone.y * height) + (zone.y < 0.002 ? gap : gap / 2);
        const right = Math.round((zone.x + zone.w) * width) - (zone.x + zone.w > 0.998 ? gap : gap / 2);
        const bottom = Math.round((zone.y + zone.h) * height) - (zone.y + zone.h > 0.998 ? gap : gap / 2);
        return Qt.rect(left, top, right - left, bottom - top);
    }

    function pick(index: int, add: bool) {
        menuAt = Qt.point(-1, -1);
        if (index < 0)
            selection = [];
        else if (!add)
            selection = [index];
        else if (selection.includes(index))
            selection = selection.filter(entry => entry !== index);
        else
            selection = selection.concat([index]);
        if (selection.length === 0)
            inspector = false;
    }

    function _put(next) {
        zones = next;
        dirty = true;
    }

    function _share(value: real): string {
        return Math.round(value * 100) + "%";
    }

    function moveZone(index: int, dx: real, dy: real) {
        const zone = zones[index];
        const next = zones.slice();
        next[index] = Object.assign({}, zone, {
            "x": Math.max(0, Math.min(1 - zone.w, zone.x + dx)),
            "y": Math.max(0, Math.min(1 - zone.h, zone.y + dy))
        });
        _put(next);
        readout = _share(next[index].x) + ", " + _share(next[index].y);
    }

    function resizeZone(index: int, handle: string, dx: real, dy: real) {
        const zone = zones[index];
        let left = zone.x, top = zone.y, right = zone.x + zone.w, bottom = zone.y + zone.h;
        if (handle.toLowerCase().includes("left"))
            left = Math.max(0, Math.min(right - 0.05, left + dx));
        if (handle.toLowerCase().includes("right"))
            right = Math.min(1, Math.max(left + 0.05, right + dx));
        if (handle.startsWith("top"))
            top = Math.max(0, Math.min(bottom - 0.05, top + dy));
        if (handle.startsWith("bottom"))
            bottom = Math.min(1, Math.max(top + 0.05, bottom + dy));
        const next = zones.slice();
        next[index] = Object.assign({}, zone, {
            "x": left,
            "y": top,
            "w": right - left,
            "h": bottom - top
        });
        _put(next);
        readout = _share(right - left) + " × " + _share(bottom - top);
        readoutEnd.restart();
    }

    // Moves an edge that two or more zones have in common.
    function moveDivider(divider: var, delta: real) {
        const near = (a, b) => Math.abs(a - b) < 0.002;
        const to = Math.max(0.05, Math.min(0.95, divider.at + delta));
        _put(zones.map(zone => {
            if (divider.upright) {
                if (near(zone.x + zone.w, divider.at))
                    return Object.assign({}, zone, {
                        "w": to - zone.x
                    });
                if (near(zone.x, divider.at))
                    return Object.assign({}, zone, {
                        "x": to,
                        "w": zone.x + zone.w - to
                    });
            } else {
                if (near(zone.y + zone.h, divider.at))
                    return Object.assign({}, zone, {
                        "h": to - zone.y
                    });
                if (near(zone.y, divider.at))
                    return Object.assign({}, zone, {
                        "y": to,
                        "h": zone.y + zone.h - to
                    });
            }
            return zone;
        }));
    }

    function act(id: string) {
        const index = selection[0];
        const zone = zones[index];
        if (id === "properties") {
            inspector = !inspector;
        } else if (id === "delete") {
            _put(zones.filter((entry, at) => !selection.includes(at)));
            pick(-1, false);
        } else if (id === "splitRight" || id === "splitDown") {
            const across = id === "splitRight";
            const first = Object.assign({}, zone, across ? {
                "w": zone.w / 2
            } : {
                "h": zone.h / 2
            });
            const second = Object.assign({}, first, across ? {
                "x": zone.x + zone.w / 2,
                "name": ""
            } : {
                "y": zone.y + zone.h / 2,
                "name": ""
            });
            const next = zones.slice();
            next.splice(index, 1, first, second);
            _put(next);
        } else if (id === "duplicate") {
            _put(zones.concat([Object.assign({}, zone, {
                    "x": Math.min(1 - zone.w, zone.x + 0.04),
                    "y": Math.min(1 - zone.h, zone.y + 0.04),
                    "name": ""
                })]));
            pick(zones.length - 1, false);
        } else if (id === "add" && isTemplate) {
            if (columns.length < 16) {
                columns = columns.concat([
                    {
                        "w": 0.5,
                        "tabbed": false
                    }
                ]);
                dirty = true;
            }
        } else if (id === "add") {
            _put(zones.concat([
                {
                    "x": 0.375,
                    "y": 0.375,
                    "w": 0.25,
                    "h": 0.25,
                    "name": ""
                }
            ]));
            pick(zones.length - 1, false);
        }
    }

    function toggle(id: string) {
        panel = panel === id ? "" : id;
    }

    implicitWidth: 1180
    implicitHeight: 664

    // The value of a change of size goes away a moment after the last change.
    Timer {
        id: readoutEnd

        interval: 700
        onTriggered: root.readout = ""
    }
    radius: Metrics.radiusControl
    color: Theme.desktop
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // A press on the canvas takes the selection away and closes the panel.
    TapHandler {
        onTapped: {
            root.pick(-1, false);
            root.panel = "";
        }
    }

    // The lines of the grid that a zone stops at.
    Repeater {
        model: root.grid ? 9 : 0

        Rectangle {
            required property int index

            x: Math.round((index + 1) * root.width / 10)
            width: Metrics.lineWidth
            height: root.height
            color: Theme.line
        }
    }

    Repeater {
        model: root.grid ? 9 : 0

        Rectangle {
            required property int index

            y: Math.round((index + 1) * root.height / 10)
            width: root.width
            height: Metrics.lineWidth
            color: Theme.line
        }
    }

    // A part that does not show does not exist. A page of the storybook has many editors, and
    // each of them then costs only what it shows.
    Loader {
        anchors.centerIn: parent
        width: 320
        height: 180
        active: !root.isTemplate && root.zones.length === 0

        sourceComponent: EmptyState {
            iconName: "zones"
            text: "No zones"

            Button {
                text: "Add a zone"
                icon.name: "plus"
                onClicked: root.act("add")
            }
        }
    }

    // The zones. The selected zone has the accent color and the handles.
    Repeater {
        model: root.isTemplate ? 0 : root.zones.length

        ZoneFrame {
            id: zone

            required property int index
            readonly property rect frame: root.rectOf(index)
            readonly property bool picked: root.selection.includes(index)

            x: frame.x
            y: frame.y
            width: frame.width
            height: frame.height
            label: String(index + 1)
            text: (root.zones[index] ?? ({})).name ?? ""
            active: picked

            // The zone takes the press, so that the canvas below it does not get it.
            TapHandler {
                id: tap

                gesturePolicy: TapHandler.WithinBounds
                onTapped: {
                    root.pick(zone.index, (tap.point.modifiers & Qt.ControlModifier) !== 0);
                    root.panel = "";
                }
            }

            TapHandler {
                acceptedButtons: Qt.RightButton
                gesturePolicy: TapHandler.WithinBounds
                enabled: root.editable
                onTapped: eventPoint => {
                    root.pick(zone.index, false);
                    root.menuAt = zone.mapToItem(root, eventPoint.position.x, eventPoint.position.y);
                }
            }

            DragHandler {
                property point last: Qt.point(0, 0)

                target: null
                enabled: root.editable && zone.picked && root.selection.length === 1
                onActiveChanged: {
                    last = Qt.point(0, 0);
                    if (!active)
                        root.readout = "";
                }
                onActiveTranslationChanged: {
                    if (!active)
                        return;
                    root.moveZone(zone.index, (activeTranslation.x - last.x) / root.width, (activeTranslation.y - last.y) / root.height);
                    last = Qt.point(activeTranslation.x, activeTranslation.y);
                }
            }

            Loader {
                anchors.fill: parent
                active: root.editable && zone.picked && root.selection.length === 1

                sourceComponent: ResizeHandles {
                    onMoved: (handle, dx, dy) => root.resizeZone(zone.index, handle, dx / root.width, dy / root.height)
                }
            }
        }
    }

    // The handle on an edge that two zones have in common. It shows when no zone is selected: a
    // selected zone has its own handles in the same places. The model is the number of edges, so
    // that a handle stays the same item while the user moves it.
    Repeater {
        model: root.editable && !root.isTemplate && root.selection.length === 0 ? root._dividers.length : 0

        SplitHandle {
            id: divider

            required property int index
            readonly property var edge: root._dividers[index] ?? ({
                    "upright": true,
                    "at": 0,
                    "from": 0,
                    "to": 0
                })

            x: edge.upright ? Math.round(edge.at * root.width - width / 2) : Math.round((edge.from + edge.to) / 2 * root.width - width / 2)
            y: edge.upright ? Math.round((edge.from + edge.to) / 2 * root.height - height / 2) : Math.round(edge.at * root.height - height / 2)
            orientation: edge.upright ? Qt.Vertical : Qt.Horizontal
            label: edge.upright ? "Edge between two columns of zones" : "Edge between two rows of zones"
            onMoved: delta => root.moveDivider(divider.edge, delta / (divider.edge.upright ? root.width : root.height))
            onNudged: direction => root.moveDivider(divider.edge, direction * 0.01)
        }
    }

    Loader {
        anchors.fill: parent
        active: root.isTemplate

        sourceComponent: StripCanvas {
            vertical: root.vertical
            columns: root.columns
            selected: root.column
            onPicked: index => root.column = index
            onChanged: columns => {
                root.columns = columns;
                root.dirty = true;
            }
        }
    }

    // The space that the zone takes with the fill key.
    Rectangle {
        visible: root.ghost.width > 0
        x: Math.round(root.ghost.x * root.width) + root.gap / 2
        y: Math.round(root.ghost.y * root.height) + root.gap / 2
        width: Math.round(root.ghost.width * root.width) - root.gap
        height: Math.round(root.ghost.height * root.height) - root.gap
        radius: Metrics.radiusCard
        color: Theme.tint(Theme.accent, 0.12)
        border.width: Metrics.focusWidth
        border.color: Theme.tint(Theme.accent, 0.6)
    }

    // The frame that selects the zones inside it.
    Rectangle {
        visible: root.band.width > 0
        x: root.band.x
        y: root.band.y
        width: root.band.width
        height: root.band.height
        radius: Metrics.radiusInner
        color: Theme.tint(Theme.accent, 0.12)
        border.width: Metrics.lineWidth
        border.color: Theme.accent
    }

    // The lines that the zone stopped at.
    Repeater {
        model: root.guides.x

        Rectangle {
            required property real modelData

            x: Math.round(modelData * root.width)
            width: Metrics.lineWidth
            height: root.height
            color: Theme.target
        }
    }

    Repeater {
        model: root.guides.y

        Rectangle {
            required property real modelData

            y: Math.round(modelData * root.height)
            width: root.width
            height: Metrics.lineWidth
            color: Theme.target
        }
    }

    // The value of a move, above the zone that moves.
    Rectangle {
        visible: root.readout !== "" && root.selection.length > 0
        x: Math.round(root._box.x + (root._box.width - width) / 2)
        y: Math.round(root._box.y + root._box.height / 2 + 44)
        width: readoutText.implicitWidth + 2 * Metrics.space10
        height: Metrics.controlHeight - Metrics.space4
        radius: height / 2
        color: Theme.surface
        border.width: Metrics.lineWidth
        border.color: Theme.line

        Text {
            id: readoutText

            anchors.centerIn: parent
            text: root.readout
            color: Theme.text
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }
    }

    // The actions of the selection, at the bottom of the selection. The bar of the editor is at
    // the top of the screen, so the row is never below the bar.
    Loader {
        id: tools

        active: root.editable && !root.isTemplate && root.selection.length > 0 && root.readout === "" && root.menuAt.x < 0
        x: Math.round(Math.max(Metrics.space8, Math.min(root.width - width - Metrics.space8, root._box.x + (root._box.width - width) / 2)))
        y: Math.round(root._box.y + root._box.height - height - Metrics.space12)

        sourceComponent: ZoneTools {
            count: root.selection.length
            current: root.inspector ? "properties" : ""
            tools: root.selection.length > 1 ? [
                {
                    "id": "properties",
                    "icon": "palette",
                    "text": "Colors of the selected zones"
                },
                {
                    "id": "delete",
                    "icon": "trash",
                    "text": "Delete the selected zones"
                }
            ] : [
                {
                    "id": "splitRight",
                    "icon": "splitRight",
                    "text": "Split into a left and a right zone"
                },
                {
                    "id": "splitDown",
                    "icon": "splitDown",
                    "text": "Split into a top and a bottom zone"
                },
                {
                    "id": "fill",
                    "icon": "expand",
                    "text": "Fill the free space"
                },
                {
                    "id": "duplicate",
                    "icon": "copy",
                    "text": "Duplicate the zone"
                },
                {
                    "line": true
                },
                {
                    "id": "properties",
                    "icon": "tune",
                    "text": "Properties of the zone"
                },
                {
                    "id": "delete",
                    "icon": "trash",
                    "text": "Delete the zone"
                }
            ]
            onPicked: id => root.act(id)
        }
    }

    // The card is at the side of the selection that has more space, so that the user sees the
    // zone while its properties change. A selection that leaves no space at a side has the card
    // above the row of its actions. The card stays below the bar.
    Loader {
        id: card

        readonly property real after: root.width - root._box.x - root._box.width
        readonly property real before: root._box.x
        readonly property bool beside: Math.max(after, before) >= width + 2 * Metrics.space8
        readonly property real least: body.bar.y + body.bar.height + Metrics.space8

        active: tools.active && root.inspector
        x: Math.round(!beside ? Math.max(Metrics.space8, Math.min(root.width - width - Metrics.space8, tools.x + (tools.width - width) / 2)) : after >= before ? root._box.x + root._box.width + Metrics.space8 : root._box.x - width - Metrics.space8)
        y: Math.round(Math.max(least, Math.min(root.height - height - Metrics.space8, beside ? root._box.y + root._box.height - height : tools.y - height - Metrics.space8)))

        sourceComponent: ZoneInspector {
            zone: root.zones[root.selection[0] ?? 0] ?? ({})
            number: (root.selection[0] ?? 0) + 1
            many: root.selection.length > 1
            tab: root.inspectorTab
            ownColors: root.ownColors
            fixed: root.fixed
            picking: root.picking
            pickerLeft: card.x + card.width + 280 > root.width
        }
    }

    Loader {
        active: root.menuAt.x >= 0
        x: Math.min(root.width - width - Metrics.space8, root.menuAt.x)
        y: Math.min(root.height - height - Metrics.space8, root.menuAt.y)

        sourceComponent: ZoneMenu {}
    }

    // The bar and its panel, as one shape.
    ShellBody {
        id: body

        anchors.fill: parent
        visible: !root.barHidden
        bar: Qt.rect(Math.round((width - barRow.width) / 2) - Metrics.space8, 10, barRow.width + 2 * Metrics.space8, Metrics.barHeight)
        open: root.panel !== ""
        source: root.panel === "screens" ? screenChip : root.panel === "templates" ? templatesChip : root.panel === "snap" ? snapChip : root.panel === "settings" ? settingsChip : root.panel === "show" ? showChip : moreChip
        contentWidth: panels.width
        contentHeight: panels.implicitHeight

        barContent: Row {
            id: barRow

            x: Metrics.space8
            height: parent.height
            spacing: Metrics.space4

            // A press between two controls of the bar stays in the bar.
            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            BarChip {
                id: screenChip

                anchors.verticalCenter: parent.verticalCenter
                visible: !root.isTemplate
                text: "Screen of the editor"
                icons: ["screen"]
                label: panels.screen
                active: root.panel === "screens"
                onClicked: root.toggle("screens")
            }

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.editable
                name: "lock"
                size: Metrics.iconSmall
                color: Theme.muted
            }

            TextField {
                anchors.verticalCenter: parent.verticalCenter
                width: 170
                text: root.name
                readOnly: !root.editable
                placeholderText: root.isTemplate ? "Name of the template" : "Name of the layout"
                Accessible.name: placeholderText
                onTextEdited: {
                    root.name = text;
                    root.dirty = true;
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editable
                width: Metrics.lineWidth
                height: Metrics.space16
                color: Theme.line
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editable
                iconName: "plus"
                text: root.isTemplate ? "Add a column" : "Add a zone"
                // A template has at most 16 columns.
                enabled: !root.isTemplate || root.columns.length < 16
                opacity: enabled ? 1 : 0.4
                onClicked: root.act("add")
            }

            BarChip {
                id: templatesChip

                anchors.verticalCenter: parent.verticalCenter
                visible: root.mode === "layout"
                text: "Start from a set of zones"
                icons: ["zones"]
                active: root.panel === "templates"
                onClicked: root.toggle("templates")
            }

            BarChip {
                id: snapChip

                anchors.verticalCenter: parent.verticalCenter
                visible: root.mode === "layout"
                text: "Positions that a zone stops at"
                icons: ["magnet"]
                active: root.panel === "snap"
                onClicked: root.toggle("snap")
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editable
                width: Metrics.lineWidth
                height: Metrics.space16
                color: Theme.line
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editable
                enabled: root.dirty
                opacity: enabled ? 1 : 0.4
                iconName: "undo"
                text: "Undo"
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editable
                enabled: false
                opacity: enabled ? 1 : 0.4
                iconName: "redo"
                text: "Redo"
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Metrics.lineWidth
                height: Metrics.space16
                color: Theme.line
            }

            BarChip {
                id: settingsChip

                anchors.verticalCenter: parent.verticalCenter
                text: root.isTemplate ? "Settings of the template" : "Settings of the layout"
                icons: ["tune"]
                active: root.panel === "settings"
                onClicked: root.toggle("settings")
            }

            BarChip {
                id: showChip

                anchors.verticalCenter: parent.verticalCenter
                visible: !root.isTemplate
                text: "Places that show the layout"
                icons: ["eye"]
                active: root.panel === "show"
                onClicked: root.toggle("show")
            }

            BarChip {
                id: moreChip

                anchors.verticalCenter: parent.verticalCenter
                text: "More actions"
                icons: ["more"]
                active: root.panel === "more" || root.panel === "keys"
                onClicked: root.toggle("more")
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Metrics.lineWidth
                height: Metrics.space16
                color: Theme.line
            }

            Button {
                anchors.verticalCenter: parent.verticalCenter
                flat: true
                text: root.editable ? "Cancel" : "Close"
            }

            // The button has the accent color only when the layout has changes to save.
            Button {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.editable
                // A layout must have a name.
                enabled: root.dirty && root.name.trim() !== ""
                highlighted: enabled
                text: "Save"
            }
        }

        EditorPanels {
            id: panels

            panel: root.panel
            template: root.isTemplate
            saved: root.saved
            builtIn: root.builtIn
            widthMode: root.widthMode
            widths: root.widths
            Component.onCompleted: if (root.screens)
                screens = root.screens
            onOpened: panel => root.panel = panel
            onPicked: id => {
                if (id === "hide")
                    root.barHidden = true;
                root.panel = "";
            }
        }
    }

    // The bar is hidden. The handle at the edge of the screen brings it back.
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Metrics.space6
        visible: root.barHidden
        width: 56
        height: Metrics.space6
        radius: height / 2
        color: handleHover.hovered ? Theme.text : Theme.muted

        HoverHandler {
            id: handleHover

            margin: Metrics.space8
        }

        TapHandler {
            margin: Metrics.space8
            onTapped: root.barHidden = false
        }
    }

    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Metrics.space20
        active: root.toast !== ""

        sourceComponent: Toast {
            text: root.toast
            actionText: root.toastAction
            shown: true
            duration: 0
        }
    }

    // The question before the editor closes with changes.
    Loader {
        anchors.fill: parent
        active: root.confirm

        sourceComponent: Rectangle {
            radius: root.radius
            color: Theme.shade

            TapHandler {
                gesturePolicy: TapHandler.WithinBounds
            }

            DialogCard {
                anchors.centerIn: parent
                width: 420
                title: "Save the changes to " + root.name + "?"
                acceptText: "Save"
                extraText: "Discard"

                Text {
                    width: parent.width
                    visible: root.next !== ""
                    wrapMode: Text.WordWrap
                    text: "Then " + root.next + "."
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                    font.weight: Metrics.weightBody
                }
            }
        }
    }
}
