// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design
import Phosphor.Storybook

// The wallpaper picker of the shell, a panel of the shell body. It opens from the quick settings
// chip of the bar: from the Wallpaper tile of the quick settings, or from its own shortcut.
//
// The picker has two forms of one list. `view` is "ribbon" or "library". The ribbon is one row of
// pictures. Each picture is a slice, and the current picture is open to its full shape. The ribbon
// has the pictures that the user applied last, then the favorites. The library is a grid of all
// pictures, with the folders and the search. The same drawer changes size between the two.
//
// The desktop is the preview. A press on a picture, or an arrow key, shows the picture on the
// desktop and gives the shell its colors. That is `preview`. The shell saves nothing until the
// user applies it. "Apply" or Return saves the picture for the screens in `screen`. "Revert" or
// Escape shows the saved picture again. A picker that closes with a preview reverts it.
//
// `candidates` is the list of the pictures, as { path, name, source }: the shape of a wallpaper
// candidate of the shell. A sample also has what the picker shows of a picture. `screens` is the
// list of the screens, as ScreenMap takes it. `screen` is the name of the screen that gets the
// picture. With no name, each screen gets it. `assignments` maps the name of a screen to
// { path, fit }, as the appearance of the shell stores it. The entry with no name is for each
// screen that has no entry of its own.
//
// The colors of a preview come from matugen, and that takes time. `retint` is "waiting" until the
// colors are there: the shell keeps its colors, and a spinner is in the place of the new colors.
// `retint` is "failed" when matugen gives no colors. The user can apply the picture, and the
// message in `retintError` tells the cause. The message stays for a picture that has no colors.
//
// `ready` is the number of pictures whose thumbnails are ready. A value below 0 is all of them.
// `page` is "main" or "options". `fit`, `change`, `speed`, `colors` and `shuffle` are the
// options. `keys` shows the focus ring on the current picture, for a capture. `shown` is false
// while the drawer is closed. The pictures come up when it changes to true.
//
// The keys: the arrows move through the pictures, and text goes to the search field. Down in the
// ribbon opens the library. Return in the search field applies. Escape reverts a preview, and
// then closes the picker. Tab goes to the screens, the view, the options, the sources, "Add a
// folder", the favorite, "Revert" and "Apply". A button that has the focus takes Space.
FocusScope {
    id: root

    property var candidates: WallpaperSamples.library
    property var folders: WallpaperSamples.folders
    property var recent: WallpaperSamples.recent
    property var screens: WallpaperSamples.screens
    property string screen
    property var assignments: ({
            "": {
                "path": WallpaperSamples.path(12),
                "fit": "fill"
            }
        })
    property string preview
    property string current: _chosen
    property string view: "ribbon"
    property string source: "all"
    property string query
    property int ready: -1
    property string page: "main"
    readonly property string fit: _assignment.fit ?? "fill"
    // The state of the colors of a preview: "ready", "waiting" while matugen runs, or "failed".
    // `retintError` is the message of a failure.
    property string retint: "ready"
    property string retintError
    property string change: "fade"
    property string speed: "normal"
    property bool colors: true
    property string shuffle: "off"
    property bool keys: false
    property bool shown: true
    // A capture shows the end of each move. A story that plays a move sets this to true.
    property bool animated: !Session.capture
    property var favorites: candidates.filter(entry => entry.favorite).map(entry => entry.path)

    signal committed
    signal closeRequested
    signal folderRequested

    readonly property var _byPath: {
        const map = {};
        for (const entry of candidates)
            map[entry.path] = entry;
        return map;
    }
    readonly property var _assignment: (screen !== "" ? assignments[screen] : undefined) ?? assignments[""] ?? Object.values(assignments)[0] ?? ({})
    readonly property string _chosen: _assignment.path ?? ""
    readonly property bool pending: preview !== "" && preview !== _chosen
    readonly property bool _library: view === "library" || query.trim() !== ""
    readonly property bool _narrow: width < 600
    readonly property int _columns: _narrow ? 2 : 5
    readonly property real _inner: width - 2 * Metrics.pad
    readonly property var _entry: _byPath[current] ?? null
    readonly property bool _multi: screens.length > 1
    // The pictures of the ribbon: the picture of the screen, the last pictures, the favorites, then
    // the others. The ribbon keeps its sequence while the picker is open, so that a picture does
    // not move when the user applies it.
    property var _ribbon: []
    property bool _made: false
    readonly property var _list: {
        const text = query.trim().toLowerCase();
        return candidates.filter(entry => {
            if (text !== "" && !entry.name.toLowerCase().includes(text))
                return false;
            if (source === "favorites")
                return favorites.includes(entry.path);
            if (source === "recent")
                return recent.includes(entry.path);
            return source === "all" || entry.folder === source;
        }).map(entry => entry.path);
    }
    readonly property var _active: _library ? _list : _ribbon
    readonly property Item _page: page === "options" ? optionsPage : mainPage
    // The keyboard moved the current picture last, so the picture shows the focus ring.
    property bool _keyboard: false

    // The id of the picture that a screen shows now: the preview, or the picture that it has.
    function pictureOf(name: string): string {
        if (preview !== "" && (screen === "" || screen === name))
            return preview;
        return (assignments[name] ?? assignments[""] ?? ({})).path ?? "";
    }

    function pick(id: string) {
        current = id;
        preview = id === _chosen ? "" : id;
    }

    function apply() {
        if (!pending)
            return;
        const next = screen === "" ? {} : Object.assign({}, assignments);
        next[screen] = {
            "path": preview,
            "fit": fit
        };
        assignments = next;
        preview = "";
        committed();
    }

    // Saves the position of the picture for the screens in `screen`.
    function setFit(value: string) {
        const next = {};
        // With no screen name, each entry keeps its picture and gets the position.
        const names = screen === "" ? Object.keys(assignments) : [screen];
        for (const name in assignments)
            next[name] = assignments[name];
        for (const name of names.length > 0 ? names : [""])
            next[name] = Object.assign({}, assignments[name] ?? _assignment, {
                "fit": value
            });
        assignments = next;
    }

    function revert() {
        preview = "";
        current = _chosen;
    }

    function move(by: int) {
        const at = _active.indexOf(current);
        const next = at < 0 ? 0 : Math.max(0, Math.min(_active.length - 1, at + by));
        if (_active.length === 0)
            return;
        _keyboard = true;
        pick(_active[next]);
    }

    function toggleFavorite(id: string) {
        favorites = favorites.includes(id) ? favorites.filter(item => item !== id) : favorites.concat([id]);
    }

    function _order() {
        // The handlers below also run while the panel gets its first values.
        if (!_made)
            return;
        const lead = [_chosen, current].filter((id, index, list) => id !== "" && list.indexOf(id) === index);
        const first = lead.concat(recent.filter(id => !lead.includes(id))).filter(id => _byPath[id] !== undefined);
        const next = favorites.filter(id => _byPath[id] !== undefined && !first.includes(id));
        const front = first.concat(next);
        const rest = candidates.filter(entry => !front.includes(entry.path)).map(entry => entry.path);
        _ribbon = front.concat(rest).slice(0, 24);
    }

    // The picture with `path`, or null.
    function entryOf(path: string): var {
        return _byPath[path] ?? null;
    }

    function takeFocus() {
        search.forceActiveFocus();
    }

    // The current picture follows the screen that the user selects, when no preview shows.
    on_ChosenChanged: if (preview === "")
        current = _chosen
    // A picture from the library gets a place in the ribbon.
    on_LibraryChanged: if (!_library && !_ribbon.includes(current))
        _order()
    onCurrentChanged: if (!_library && !_ribbon.includes(current))
        _order()
    // A press on a control of the options page takes the focus from the search field.
    onPageChanged: if (page === "main" && activeFocus)
        Qt.callLater(search.forceActiveFocus)
    // The map of the pictures follows `candidates`. The ribbon reads the map after that.
    onCandidatesChanged: Qt.callLater(_order)
    onRecentChanged: _order()
    onShownChanged: if (shown)
        _order()
    Component.onCompleted: {
        _made = true;
        _order();
    }

    width: 920
    implicitHeight: _page.implicitHeight
    clip: true

    Keys.onPressed: event => {
        if (page !== "main") {
            // Escape on a detail page goes back to the first page.
            if (event.key === Qt.Key_Escape) {
                page = "main";
                event.accepted = true;
            }
            return;
        }
        if (event.key === Qt.Key_Left)
            move(-1);
        else if (event.key === Qt.Key_Right)
            move(1);
        else if (event.key === Qt.Key_Down && !_library)
            view = "library";
        else if (event.key === Qt.Key_Down)
            move(_columns);
        else if (event.key === Qt.Key_Up && _library && _active.indexOf(current) < _columns && query.trim() === "")
            view = "ribbon";
        else if (event.key === Qt.Key_Up)
            move(-_columns);
        else if (event.key === Qt.Key_Escape && pending)
            revert();
        else if (event.key === Qt.Key_Escape)
            closeRequested();
        else
            return;
        event.accepted = true;
    }

    // A mark on a picture: a favorite, or a video. Its plate has the surface color, so that the
    // icon is readable on each picture.
    component Mark: Rectangle {
        property alias iconName: glyph.name

        width: Metrics.iconSmall + Metrics.space4
        height: width
        radius: width / 2
        color: Theme.surface

        Icon {
            id: glyph

            anchors.centerIn: parent
            size: Metrics.iconSmall - Metrics.space4
            color: Theme.text
        }
    }

    // One picture that the user can press. The current picture is the cursor of the arrow keys. It
    // has the selected tint on its plate and rounder corners, and the focus ring when the keyboard
    // moved it, as LayoutCard.cursor has. The picture that the screen has now is on, and shows the
    // check in the accent.
    component PictureTile: T.AbstractButton {
        id: tile

        property var entry
        property bool isCurrent: false
        property bool chosen: false
        property bool loaded: true
        property bool busy: false
        property real shift: 0
        // False for a picture whose bottom edge is not in view. The software renderer draws an
        // icon that a clip hides.
        property bool marks: true
        property real _corner: isCurrent ? Metrics.radiusCard : Metrics.radiusControl

        focusPolicy: Qt.NoFocus
        hoverEnabled: true
        padding: 0
        topInset: -Metrics.space4
        bottomInset: -Metrics.space4
        leftInset: -Metrics.space4
        rightInset: -Metrics.space4
        scale: down ? Metrics.pressScale : 1

        Accessible.role: Accessible.ListItem
        Accessible.name: entry ? entry.name : ""
        Accessible.selected: isCurrent
        // A screen reader follows the cursor of the arrow keys, as the keys keep the focus in the
        // search field.
        Accessible.focused: isCurrent && (root.keys || root._keyboard)

        Behavior on scale {
            SnapSpring {
                epsilon: 0.002
            }
        }
        Behavior on _corner {
            enabled: root.animated

            FlowSpring {}
        }

        contentItem: Item {
            // The place of a picture whose thumbnail is not ready.
            Rectangle {
                anchors.fill: parent
                radius: tile._corner
                color: Theme.field
                visible: picture.opacity < 1

                Spinner {
                    anchors.centerIn: parent
                    visible: tile.busy
                    color: Theme.muted
                }
            }

            WallpaperPicture {
                id: picture

                anchors.fill: parent
                look: tile.entry ? tile.entry.look : null
                radius: tile._corner
                shift: tile.shift
                opacity: tile.loaded ? 1 : 0
                scale: tile.loaded ? 1 : Metrics.pressScale

                Behavior on opacity {
                    enabled: root.animated

                    Fade {}
                }
                Behavior on scale {
                    enabled: root.animated

                    SnapSpring {
                        epsilon: 0.002
                    }
                }
            }

            Row {
                x: Metrics.space6
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Metrics.space6
                spacing: Metrics.space4
                visible: tile.loaded && tile.marks

                Mark {
                    iconName: "star"
                    visible: tile.entry ? root.favorites.includes(tile.entry.path) : false
                }

                Mark {
                    iconName: "play"
                    visible: tile.entry ? tile.entry.video : false
                }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Metrics.space6
                width: Metrics.iconSmall + Metrics.space8
                height: width
                radius: width / 2
                color: Theme.surface
                scale: tile.chosen && tile.loaded ? 1 : 0
                visible: scale > 0

                Behavior on scale {
                    enabled: root.animated

                    SnapSpring {
                        epsilon: 0.002
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Metrics.iconSmall + Metrics.space4
                    height: width
                    radius: width / 2
                    color: Theme.accent

                    Icon {
                        anchors.centerIn: parent
                        name: "check"
                        size: Metrics.iconSmall - Metrics.space2
                        color: Theme.ink
                    }
                }
            }
        }

        // A picture under the pointer shows its edge in the accent, as a thumbnail does. The focus
        // ring stays outside that edge.
        background: Rectangle {
            radius: tile._corner + Metrics.space4
            color: tile.isCurrent ? Theme.selected : tile.hovered ? Theme.hover : "transparent"
            border.width: tile.hovered || tile.down ? Metrics.focusWidth : 0
            border.color: Theme.accent

            Behavior on color {
                Tint {}
            }

            Item {
                id: ringState

                readonly property bool visualFocus: tile.isCurrent && (root.keys || (root._keyboard && search.activeFocus))
            }

            FocusRing {
                target: ringState
                around: parent.radius
            }
        }
    }

    // The screens, each in its real position, with the picture that it shows. The user selects the
    // screen that gets the picture. The link gives each screen the same picture.
    component ScreenTargets: FocusScope {
        id: targets

        readonly property bool visualFocus: activeFocus && root._keyboard
        readonly property rect _bounds: {
            let left = Infinity, top = Infinity, right = -Infinity, bottom = -Infinity;
            for (const screen of root.screens) {
                left = Math.min(left, screen.x);
                top = Math.min(top, screen.y);
                right = Math.max(right, screen.x + screen.width);
                bottom = Math.max(bottom, screen.y + screen.height);
            }
            return Qt.rect(left, top, right - left, bottom - top);
        }
        readonly property real _scale: (height - 2 * Metrics.space4) / Math.max(1, _bounds.height)
        property Item _currentScreen: null

        function step(by: int) {
            const names = [""].concat(root.screens.map(screen => screen.name));
            const at = names.indexOf(root.screen);
            root.screen = names[(at + by + names.length) % names.length];
        }

        implicitWidth: link.width + Metrics.space4 + map.width
        implicitHeight: Metrics.fieldHeight
        activeFocusOnTab: true
        // A press does not give the group the focus. Only Tab does, so the ring shows.
        onActiveFocusChanged: if (activeFocus)
            root._keyboard = true

        Accessible.role: Accessible.Grouping
        Accessible.name: "Screen"

        Keys.onLeftPressed: {
            root._keyboard = true;
            step(-1);
        }
        Keys.onRightPressed: {
            root._keyboard = true;
            step(1);
        }

        FocusRing {
            target: targets
        }

        IconButton {
            id: link

            anchors.verticalCenter: parent.verticalCenter
            focusPolicy: Qt.NoFocus
            iconName: "link"
            text: "The same picture on each screen"
            color: root.screen === "" ? Theme.accent : hovered ? Theme.text : Theme.muted
            onClicked: root.screen = root.screen === "" ? root.screens[0].name : ""

            ToolTip.visible: hovered
            ToolTip.text: text
        }

        Item {
            id: map

            anchors.left: link.right
            anchors.leftMargin: Metrics.space4
            width: Math.ceil(targets._bounds.width * targets._scale) + root.screens.length * 2 * Metrics.space4
            height: parent.height

            StretchIndicator {
                anchors.fill: parent
                target: root.screen === "" ? map : targets._currentScreen
                color: Theme.selected
                radius: Metrics.radiusControl
            }

            Repeater {
                model: root.screens

                T.AbstractButton {
                    id: target

                    required property var modelData
                    required property int index
                    readonly property bool isCurrent: root.screen === modelData.name

                    x: Math.round((modelData.x - targets._bounds.x) * targets._scale) + index * 2 * Metrics.space4
                    width: Math.round(modelData.width * targets._scale) + 2 * Metrics.space4
                    height: map.height
                    focusPolicy: Qt.NoFocus
                    scale: down ? Metrics.pressScaleSmall : 1
                    onClicked: root.screen = modelData.name
                    onIsCurrentChanged: if (isCurrent)
                        targets._currentScreen = target
                    Component.onCompleted: if (isCurrent)
                        targets._currentScreen = target

                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: isCurrent

                    ToolTip.visible: hovered
                    ToolTip.text: modelData.name

                    Behavior on scale {
                        SnapSpring {
                            epsilon: 0.002
                        }
                    }

                    contentItem: Item {
                        WallpaperPicture {
                            x: Metrics.space4
                            y: Math.round(Metrics.space4 + (target.modelData.y - targets._bounds.y) * targets._scale)
                            width: parent.width - 2 * Metrics.space4
                            height: Math.round(target.modelData.height * targets._scale)
                            radius: Metrics.radiusInner
                            look: root._byPath[root.pictureOf(target.modelData.name)]?.look ?? null
                            change: root.animated ? "fade" : "none"
                        }
                    }
                }
            }
        }
    }

    // The spectrum that the shell takes from the current picture, and the two actions of a preview.
    component Actions: Row {
        spacing: Metrics.gapLoose

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space4
            visible: root.colors

            Accessible.role: Accessible.Graphic
            Accessible.name: "Colors from the picture"

            Spinner {
                anchors.verticalCenter: parent.verticalCenter
                size: Metrics.iconSmall
                visible: root.retint === "waiting"
                color: Theme.muted
            }

            Repeater {
                id: swatches

                // The four stops of the spectrum that the shell takes from the current picture. A
                // swatch stays while the colors are ready, so that its color fades on a revert or a
                // change of the scheme. Theme.dark gives the mode: in a scene it follows the palette
                // that the shell made for the mode of the scheme.
                readonly property var colors: root._entry ? WallpaperSamples.swatches(root._entry.look, Theme.dark) : []

                model: root.retint === "ready" ? colors.length : 0

                Rectangle {
                    required property int index

                    width: Metrics.iconSmall
                    height: width
                    radius: width / 2
                    color: swatches.colors[index] ?? "transparent"
                    border.width: Metrics.lineWidth
                    border.color: Theme.line

                    Behavior on color {
                        Tint {}
                    }
                }
            }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.gap
            opacity: root.pending ? 1 : 0
            visible: opacity > 0

            Behavior on opacity {
                enabled: root.animated

                Fade {}
            }

            Button {
                focusPolicy: Qt.TabFocus
                flat: true
                text: "Revert"
                onClicked: root.revert()
            }

            Button {
                focusPolicy: Qt.TabFocus
                highlighted: true
                text: "Apply"
                onClicked: root.apply()
            }
        }
    }

    component Page: PanelPage {
        width: root.width
        padding: Metrics.pad
        spacing: Metrics.gapLoose
    }

    Page {
        id: mainPage

        active: root.page === "main"
        deeper: false

        // The search, the screens and the two buttons of the picker.
        Item {
            width: root._inner
            height: Metrics.fieldHeight

            SearchField {
                id: search

                anchors.left: parent.left
                anchors.right: tools.left
                anchors.rightMargin: Metrics.gap
                enabled: root.candidates.length > 0
                text: root.query
                placeholderText: "Search"
                onTextChanged: root.query = text

                Accessible.name: "Search the pictures"

                Keys.onLeftPressed: event => {
                    if (text === "")
                        root.move(-1);
                    else
                        event.accepted = false;
                }
                Keys.onRightPressed: event => {
                    if (text === "")
                        root.move(1);
                    else
                        event.accepted = false;
                }
                Keys.onReturnPressed: root.apply()
                Keys.onEnterPressed: root.apply()
            }

            Row {
                id: tools

                anchors.right: parent.right
                height: parent.height
                spacing: Metrics.gap

                Loader {
                    anchors.verticalCenter: parent.verticalCenter
                    active: root._multi && !root._narrow

                    sourceComponent: ScreenTargets {}
                }

                IconButton {
                    focusPolicy: Qt.TabFocus
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: root.candidates.length > 0 && root.query.trim() === ""
                    opacity: enabled ? 1 : Theme.disabled
                    iconName: root._library ? "chevronUp" : "grid"
                    text: root._library ? "Ribbon" : "Library"
                    onClicked: root.view = root._library ? "ribbon" : "library"

                    ToolTip.visible: hovered
                    ToolTip.text: text
                }

                IconButton {
                    focusPolicy: Qt.TabFocus
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "tune"
                    text: "Options"
                    onClicked: root.page = "options"

                    ToolTip.visible: hovered
                    ToolTip.text: text
                }
            }
        }

        // A window that is not wide has the screens in a row of their own.
        Loader {
            active: root._multi && root._narrow
            visible: active

            sourceComponent: ScreenTargets {}
        }

        // The sources of the library: all pictures, the favorites, the last pictures and each
        // folder that the user added.
        Item {
            width: root._inner
            height: root._library && root.candidates.length > 0 ? Metrics.controlHeight : 0
            visible: height > 0
            clip: true

            Flickable {
                anchors.left: parent.left
                anchors.right: addFolder.left
                anchors.rightMargin: Metrics.gap
                height: parent.height
                contentWidth: sources.implicitWidth
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Segmented {
                    id: sources

                    label: "Source"
                    options: [
                        {
                            "value": "all",
                            "text": "All"
                        },
                        {
                            "value": "favorites",
                            "text": "Favorites"
                        },
                        {
                            "value": "recent",
                            "text": "Recent"
                        }
                    ].concat(root.folders.map(name => ({
                                "value": name,
                                "text": name
                            })))
                    value: root.source
                    onPicked: value => {
                        root.source = value;
                        sources.value = Qt.binding(() => root.source);
                    }
                }
            }

            IconButton {
                id: addFolder
                focusPolicy: Qt.TabFocus

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                iconName: "plus"
                text: "Add a folder"
                onClicked: root.folderRequested()

                ToolTip.visible: hovered
                ToolTip.text: text
            }
        }

        // The pictures: the ribbon or the library, in the same place.
        Item {
            id: body

            readonly property real sliceHeight: root._narrow ? 132 : 168
            readonly property real ribbonHeight: sliceHeight + 2 * Metrics.space4
            readonly property real cell: Math.floor((root._inner + Metrics.gapLoose - 2 * Metrics.space4) / root._columns)
            readonly property real cellHeight: Math.round((cell - Metrics.gapLoose) * 9 / 16) + Metrics.gapLoose
            readonly property real libraryHeight: Math.round(cellHeight * (3.45))
            // The room around a picture for its plate and for the focus ring outside the plate. The
            // ribbon and the grid reach into the padding of the panel by the width of the ring. Thus
            // a picture keeps its place, and the clip does not cut the ring.
            readonly property real edge: Metrics.space4 + Metrics.focusOffset

            width: root._inner
            height: root._library ? libraryHeight : ribbonHeight

            // The ribbon. The current slice is open to the shape of the screen. A slice that
            // opens uses the flow spring, and a slice that closes uses the trail spring. Thus the
            // ribbon becomes longer in the direction of the move, and then shorter.
            Flickable {
                id: ribbon

                readonly property real slice: root._narrow ? 56 : 88
                readonly property real wide: Math.round(body.sliceHeight * 16 / 9)
                readonly property int _at: root._ribbon.indexOf(root.current)
                // The position that puts the current slice in the center.
                readonly property real _wanted: {
                    const left = Math.max(0, _at) * (slice + Metrics.gap) + body.edge;
                    const most = Math.max(0, contentWidth - width);
                    return Math.max(0, Math.min(most, left + wide / 2 - width / 2));
                }

                x: -Metrics.focusOffset
                y: -Metrics.focusOffset
                width: parent.width + 2 * Metrics.focusOffset
                height: body.ribbonHeight + 2 * Metrics.focusOffset
                contentWidth: strip.width + 2 * body.edge
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                opacity: root._library || root.candidates.length === 0 ? 0 : 1
                visible: opacity > 0
                on_WantedChanged: if (!dragging && !flicking)
                    contentX = _wanted
                Component.onCompleted: contentX = _wanted

                Behavior on contentX {
                    enabled: root.animated && !ribbon.dragging && !ribbon.flicking

                    FlowSpring {}
                }
                Behavior on opacity {
                    enabled: root.animated

                    Fade {}
                }

                Row {
                    id: strip

                    x: body.edge
                    y: body.edge
                    spacing: Metrics.gap

                    Repeater {
                        model: root._ribbon

                        PictureTile {
                            id: slice

                            required property string modelData
                            required property int index
                            // A slice that is far from the current slice comes up later, because
                            // its spring is slower.
                            readonly property real away: Math.abs(index - Math.max(0, ribbon._at))
                            readonly property real omega: Motion.flowOmega / (1 + 0.25 * away)

                            entry: root._byPath[modelData] ?? null
                            isCurrent: modelData === root.current
                            chosen: modelData === root._chosen
                            loaded: root.ready < 0 || index < root.ready
                            busy: root.ready >= 0 && index >= root.ready && index < root.ready + 2
                            width: isCurrent ? ribbon.wide : hovered ? ribbon.slice + Metrics.space8 : ribbon.slice
                            height: body.sliceHeight
                            marks: x + strip.x >= ribbon.contentX && x + strip.x + Metrics.space24 <= ribbon.contentX + ribbon.width
                            // A picture moves less than its slice: the parallax of the ribbon.
                            shift: Motion.reduced ? 0 : (x + width / 2 + strip.x - ribbon.contentX - ribbon.width / 2) / (ribbon.width / 2)
                            opacity: root.shown ? 1 : 0
                            transform: Translate {
                                y: root.shown || Motion.reduced ? 0 : Metrics.space32

                                Behavior on y {
                                    enabled: root.animated

                                    SpringAnimation {
                                        spring: Motion.springFor(slice.omega, Motion.flowZeta)
                                        damping: Motion.dampingFor(slice.omega, Motion.flowZeta)
                                        epsilon: 0.01
                                    }
                                }
                            }
                            onClicked: {
                                root._keyboard = false;
                                root.pick(modelData);
                            }
                            onDoubleClicked: root.apply()

                            Behavior on width {
                                enabled: root.animated

                                SpringAnimation {
                                    spring: slice.isCurrent ? Motion.flowSpring : Motion.trailSpring
                                    damping: slice.isCurrent ? Motion.flowDamping : Motion.trailDamping
                                    epsilon: 0.01
                                }
                            }
                            Behavior on opacity {
                                enabled: root.animated

                                Fade {}
                            }
                        }
                    }
                }
            }

            // The library. After a change of the search or of the source, the pictures that do not
            // match fade. The other pictures move to their new places on a spring.
            GridView {
                id: grid

                function _sync() {
                    const want = root._list;
                    const keep = new Set(want);
                    let at = 0;
                    while (at < want.length) {
                        if (at < gridModel.count && gridModel.get(at).wid === want[at]) {
                            ++at;
                        } else if (at < gridModel.count && !keep.has(gridModel.get(at).wid)) {
                            gridModel.remove(at);
                        } else {
                            gridModel.insert(at, {
                                "wid": want[at]
                            });
                            ++at;
                        }
                    }
                    if (gridModel.count > want.length)
                        gridModel.remove(want.length, gridModel.count - want.length);
                }

                // Scrolls only as far as the row of the current picture needs.
                function _reveal() {
                    const top = Math.floor(Math.max(0, _at) / root._columns) * cellHeight - topMargin;
                    if (top < contentY)
                        contentY = top;
                    else if (top + cellHeight + topMargin > contentY + height)
                        contentY = top + cellHeight + topMargin - height;
                }

                readonly property int _at: root._list.indexOf(root.current)

                // The plate of a picture and its focus ring are larger than the picture, so the grid
                // has a margin for them. The grid ends in the padding of the panel, where its
                // scroll bar is.
                x: -Metrics.focusOffset
                y: -Metrics.focusOffset
                width: parent.width + Metrics.gapLoose - Metrics.space4 + Metrics.focusOffset
                height: body.libraryHeight + Metrics.focusOffset
                topMargin: body.edge
                leftMargin: body.edge
                cellWidth: body.cell
                cellHeight: body.cellHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                opacity: root._library && gridModel.count > 0 ? 1 : 0
                visible: opacity > 0
                currentIndex: -1
                highlightFollowsCurrentItem: false
                on_AtChanged: _reveal()
                // The library opens at its top, or at the row of the current picture.
                onVisibleChanged: if (visible) {
                    contentY = -topMargin;
                    _reveal();
                }
                Component.onCompleted: {
                    _sync();
                    _reveal();
                }

                model: ListModel {
                    id: gridModel
                }

                ScrollBar.vertical: ScrollBar {}

                Connections {
                    target: root

                    function on_ListChanged() {
                        grid._sync();
                    }
                }

                transform: Translate {
                    y: root._library || Motion.reduced ? 0 : Metrics.space24

                    Behavior on y {
                        enabled: root.animated

                        FlowSpring {}
                    }
                }

                Behavior on opacity {
                    enabled: root.animated

                    Fade {}
                }

                add: Transition {
                    enabled: root.animated

                    Fade {
                        property: "opacity"
                        from: 0
                        to: 1
                    }
                }
                remove: Transition {
                    enabled: root.animated

                    Fade {
                        property: "opacity"
                        to: 0
                    }
                }
                displaced: Transition {
                    enabled: root.animated

                    FlowSpring {
                        properties: "x,y"
                    }
                    Fade {
                        property: "opacity"
                        to: 1
                    }
                }

                delegate: Item {
                    id: cell

                    required property string wid
                    required property int index

                    width: grid.cellWidth
                    height: grid.cellHeight

                    PictureTile {
                        width: parent.width - Metrics.gapLoose
                        height: parent.height - Metrics.gapLoose
                        entry: root._byPath[cell.wid] ?? null
                        isCurrent: cell.wid === root.current
                        chosen: cell.wid === root._chosen
                        loaded: root.ready < 0 || cell.index < root.ready
                        marks: cell.y + cell.height - grid.contentY <= grid.height
                        busy: root.ready >= 0 && cell.index >= root.ready && cell.index < root.ready + 3
                        onClicked: {
                            root._keyboard = false;
                            root.pick(cell.wid);
                        }
                        onDoubleClicked: root.apply()
                    }
                }
            }

            // No picture: the library has no folder, the folder is empty, or no name matches.
            Loader {
                anchors.fill: parent
                active: root.candidates.length === 0 || (root._library && root._list.length === 0)

                sourceComponent: EmptyState {
                    iconName: root.query.trim() !== "" ? "search" : root.candidates.length === 0 ? "image" : "folder"
                    text: root.query.trim() !== "" ? "No match" : "No pictures"

                    Button {
                        focusPolicy: Qt.TabFocus
                        visible: root.candidates.length === 0
                        text: "Add a folder"
                        onClicked: root.folderRequested()
                    }
                }
            }
        }

        // matugen gave no colors for the preview.
        InlineMessage {
            width: root._inner
            visible: root.retint === "failed" && root.colors
            kind: "warning"
            text: root.retintError
        }

        // The current picture: its name and its size, and what a preview needs.
        Item {
            width: root._inner
            height: root._entry ? Metrics.fieldHeight + (root._narrow ? Metrics.gap + Metrics.fieldHeight : 0) : 0
            visible: height > 0

            IconButton {
                id: star
                focusPolicy: Qt.TabFocus

                readonly property bool on: root._entry ? root.favorites.includes(root._entry.path) : false

                y: (Metrics.fieldHeight - height) / 2
                iconName: "star"
                text: "Favorite"
                color: on ? Theme.accent : hovered ? Theme.text : Theme.muted
                onClicked: root.toggleFavorite(root._entry.path)

                Accessible.checkable: true
                Accessible.checked: on

                ToolTip.visible: hovered
                ToolTip.text: text
            }

            Text {
                id: nameLabel

                anchors.left: star.right
                anchors.leftMargin: Metrics.space4
                y: (Metrics.fieldHeight - height) / 2
                width: Math.min(implicitWidth, parent.width - star.width - sizeLabel.width - kind.width - (wideActions.active ? wideActions.width + Metrics.gapLoose : 0) - Metrics.space4 - 2 * Metrics.gap)
                text: root._entry ? root._entry.name : ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textRow
                font.weight: Metrics.weightStrong
            }

            Text {
                id: sizeLabel

                anchors.left: nameLabel.right
                anchors.leftMargin: Metrics.gap
                anchors.baseline: nameLabel.baseline
                text: root._entry ? root._entry.size : ""
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            Chip {
                id: kind

                anchors.left: sizeLabel.right
                anchors.leftMargin: visible ? Metrics.gap : 0
                y: (Metrics.fieldHeight - height) / 2
                width: visible ? implicitWidth : 0
                visible: root._entry ? root._entry.video : false
                iconName: "play"
                text: "Video"
            }

            Loader {
                id: wideActions

                anchors.right: parent.right
                height: Metrics.fieldHeight
                active: !root._narrow

                sourceComponent: Actions {}
            }

            Loader {
                anchors.right: parent.right
                y: Metrics.fieldHeight + Metrics.gap
                height: Metrics.fieldHeight
                active: root._narrow

                sourceComponent: Actions {}
            }
        }
    }

    Page {
        id: optionsPage

        active: root.page === "options"

        PanelHeader {
            width: root._inner
            text: "Options"
            onBack: root.page = "main"
        }

        Flow {
            width: root._inner
            spacing: Metrics.gapLoose

            SettingGroup {
                width: root._narrow ? root._inner : (root._inner - Metrics.gapLoose) / 2

                SettingRow {
                    text: "Position"

                    Segmented {
                        id: fitChoice

                        label: "Position"
                        options: [
                            {
                                "value": "fill",
                                "text": "Fill"
                            },
                            {
                                "value": "fit",
                                "text": "Fit"
                            },
                            {
                                "value": "stretch",
                                "text": "Stretch"
                            },
                            {
                                "value": "center",
                                "text": "Center"
                            }
                        ]
                        value: root.fit
                        onPicked: value => {
                            root.setFit(value);
                            fitChoice.value = Qt.binding(() => root.fit);
                        }
                    }
                }

                SettingRow {
                    text: "Colors from the picture"

                    Switch {
                        checked: root.colors
                        onToggled: root.colors = checked

                        Accessible.name: "Colors from the picture"
                    }
                }

                SettingRow {
                    text: "New picture"

                    Segmented {
                        id: shuffleChoice

                        label: "New picture"
                        options: [
                            {
                                "value": "off",
                                "text": "Never"
                            },
                            {
                                "value": "hour",
                                "text": "Each hour"
                            },
                            {
                                "value": "day",
                                "text": "Each day"
                            }
                        ]
                        value: root.shuffle
                        onPicked: value => {
                            root.shuffle = value;
                            shuffleChoice.value = Qt.binding(() => root.shuffle);
                        }
                    }
                }
            }

            SettingGroup {
                width: root._narrow ? root._inner : (root._inner - Metrics.gapLoose) / 2

                SettingRow {
                    text: "Change"

                    Segmented {
                        id: changeChoice

                        label: "Change"
                        options: [
                            {
                                "value": "none",
                                "text": "None"
                            },
                            {
                                "value": "fade",
                                "text": "Fade"
                            },
                            {
                                "value": "wipe",
                                "text": "Wipe"
                            },
                            {
                                "value": "slide",
                                "text": "Slide"
                            },
                            {
                                "value": "grow",
                                "text": "Grow"
                            }
                        ]
                        value: root.change
                        onPicked: value => {
                            root.change = value;
                            changeChoice.value = Qt.binding(() => root.change);
                        }
                    }
                }

                SettingRow {
                    text: "Speed"
                    // A fade has one length, and no change has no speed.
                    enabled: root.change !== "none" && root.change !== "fade"

                    Segmented {
                        id: speedChoice

                        label: "Speed"
                        opacity: enabled ? 1 : Theme.disabled
                        options: [
                            {
                                "value": "slow",
                                "text": "Slow"
                            },
                            {
                                "value": "normal",
                                "text": "Normal"
                            },
                            {
                                "value": "fast",
                                "text": "Fast"
                            }
                        ]
                        value: root.speed
                        onPicked: value => {
                            root.speed = value;
                            speedChoice.value = Qt.binding(() => root.speed);
                        }
                    }
                }
            }
        }
    }
}
