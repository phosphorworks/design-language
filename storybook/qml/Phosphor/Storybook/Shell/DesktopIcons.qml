// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Wallpaper

// The desktop: the wallpaper, the icons and their menus. The icons fill the columns from the top
// left. Put a bar and windows in the default slot: they are above the icons.
//
// The icons are one Tab stop. The arrow keys move the current icon, Shift with an arrow key selects
// more, and Space selects or clears the current icon. Return opens, F2 renames, Escape clears the
// selection, and the Menu key or Shift+F10 opens the menu. The pointer selects with a click, with
// Ctrl and a click, and with a frame.
//
// `drag` is { count, x, y, text }: files that the user holds above `dropOn`. An empty text shows only
// the stack, for a release that copies or moves nothing. `openMenu` shows a menu at the start:
// "desktop" or "icon", the menu of the selected icons. `openSubmenu` is the id of an entry, and its
// submenu then shows too.
FocusScope {
    id: root

    property var look: Theme.dark ? DesktopSamples.darkLook : DesktopSamples.lightLook
    property var entries: DesktopSamples.entries
    property var settings: DesktopSamples.settings
    property var selected: []
    property var cut: []
    property int current: -1
    property bool keys: false
    property string hot
    property string renaming
    property string _renameError
    // The ring before the menu took the focus.
    property bool _keysBeforeMenu: false
    // The window lost the focus, and not the icons in it.
    property bool _windowLeft: false
    property string dropOn
    // The state of the desktop folder: "missing", "denied" or "".
    property string problem
    property var drag: null
    property string openMenu
    property string openSubmenu
    property point menuAt: Qt.point(Metrics.space16, Metrics.space16)
    // The space around the icons.
    property real inset: Metrics.space16
    property real topInset: inset
    // The corners of the picture. A desktop that fills the screen has none.
    property real radius: 0
    // The selection frame, in the coordinates of the desktop.
    property rect frame: Qt.rect(0, 0, 0, 0)
    default property alias content: above.data

    // The names of the entries to open.
    signal opened(var names)
    signal folderRequested

    readonly property bool _available: settings.available && problem === ""
    readonly property var _shown: settings.show && _available ? entries.filter(entry => settings.trash || entry.kind !== "trash") : []
    readonly property var _picked: _shown.filter(entry => selected.includes(entry.name))
    readonly property var _menu: menuLoader.item

    function _set(name: string, value: var) {
        const next = Object.assign({}, settings);
        next[name] = value;
        settings = next;
    }

    function _move(by: int, extend: bool) {
        if (_shown.length === 0)
            return;
        keys = true;
        current = current < 0 ? 0 : Math.max(0, Math.min(_shown.length - 1, current + by));
        const name = _shown[current].name;
        selected = extend ? selected.concat(selected.includes(name) ? [] : [name]) : [name];
    }

    // Left and Right keep the row. A next column that is shorter gives its last icon.
    function _moveColumn(by: int, extend: bool) {
        const rows = grid.rows;
        const last = _shown.length - 1;
        const next = current + by * rows;
        if (current < 0 || (next >= 0 && next <= last))
            _move(by * rows, extend);
        else if (next > last && Math.floor(current / rows) < Math.floor(last / rows))
            _move(last - current, extend);
    }

    function _toggle(name: string) {
        selected = selected.includes(name) ? selected.filter(other => other !== name) : selected.concat([name]);
    }

    // Return, F2 and Ctrl+X use the current icon when the user selected none. The Menu key then opens the
    // menu of the desktop.
    function _pickCurrent() {
        if (_picked.length === 0 && keys && current >= 0)
            selected = [_shown[current].name];
    }

    // A key does only what the menu of the selected icons has.
    function _runKey(id: string) {
        _pickCurrent();
        if (_picked.length > 0 && DesktopSamples.menuFor(_picked).some(entry => entry.id === id && entry.enabled !== false))
            _run(id);
    }

    function _showMenu(x: real, y: real) {
        renaming = "";
        _keysBeforeMenu = keys;
        menuLoader.active = true;
        _menu.accessibleName = _picked.length > 1 ? "Selected icons" : _picked.length === 1 ? _picked[0].name : "Desktop";
        _menu.open(x, y, _picked.length > 0 ? DesktopSamples.menuFor(_picked) : DesktopSamples.desktop(Object.assign({}, settings, {
            "available": _available
        }), true, "Undo rename"));
    }

    function _keyMenu() {
        const names = _picked.map(entry => entry.name);
        const index = names.includes(_shown[current]?.name) ? current : _shown.findIndex(entry => names.includes(entry.name));
        const icon = index >= 0 ? icons.itemAt(index) : null;
        const at = icon ? icon.mapToItem(root, icon.width / 2, icon.height / 2) : Qt.point(inset, topInset);
        _showMenu(at.x, at.y);
    }

    function _run(id: string) {
        if (["small", "medium", "large"].includes(id))
            _set("size", id);
        else if (["name", "type", "size", "date"].includes(id))
            _set("sort", id);
        else if (["arrange", "align", "lock", "previews", "trash", "show", "reverse", "foldersFirst"].includes(id) && typeof settings[id] === "boolean" && _picked.length === 0)
            _set(id, !settings[id]);
        else if (id === "selectAll")
            selected = _shown.map(entry => entry.name);
        else if (id === "cut")
            cut = selected;
        else if (id === "open")
            opened(_picked.map(entry => entry.name));
        else if (id === "rename" && _picked.length === 1)
            renaming = _picked[0].name;
    }

    function _rename(from: string, to: string) {
        _renameError = to.trim() === "" ? "Type a name" : to.includes("/") ? "A name cannot contain /" : to !== from && entries.some(entry => entry.name === to) ? "The desktop has a file with this name" : "";
        if (_renameError !== "")
            return;
        if (to !== from) {
            entries = entries.map(entry => entry.name === from ? Object.assign({}, entry, {
                    "name": to
                }) : entry);
            selected = [to];
        }
        _focusIcons(true);
    }

    // Gives the focus to the icons, and ends a rename. The ring shows only when the user works with the
    // keys.
    function _focusIcons(byKeys: bool) {
        renaming = "";
        grid.forceActiveFocus();
        keys = byKeys;
    }

    // No icon, message, bar or window is at `at`. A handler of the wallpaper also gets the presses on the items
    // above it.
    function _empty(at: point): bool {
        return above.childAt(at.x, at.y) === null && !(plate.visible && plate.contains(plate.mapFromItem(root, at))) && !_shown.some((entry, index) => {
            const icon = icons.itemAt(index);
            return icon !== null && icon.contains(icon.mapFromItem(root, at));
        });
    }

    onRenamingChanged: _renameError = ""
    // The menu can hide the icons, and the current icon with them.
    on_ShownChanged: current = Math.min(current, _shown.length - 1)
    Component.onCompleted: {
        if (openMenu === "")
            return;
        _showMenu(menuAt.x, menuAt.y);
        const index = _menu.items.findIndex(entry => entry.id === openSubmenu);
        if (index >= 0)
            _menu.openSubmenu(index);
    }

    WallpaperPicture {
        anchors.fill: parent
        look: root.look
        radius: root.radius

        TapHandler {
            onTapped: eventPoint => {
                if (!root._empty(eventPoint.position))
                    return;
                root.selected = [];
                root._focusIcons(false);
            }
        }

        TapHandler {
            acceptedButtons: Qt.RightButton
            gesturePolicy: TapHandler.WithinBounds
            onTapped: eventPoint => {
                if (!root._empty(eventPoint.position))
                    return;
                root.selected = [];
                root.keys = false;
                root._showMenu(eventPoint.position.x, eventPoint.position.y);
            }
        }

        DragHandler {
            id: framer

            readonly property point from: centroid.pressPosition
            readonly property point to: centroid.position
            property bool drawing: false

            target: null
            onToChanged: {
                if (!drawing)
                    return;
                root.frame = Qt.rect(Math.min(from.x, to.x), Math.min(from.y, to.y), Math.abs(to.x - from.x), Math.abs(to.y - from.y));
                const area = root.frame;
                root.selected = root._shown.filter((entry, index) => {
                    const icon = icons.itemAt(index);
                    const at = icon.mapToItem(root, 0, 0);
                    return at.x < area.right && at.x + icon.width > area.left && at.y < area.bottom && at.y + icon.height > area.top;
                }).map(entry => entry.name);
            }
            onActiveChanged: {
                drawing = active && root._empty(from);
                if (drawing)
                    root._focusIcons(false);
                if (!active)
                    root.frame = Qt.rect(0, 0, 0, 0);
            }
        }
    }

    // The selection frame. It is below the icons, so that it does not change the color of a name.
    Rectangle {
        x: root.frame.x
        y: root.frame.y
        width: root.frame.width
        height: root.frame.height
        visible: width > 0 && height > 0
        radius: Metrics.radiusInner
        color: Theme.selected
        border.width: Metrics.lineWidth
        border.color: Theme.accent
    }

    Grid {
        id: grid

        x: root.inset
        y: root.topInset
        flow: Grid.TopToBottom
        rows: Math.max(1, Math.floor((root.height - root.topInset - root.inset + spacing) / (probe.implicitHeight + spacing)))
        spacing: Metrics.space4
        focus: true
        activeFocusOnTab: true

        Accessible.role: Accessible.List
        Accessible.name: "Desktop"

        // Tab gives the focus. The paths of the pointer hide the ring again. A window that comes back
        // keeps the ring as it was.
        onActiveFocusChanged: {
            if (!activeFocus) {
                root._windowLeft = !Window.active;
                if (!root._windowLeft)
                    root.keys = false;
                return;
            }
            if (root._windowLeft) {
                root._windowLeft = false;
                return;
            }
            root.keys = true;
            if (root.current < 0 && root._shown.length > 0)
                root.current = 0;
        }

        Keys.onPressed: event => {
            // The field of a rename has the keys.
            if (root.renaming !== "")
                return;
            const extend = (event.modifiers & Qt.ShiftModifier) !== 0;
            const steps = {
                [Qt.Key_Down]: 1,
                [Qt.Key_Up]: -1,
                [Qt.Key_Home]: -root._shown.length,
                [Qt.Key_End]: root._shown.length
            };
            if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && extend))
                root._keyMenu();
            else if (steps[event.key] !== undefined)
                root._move(steps[event.key], extend);
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_Left)
                root._moveColumn(event.key === Qt.Key_Right ? 1 : -1, extend);
            else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && (event.modifiers & ~Qt.KeypadModifier) === Qt.NoModifier)
                root._runKey("open");
            else if (event.key === Qt.Key_Space && root.current >= 0)
                root._toggle(root._shown[root.current].name);
            else if (event.key === Qt.Key_A && event.modifiers === Qt.ControlModifier)
                root._run("selectAll");
            else if (event.key === Qt.Key_X && event.modifiers === Qt.ControlModifier)
                root._runKey("cut");
            else if (event.key === Qt.Key_F2)
                root._runKey("rename");
            else if (event.key === Qt.Key_Escape)
                root.selected = [];
            else
                return;
            event.accepted = true;
        }

        Repeater {
            id: icons

            model: root._shown

            DesktopIcon {
                id: icon

                required property var modelData
                required property int index

                entry: modelData
                iconSize: root.settings.size
                previews: root.settings.previews
                selected: root.selected.includes(modelData.name)
                current: root.keys && index === root.current
                cut: root.cut.includes(modelData.name)
                renaming: root.renaming === modelData.name
                dropTarget: root.dropOn === modelData.name
                renameError: renaming ? root._renameError : ""
                onPressed: modifiers => {
                    root._focusIcons(false);
                    root.current = index;
                    if (modifiers & Qt.ControlModifier)
                        root._toggle(modelData.name);
                    else
                        root.selected = [modelData.name];
                }
                onOpened: {
                    root.selected = [modelData.name];
                    root._runKey("open");
                }
                onMenuRequested: position => {
                    if (!selected)
                        root.selected = [modelData.name];
                    root.current = index;
                    root.keys = false;
                    const at = icon.mapToItem(root, position);
                    root._showMenu(at.x, at.y);
                }
                onRenamed: name => root._rename(modelData.name, name)
                onRenameEdited: root._renameError = ""
                onRenameCanceled: root._focusIcons(true)
                // Tab or a different item took the focus.
                onRenameLeft: if (root.renaming === modelData.name)
                    root.renaming = ""

                Binding on hot {
                    when: root.hot === icon.modelData.name
                    value: true
                }
            }
        }
    }

    // The desktop folder has a problem. The message has a plate, as each part on the wallpaper.
    Rectangle {
        id: plate

        x: root.inset
        y: root.topInset
        width: Math.min(440, root.width - 2 * root.inset)
        height: message.implicitHeight
        visible: root.problem !== ""
        radius: Metrics.radiusCard
        color: Theme.shellSurface

        InlineMessage {
            id: message

            width: parent.width
            kind: "warning"
            text: root.problem === "missing" ? "The desktop folder does not exist." : "You do not have permission to read the desktop folder."

            PushButton {
                visible: root.problem === "missing"
                text: "Create the folder"
                onClicked: root.folderRequested()
            }
        }
    }

    // The size of one place of the grid.
    DesktopIcon {
        id: probe

        visible: false
        entry: DesktopSamples.entries[0]
        iconSize: root.settings.size
    }

    // The files that the user drags: a stack at the pointer, and what a release does.
    Item {
        x: root.drag?.x ?? 0
        y: root.drag?.y ?? 0
        visible: root.drag !== null

        Repeater {
            model: Math.min(3, root.drag?.count ?? 0)

            Rectangle {
                required property int index

                x: Metrics.space6 * index
                y: Metrics.space6 * index
                width: Metrics.space32
                height: width
                radius: Metrics.radiusInner
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Icon {
                    anchors.centerIn: parent
                    name: "file"
                    size: Metrics.iconSmall
                    color: Theme.muted
                }
            }
        }

        Rectangle {
            visible: dragText.text !== ""
            x: Metrics.space48 + Metrics.space4
            y: Metrics.space12
            width: dragText.implicitWidth + 2 * Metrics.space10
            height: Metrics.controlHeight
            radius: Metrics.radiusControl
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Text {
                id: dragText

                anchors.centerIn: parent
                text: root.drag?.text ?? ""
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightStrong
            }
        }
    }

    Item {
        id: above

        anchors.fill: parent
    }

    // The first right-click makes the menu. A menu that measures itself before the desktop has its
    // size reports a binding loop.
    Loader {
        id: menuLoader

        anchors.fill: parent
        active: false

        sourceComponent: ContextMenu {
            boundsMargin: Metrics.space8
            onTriggered: id => root._run(id)
            onClosed: root._focusIcons(root._keysBeforeMenu)
        }
    }
}
