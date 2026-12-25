// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design
import Phosphor.Storybook.Placement

// The stage: the desktop becomes smaller, and the workspaces are at its side.
//
// The windows in the middle are the live previews of the current workspace. A press selects a
// window, and the selected window has the accent edge. When the mode changes, the windows move to
// their new positions. In the scrolling mode the strip is wider than the screen. The user moves
// the strip, and the bar below the stage shows the part of the strip that the screen shows.
//
// The user moves a window with the pointer. A window over the picture of a workspace goes to that
// workspace: `moveTo` is that workspace, and its picture has the accent edge. In the snapping
// mode, a window over a zone goes to that zone: `zoneAt` is that zone. Holding Shift while
// dragging a window onto another window (`tabTarget`) adds the window as a tab.
//
// The context menu of a window moves it to a workspace or to a zone with no drag. The sample has fixed
// windows, so here only the entries of the zones move one. An empty zone is a
// quiet frame with its number, and a press on it puts the selected window there. `zones` tells the
// window of each zone.
//
// The workspaces of Phosphor are dynamic, so the strip at the side has no button that adds or
// removes one. Another compositor can have fixed workspaces: `fixedWorkspaces` shows the two
// buttons. A compositor can also give no list, and `workspaceList` is false then. A workspace shows
// its name only when the user gave it a name.
//
// A window with no place in the picture has a card below it. `loose` tells the windows in no zone. With
// placement off, each window has a card. The picture or its strip shows the other windows, so they have no
// card. Like the overview, the stage has no second list of the same windows.
//
// A window that wants attention has a red dot. When its dot is not in view, the bar below the stage has the
// dot at the place of the window. When the window is behind a tab, its tab has the dot. The dot is a mark of
// its own, and the bar and the tab keep their colors. Thus it also shows to a user who does not see the color.
//
// The windows have no buttons, because the shell cannot send these requests to each compositor.
//
// In the shell, Esc or a press on the ground closes the stage.
Item {
    id: root

    property int current: 0
    property int selected: 0 // the window that has the focus
    property string mode: "tiling" // snapping, tiling, scrolling, off
    // The workspace below the window that the user moves. A value below 0 is no workspace.
    property int moveTo: -1
    // The zone below the window that the user moves. A value below 0 is no zone.
    property int zoneAt: -1
    // Target window index for Shift-drop tabbing. A value below 0 disables the preview.
    property int tabTarget: -1
    // Window index rendered as a multi-tab group.
    property int tabbedIndex: -1
    // The window of each zone in the snapping mode, as its index. A value below 0 is an empty zone. An
    // empty list gives each window a zone.
    property var zones: []
    // The windows that want attention, as their indexes.
    property var attention: []
    // The window behind the first tab of the tab group wants attention.
    property bool tabAttention: false
    property bool fixedWorkspaces: false
    property bool workspaceList: true
    // The menu of the selected window is open at the start.
    property bool menuOpen: false
    // The workspace that gets a name from the user. A value below 0 is no workspace.
    property int renamingWorkspace: -1
    // The windows in no zone, as their indexes, when `zones` tells the windows of the zones.
    property var loose: []
    // The workspace below the pointer. A value below 0 is no workspace.
    property int pointerOn: -1
    property var workspaces: SamplePlacement.workspaces

    signal picked(int index)

    readonly property var _samples: Array.isArray(workspaces) && current >= 0 && current < workspaces.length && workspaces[current] ? workspaces[current].windows ?? [] : []
    // The zones tell the windows of one workspace, so another workspace has a zone for each window.
    readonly property bool _zoned: mode === "snapping" && zones.length > 0 && _samples.every((window, index) => zones.includes(index) || loose.includes(index))
    // The boxes of the zones.
    readonly property var _zones: _zoned ? SamplePlacement.arrange(zones.map(() => ({
                "icon": ""
            })), mode, false) : []
    readonly property var _windows: _zoned ? _samples.map((window, index) => Object.assign({}, _zones[zones.indexOf(index)] ?? _nowhere, {
            "icon": window.icon,
            "title": window.title
        })) : SamplePlacement.arrange(_samples, mode, false)
    readonly property var _nowhere: ({
            "x": 0,
            "y": 0,
            "w": 0,
            "h": 0
        })
    // The indexes of the windows with a card.
    readonly property var _carded: _windows.map((window, index) => index).filter(index => mode === "off" || _windows[index].w === 0)
    readonly property bool _cards: _carded.length > 0
    // The end of the strip, as a part of the screen.
    readonly property real _end: Math.max(1, ..._windows.map(box => box.x + box.w))
    // The windows that want attention in a strip. `from` and `to` are the edges of the part that has the dot.
    // That part is the corner of the window. It is the full window when the dot is on one of its tabs.
    readonly property var _marks: mode !== "scrolling" ? [] : [].concat(..._windows.map((window, index) => {
        const place = _place(window), end = place.x + place.width, marks = [];
        if (attention.includes(index))
            marks.push({
                "title": window.title,
                "from": end - Metrics.space12 - Metrics.space8,
                "to": end - Metrics.space12
            });
        if (index === tabbedIndex && tabAttention)
            marks.push({
                "title": "Notes.md",
                "from": place.x,
                "to": end
            });
        return marks;
    }))
    property bool _ready: false

    implicitWidth: 960
    implicitHeight: 560

    property bool _started: false

    function _place(box: var): rect {
        return PlacementSamples.frame([box.x, box.y, box.w, box.h], screen.width, screen.height, _end);
    }

    // Moves the selected window to a zone. The window there takes its place.
    function _fill(zone: int) {
        const from = _zoned ? zones : _windows.map((window, index) => index);
        const other = from[zone];
        zones = from.map((window, at) => at === zone ? selected : window === selected ? other : window);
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
            }
        ];
        if (workspaceList)
            entries.push({
                "id": "workspaces",
                "label": "Move to workspace",
                "submenu": workspaces.map((workspace, index) => ({
                            "id": "workspace" + index,
                            "label": workspace.name || "Workspace " + (index + 1),
                            "enabled": index !== current
                        }))
            });
        if (mode === "snapping")
            entries.push({
                "id": "zones",
                "label": "Place in zone",
                "submenu": (_zoned ? zones : _windows).map((window, index) => ({
                            "id": "zone" + index,
                            "label": "Zone " + (index + 1),
                            "enabled": _zoned ? window !== selected : index !== selected
                        }))
            });
        menu.accessibleName = window.title;
        menu.open(position.x, position.y, entries);
    }

    // Shows the selected window when it is outside the screen.
    function _reveal() {
        if (mode !== "scrolling" || selected < 0 || selected >= _windows.length)
            return;
        const place = _place(_windows[selected]);
        if (place.x - Metrics.space4 >= strip.contentX && place.x + place.width + Metrics.space4 <= strip.contentX + screen.width)
            return;
        // The window has the same space to the edge of the screen as a window at the end of the strip.
        const left = place.x - Metrics.space8, right = place.x + place.width + Metrics.space8;
        if (left < strip.contentX)
            strip.contentX = left;
        else if (right > strip.contentX + screen.width)
            strip.contentX = right - screen.width;
    }

    Component.onCompleted: {
        _started = true;
        _reveal();
        Qt.callLater(() => {
            root._ready = !Session.capture;
            const place = root._windows[root.selected];
            if (root.menuOpen && place)
                root._openMenu(screen.mapToItem(root, (place.x + place.w / 2) * screen.width, (place.y + place.h * 0.3) * screen.height));
        });
    }
    // A different workspace starts with its first window. The values that the owner sets at the
    // start stay.
    onCurrentChanged: if (_started)
        selected = 0
    onSelectedChanged: _reveal()
    onModeChanged: _reveal()

    Rectangle {
        anchors.fill: parent
        color: Theme.desktop
    }

    Column {
        id: side

        x: Metrics.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        visible: root.workspaceList
        spacing: Metrics.gap

        Repeater {
            id: spaces

            model: root.workspaces

            Column {
                id: wsItem

                required property var modelData
                required property int index
                readonly property bool isCurrent: index === root.current
                readonly property bool isRenaming: index === root.renamingWorkspace
                readonly property string workspaceName: modelData.name ?? ""

                width: 140
                spacing: Metrics.space4

                Item {
                    width: parent.width
                    height: 82

                    T.AbstractButton {
                        id: space

                        anchors.fill: parent
                        scale: down ? Metrics.pressScale : 1
                        onClicked: root.picked(wsItem.index)

                        Accessible.name: wsItem.workspaceName !== "" ? wsItem.workspaceName : "Workspace " + (wsItem.index + 1)

                        Behavior on scale {
                            enabled: !Session.capture

                            SnapSpring {
                                epsilon: 0.002
                            }
                        }

                        contentItem: LayoutPreview {
                            windows: {
                                if (wsItem.isCurrent && root.mode === "off")
                                    return [];
                                if (wsItem.isCurrent && root._zoned)
                                    return SamplePlacement.focusAt(root._windows, root.selected).filter(window => window.w > 0);
                                return SamplePlacement.arrange(SamplePlacement.focusAt(wsItem.modelData.windows, wsItem.isCurrent ? root.selected : -1), wsItem.isCurrent ? root.mode : "tiling");
                            }
                        }

                        background: Rectangle {
                            radius: Metrics.radiusCard
                            color: wsItem.isCurrent ? Theme.selected : space.hovered || wsItem.index === root.pointerOn ? Theme.hover : Theme.card
                            border.width: wsItem.index === root.moveTo ? Metrics.focusWidth : 0
                            border.color: Theme.accent

                            Behavior on color {
                                Tint {}
                            }

                            FocusRing {
                                target: space
                                around: parent.radius
                            }
                        }

                        padding: Metrics.space6
                    }

                    T.AbstractButton {
                        id: remove

                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: Metrics.space4
                        width: Metrics.targetMin
                        height: Metrics.targetMin
                        visible: root.fixedWorkspaces
                        // The button covers a window of the picture, so it shows only for the pointer and the keyboard.
                        // The shell also shows it after a touch. A screen reader does not find an item with no
                        // opacity, so only the parts of the button have it.
                        readonly property real _shown: space.hovered || remove.hovered || space.visualFocus || remove.visualFocus || wsItem.index === root.pointerOn ? 1 : 0

                        Accessible.name: "Remove " + space.Accessible.name

                        contentItem: Item {
                            opacity: remove._shown

                            Icon {
                                anchors.centerIn: parent
                                name: "close"
                                size: Metrics.space12
                                color: remove.hovered || remove.down ? Theme.danger : Theme.muted
                            }
                        }
                        background: Rectangle {
                            opacity: remove._shown
                            radius: Metrics.radiusControl
                            color: remove.hovered || remove.down ? Qt.tint(Theme.surface, Theme.tint(Theme.danger, 0.22)) : Theme.surface

                            Behavior on color {
                                Tint {}
                            }

                            FocusRing {
                                target: remove
                                around: parent.radius
                            }
                        }
                    }
                }

                Text {
                    visible: wsItem.workspaceName !== "" && !wsItem.isRenaming
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: wsItem.workspaceName
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: wsItem.isCurrent ? Theme.text : Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: wsItem.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                }

                TextField {
                    visible: wsItem.isRenaming
                    width: parent.width
                    implicitHeight: Metrics.controlHeight
                    text: wsItem.workspaceName
                    font.pixelSize: Metrics.textCaption

                    Accessible.name: "Workspace name"
                }
            }
        }

        T.AbstractButton {
            id: addWorkspace

            visible: root.fixedWorkspaces
            width: 140
            height: Metrics.fieldHeight
            scale: down ? Metrics.pressScale : 1

            Accessible.name: "New workspace"

            background: Rectangle {
                radius: Metrics.radiusCard
                color: addWorkspace.hovered ? Theme.hover : Theme.card

                Behavior on color {
                    Tint {}
                }

                FocusRing {
                    target: addWorkspace
                    around: parent.radius
                }
            }
            contentItem: Item {
                Row {
                    anchors.centerIn: parent
                    spacing: Metrics.space6

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "plus"
                        size: Metrics.iconSmall
                        color: Theme.muted
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "New workspace"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }
    }

    // The desktop of the current workspace, smaller.
    Item {
        id: screen

        readonly property real _reservedBottom: footer.height + Metrics.gapSection + (root._cards ? Metrics.space48 + Metrics.gap : 0)

        x: (root.workspaceList ? side.x + side.width : 0) + Metrics.pageMargin
        width: root.width - x - Metrics.pageMargin
        height: Math.min(root.height - 2 * Metrics.pageMargin - _reservedBottom, width * 10 / 16)
        y: (root.height - height - _reservedBottom) / 2

        Flickable {
            id: strip

            anchors.fill: parent
            contentWidth: root._end * screen.width
            contentHeight: height
            interactive: contentWidth > width + 1
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Behavior on contentX {
                enabled: root._ready && !strip.dragging && !strip.flicking

                FlowSpring {}
            }

            // The empty zones. The number tells the zone, and a press puts the selected window there.
            Repeater {
                model: root._zones

                T.AbstractButton {
                    id: emptyZone

                    required property var modelData
                    required property int index
                    readonly property rect place: root._place(modelData)

                    visible: root.zones[index] < 0
                    x: place.x
                    y: place.y
                    width: place.width
                    height: place.height
                    onClicked: root._fill(index)

                    Accessible.name: "Zone " + (index + 1) + ", empty"
                    Accessible.description: "Puts the selected window here"

                    background: ZoneFrame {
                        radius: Metrics.radiusControl
                        label: emptyZone.index + 1

                        Rectangle {
                            anchors.fill: parent
                            radius: parent.radius
                            color: emptyZone.hovered ? Theme.hover : "transparent"

                            Behavior on color {
                                Tint {}
                            }
                        }
                    }
                }
            }

            Repeater {
                id: frames

                model: root.mode === "off" ? [] : root._windows

                WindowFrame {
                    id: frame

                    required property var modelData
                    required property int index
                    readonly property bool isTabbed: index === root.tabbedIndex
                    readonly property rect place: root._place(modelData)

                    x: place.x
                    y: place.y
                    width: place.width
                    height: place.height
                    icon: modelData.icon
                    // An icon outside of the strip keeps its place and does not draw. Some renderers do not clip it.
                    art: x + Metrics.padCard + Metrics.iconSmall > strip.contentX ? null : noIcon
                    title: modelData.title
                    focused: index === root.selected
                    // The window that the user moves is small and dim, so the target shows.
                    readonly property bool moving: index === root.selected && (root.moveTo >= 0 || root.zoneAt >= 0 || root.tabTarget >= 0)
                    opacity: moving ? 0.55 : 1
                    scale: moving ? 0.86 : 1
                    buttons: false
                    // The windows outside of the screen. Some renderers draw their icons there.
                    visible: modelData.w > 0 && x + width > strip.contentX && x < strip.contentX + strip.width

                    Behavior on x {
                        enabled: root._ready

                        FlowSpring {}
                    }
                    Behavior on y {
                        enabled: root._ready

                        FlowSpring {}
                    }
                    Behavior on width {
                        enabled: root._ready

                        FlowSpring {}
                    }
                    Behavior on height {
                        enabled: root._ready

                        FlowSpring {}
                    }

                    // On the frame and not in its content, so it is in the title bar.
                    Badge {
                        parent: frame
                        z: 1
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Metrics.space12
                        visible: root.attention.includes(frame.index)
                    }

                    // Tab bar inside a tabbed window group.
                    Rectangle {
                        id: tabBar

                        visible: frame.isTabbed
                        width: parent.width
                        height: 26
                        color: Theme.sidebar

                        Row {
                            x: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Chip {
                                anchors.verticalCenter: parent.verticalCenter
                                text: frame.modelData.title
                                tone: "accent"
                            }

                            Chip {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Notes.md"

                                Accessible.description: root.tabAttention ? "Needs attention" : ""

                                // At the corner, as on an app in the dock.
                                Badge {
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: -Metrics.space2
                                    visible: root.tabAttention
                                }
                            }
                        }
                    }

                    // Live-style miniature preview content inside the window frame.
                    Item {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: tabBar.visible ? tabBar.bottom : parent.top
                        anchors.bottom: parent.bottom
                        anchors.margins: Metrics.space10

                        // Sidebar block for editor/files/browser previews.
                        Rectangle {
                            id: miniNav

                            visible: frame.modelData.icon === "edit" || frame.modelData.icon === "folder" || frame.modelData.icon === "chat"
                            width: Math.min(72, parent.width * 0.24)
                            height: parent.height
                            radius: Metrics.radiusInner
                            color: Theme.sidebar

                            Column {
                                anchors.fill: parent
                                anchors.margins: Metrics.space6
                                spacing: Metrics.space6

                                Repeater {
                                    model: 4

                                    Rectangle {
                                        required property int index

                                        width: parent.width * (index === 0 ? 0.9 : 0.72)
                                        height: Metrics.space6
                                        radius: Metrics.space2
                                        color: index === 0 ? Theme.accent : Theme.track
                                        opacity: index === 0 ? 0.7 : 0.85
                                    }
                                }
                            }
                        }

                        // Main body lines simulating live content.
                        Column {
                            anchors.left: miniNav.visible ? miniNav.right : parent.left
                            anchors.leftMargin: miniNav.visible ? Metrics.space8 : 0
                            anchors.right: parent.right
                            anchors.top: parent.top
                            spacing: Metrics.space6

                            Rectangle {
                                width: parent.width * 0.52
                                height: Metrics.space8
                                radius: Metrics.markerWidth
                                color: Theme.track
                            }

                            Repeater {
                                model: [0.88, 0.74, 0.94, 0.62, 0.8]

                                Rectangle {
                                    required property real modelData

                                    width: parent.width * modelData
                                    height: Metrics.space6
                                    radius: Metrics.space2
                                    color: Theme.card
                                }
                            }
                        }
                    }

                    TapHandler {
                        onTapped: root.selected = frame.index
                    }
                    TapHandler {
                        acceptedButtons: Qt.RightButton
                        onTapped: point => {
                            root.selected = frame.index;
                            root._openMenu(root.mapFromItem(null, point.scenePosition));
                        }
                    }
                }
            }

            // The window that takes a tab. The mark is on the frame below its title bar, so the two edges are one.
            Rectangle {
                readonly property Item frame: root.tabTarget >= 0 && root.tabTarget < frames.count ? frames.itemAt(root.tabTarget) : null

                visible: frame !== null
                x: frame?.x ?? 0
                y: frame ? frame.y + frame.border.width + frame.titleHeight : 0
                width: frame?.width ?? 0
                height: frame ? frame.y + frame.height - y : 0
                bottomLeftRadius: frame?.radius ?? 0
                bottomRightRadius: bottomLeftRadius
                color: Theme.tint(Theme.accent, 0.16)
                border.width: Metrics.focusWidth
                border.color: Theme.accent

                Chip {
                    anchors.centerIn: parent
                    iconName: "tabs"
                    text: "Add as tab"
                    tone: "accent"
                }
            }

            // Floating Shift-drop drag pill near the tab target window.
            Rectangle {
                visible: root.tabTarget >= 0 && root.selected >= 0 && root.selected < root._windows.length && root.tabTarget < root._windows.length
                x: visible ? Math.min(screen.width - width - Metrics.space8, Math.max(Metrics.space8, root._windows[root.tabTarget].x * screen.width + Metrics.space16)) : 0
                y: visible ? root._windows[root.tabTarget].y * screen.height + Metrics.space16 : 0
                width: dragPillRow.implicitWidth + 2 * Metrics.space12
                height: Metrics.controlHeight
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: Metrics.focusWidth
                border.color: Theme.accent

                Row {
                    id: dragPillRow

                    anchors.centerIn: parent
                    spacing: Metrics.space6

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "tabs"
                        size: Metrics.iconSmall
                        color: Theme.accent
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.selected >= 0 && root.selected < root._windows.length ? "Add " + root._windows[root.selected].title + " as tab" : "Add as tab"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightStrong
                    }
                }
            }

            // The zones of the layout, while the user moves a window in the snapping mode.
            Repeater {
                model: root.zoneAt >= 0 ? root._windows : []

                ZoneFrame {
                    required property var modelData
                    required property int index
                    readonly property rect place: root._place(modelData)

                    x: place.x
                    y: place.y
                    width: place.width
                    height: place.height
                    // The zone covers a window, so it has the corners of the window.
                    radius: Metrics.radiusSurface
                    label: index + 1
                    active: index === root.zoneAt
                }
            }
        }
    }

    Component {
        id: noIcon

        Item {}
    }

    // The window that the user moves, below the pointer.
    Rectangle {
        id: dragCard

        readonly property var moved: root._windows[root.selected]
        readonly property point pointer: root.moveTo >= 0 ? Qt.point(side.x + side.width / 2, side.y + (spaces.itemAt(root.moveTo)?.y ?? 0) + 41) : zoneOf(root.zoneAt)

        function zoneOf(index: int): point {
            const zone = root._windows[index];
            return zone ? Qt.point(screen.x + (zone.x + zone.w / 2) * screen.width, screen.y + (zone.y + zone.h / 2) * screen.height) : Qt.point(0, 0);
        }

        visible: moved !== undefined && (root.moveTo >= 0 || root.zoneAt >= 0)
        x: pointer.x - width / 2
        y: pointer.y + Metrics.space12
        width: dragCardRow.implicitWidth + 2 * Metrics.gapLoose
        height: dragCardRow.implicitHeight + 2 * Metrics.gap
        radius: Metrics.radiusControl
        color: Theme.surface
        border.width: Metrics.lineWidth
        border.color: Theme.accent

        Row {
            id: dragCardRow

            anchors.centerIn: parent
            spacing: Metrics.space6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: dragCard.moved?.icon ?? ""
                size: Metrics.iconSmall
                color: Theme.text
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: dragCard.moved?.title ?? ""
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }
        }
    }

    EmptyState {
        anchors.centerIn: screen
        visible: root.mode === "off"
        iconName: "window"
        text: "Placement off"
    }

    // The cards of the windows with no place in the picture: the app, and the title below it.
    ListView {
        id: mapCardStrip
        objectName: "cards"

        readonly property real _cardWidth: Math.max(0, Math.min(220, (screen.width - 2 * Metrics.gap) / 3))

        visible: root._cards
        anchors.horizontalCenter: screen.horizontalCenter
        // Each cell has space for the focus ring around its card, also at the edge of the list after a scroll.
        y: screen.y + screen.height + Metrics.gap - Metrics.focusOffset
        spacing: Metrics.gap - 2 * Metrics.focusOffset
        width: Math.min(screen.width, count * (_cardWidth + Metrics.gap) - Metrics.gap) + 2 * Metrics.focusOffset
        height: Metrics.space48 + 2 * Metrics.focusOffset
        orientation: ListView.Horizontal
        interactive: contentWidth > width + 1
        clip: interactive
        boundsBehavior: Flickable.StopAtBounds
        // The list keeps all cards. Tab and Shift+Tab go only to a card that exists.
        cacheBuffer: Math.ceil(count * (_cardWidth + Metrics.gap))
        model: root._carded

        delegate: T.AbstractButton {
            id: mapCard

            required property int modelData
            required property int index
            readonly property var window: root._windows[modelData]
            readonly property string app: root._samples[modelData]?.app ?? window.title
            readonly property bool isSelected: modelData === root.selected

            width: mapCardStrip._cardWidth + 2 * Metrics.focusOffset
            height: mapCardStrip.height
            topInset: Metrics.focusOffset
            bottomInset: Metrics.focusOffset
            leftInset: Metrics.focusOffset
            rightInset: Metrics.focusOffset
            leftPadding: Metrics.focusOffset
            rightPadding: Metrics.focusOffset
            onActiveFocusChanged: if (activeFocus)
                mapCardStrip.positionViewAtIndex(index, ListView.Contain)
            onClicked: root.selected = modelData

            Accessible.name: window.title
            Accessible.description: cardBadge.visible ? app + ", needs attention" : app
            Accessible.selected: isSelected

            background: Rectangle {
                radius: Metrics.radiusControl
                color: mapCard.isSelected ? Theme.card : Theme.surface
                border.width: mapCard.isSelected ? Metrics.focusWidth : Metrics.lineWidth
                border.color: mapCard.isSelected ? Theme.accent : Theme.line

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: mapCard.enabled && mapCard.hovered ? Theme.hover : "transparent"

                    Behavior on color {
                        Tint {}
                    }
                }

                FocusRing {
                    target: mapCard
                    around: parent.radius
                }
            }

            contentItem: Item {
                Badge {
                    id: cardBadge

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.attention.includes(mapCard.modelData)
                }

                Icon {
                    id: cardIcon

                    x: Metrics.space10
                    anchors.verticalCenter: parent.verticalCenter
                    name: mapCard.window.icon
                    size: Metrics.iconSize
                    color: Theme.muted
                }

                Column {
                    anchors.left: cardIcon.right
                    anchors.leftMargin: Metrics.space8
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space10 + (cardBadge.visible ? cardBadge.width + Metrics.space8 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.lineWidth

                    Text {
                        width: parent.width
                        text: mapCard.app
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        text: mapCard.window.title
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }
    }

    Column {
        id: footer

        anchors.horizontalCenter: screen.horizontalCenter
        y: (root._cards ? mapCardStrip.y + mapCardStrip.height - Metrics.focusOffset : screen.y + screen.height) + Metrics.gapSection
        spacing: Metrics.gapLoose

        // The part of the strip that the screen shows.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200
            height: 4
            radius: 2
            color: Theme.track
            opacity: strip.interactive ? 1 : 0

            Behavior on opacity {
                Fade {}
            }

            Rectangle {
                x: parent.width * strip.contentX / Math.max(1, strip.contentWidth)
                width: parent.width * strip.width / Math.max(1, strip.contentWidth)
                height: parent.height
                radius: 2
                color: Theme.accent
            }

            Repeater {
                model: root._marks

                // The dot is higher than the bar, and a space around it cuts the bar.
                Rectangle {
                    id: mark

                    required property var modelData

                    readonly property bool before: modelData.from < strip.contentX
                    readonly property real at: before ? modelData.from : modelData.to

                    objectName: "attention"
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.max(0, Math.min(parent.width - dot.width, parent.width * at / Math.max(1, strip.contentWidth) - dot.width / 2)) - Metrics.space2
                    width: dot.width + 2 * Metrics.space2
                    height: width
                    radius: width / 2
                    color: Theme.desktop
                    visible: before || modelData.to > strip.contentX + strip.width

                    Accessible.role: Accessible.Indicator
                    Accessible.name: modelData.title + " needs attention"

                    Badge {
                        id: dot

                        anchors.centerIn: parent
                    }
                }
            }
        }

        Segmented {
            anchors.horizontalCenter: parent.horizontalCenter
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
}
