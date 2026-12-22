// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// One screen with the wallpaper picker: the wallpaper, two windows, the bar and the picker in its
// drawer. The desktop is the preview of the picker. A picture that the user selects shows on the
// desktop with the change of the options, and the shell takes its colors.
//
// `demo` plays one move of the picker, for a story about motion: "open", "selection", "library",
// "preview", "failure", "apply", "loading" or "filter". The move starts a short time after the
// scene loads, and "Replay" plays it again. With no demo, the scene is the picker to use. "Motion"
// sets the reduced motion of the system for the scene, and `reduced` starts the scene with it.
//
// The shell of the scene owns Theme.palette (PaletteOwner) from its start. It publishes the
// appearance of the desktop and does not follow it, so Theme.followDesktop is false while it owns
// the palette. The palette has no "dark" key: the scheme of the storybook gives the mode, and the
// toolbar keeps its scheme choice. Theme.backdropLuminance is the mean luminance of the picture on
// the desktop. Theme.backdropLuminanceLow and Theme.backdropLuminanceHigh are the luminance of its
// darkest and its lightest parts. The glass of the shell then opens toward the picture as far as
// its text keeps its contrast, as the shell does.
Item {
    id: scene

    property bool fill: true
    property string demo
    property bool open: demo !== "open"
    // The scene starts with reduced motion.
    property bool reduced: false
    // False for a computer that has no matugen: a preview gets no colors.
    property bool matugen: true
    property alias panel: picker
    readonly property string screenName: "DP-1"
    // The colors that the shell has now, and the colors that it changes to.
    property var _from: ({})
    property var _to: ({})
    property real _mix: 1
    // The palette that the shell gives Theme while it owns the palette.
    property var _palette: ({})
    // The mode of the scheme of the storybook, for the roles of a picture.
    readonly property bool _light: PaletteOwner.light(Theme.scheme)
    // The picture that the screen shows, and the picture whose colors the shell has.
    readonly property string _path: picker.pictureOf(screenName)
    // The look of the picture on the desktop, for the luminance behind the glass.
    readonly property var _look: picker.entryOf(_path)?.look ?? null
    // The mean, the low and the high luminance of that picture.
    readonly property var _backdrop: WallpaperSamples.backdrop(_look)
    property string _tinted
    // The saved picture that the shell got colors for. A revert to it needs no run of matugen.
    property string _saved
    // The picture that the appearance stores for the screen of the scene.
    readonly property string _stored: (picker.assignments[screenName] ?? picker.assignments[""] ?? ({})).path ?? ""

    // The roles that the shell gives for a picture, in the scheme of the storybook.
    function _rolesOf(path: string): var {
        const entry = picker.entryOf(path);
        return picker.colors && entry ? WallpaperSamples.roles(entry.look, !_light) : ({});
    }

    function _blend(a: color, b: color, part: real): color {
        return Qt.rgba(a.r + (b.r - a.r) * part, a.g + (b.g - a.g) * part, a.b + (b.b - a.b) * part, a.a + (b.a - a.a) * part);
    }

    // The palette during a change of colors. A color changes with a fade, and so does a role.
    function _show() {
        const names = Object.keys(_to);
        if (_mix >= 1) {
            _palette = _to;
            return;
        }
        const palette = {};
        for (const name of names)
            palette[name] = _blend(_from[name] ?? _to[name], _to[name], _mix);
        _palette = palette;
    }

    function _reset() {
        steps.stop();
        steps.at = 0;
        Motion.reduced = reduced;
        picker.page = "main";
        picker.query = "";
        picker.source = "all";
        // The demo starts again with the first picture and its colors.
        _saved = WallpaperSamples.path(12);
        picker.assignments = ({
                "": {
                    "path": WallpaperSamples.path(12),
                    "fit": "fill"
                }
            });
        picker.preview = demo === "apply" ? WallpaperSamples.path(7) : "";
        picker.current = demo === "apply" ? WallpaperSamples.path(7) : WallpaperSamples.path(12);
        picker.view = demo === "loading" || demo === "filter" ? "library" : "ribbon";
        picker.ready = demo === "loading" ? 0 : -1;
        open = demo !== "open";
        picker.shown = open;
    }

    // One step of the demo. The times are for the normal speed.
    function _step(index: int): int {
        switch (demo) {
        case "open":
            if (index === 0) {
                open = true;
                picker.shown = true;
            }
            return -1;
        case "selection":
            picker.move(1);
            return index < 3 ? 420 : -1;
        case "library":
            picker.view = index % 2 === 0 ? "library" : "ribbon";
            return -1;
        case "failure":
            picker.pick(WallpaperSamples.path(7));
            return -1;
        case "preview":
            if (index === 0)
                picker.pick(WallpaperSamples.path(7));
            else
                picker.revert();
            return index === 0 ? 1900 : -1;
        case "apply":
            picker.apply();
            return -1;
        case "loading":
            picker.ready += 1;
            return picker.ready < 20 ? 70 : -1;
        case "filter":
            picker.query = index === 0 ? "coast" : "";
            return index === 0 ? 1300 : -1;
        }
        return -1;
    }

    function replay() {
        _reset();
        // The colors of a preview need their time before the step, as in the first run.
        steps.wait = demo === "open" ? 500 : 800;
        steps.start();
    }

    // Changes the colors of the shell to the colors of a picture, with a fade.
    function _fadeTo(path: string) {
        _tinted = path;
        _from = _palette;
        _to = _rolesOf(path);
        retintFade.stop();
        // A palette with no roles has no colors to fade from or to.
        if ((Session.capture && demo === "") || Object.keys(_to).length === 0 || Object.keys(_from).length === 0) {
            _mix = 1;
            _show();
            return;
        }
        _mix = 0;
        retintFade.start();
    }

    // The picture of a preview shows immediately. Its colors come later. The shell waits a short
    // time, so that a fast move through the pictures starts matugen one time. Then matugen runs.
    // A picture whose colors the shell has needs no run. That is the case for a revert.
    function _request() {
        debounce.stop();
        run.stop();
        if (Session.capture && demo === "") {
            picker.retint = "ready";
            _fadeTo(_path);
            return;
        }
        if (!picker.colors) {
            // The shell has the colors of the scheme. It keeps the picture that it had colors
            // for, so that the colors come back with no run.
            picker.retint = "ready";
            retintFade.stop();
            _from = _palette;
            _to = ({});
            _mix = 1;
            _show();
            return;
        }
        if (_path === _tinted || _path === _saved) {
            picker.retint = "ready";
            _fadeTo(_path);
            return;
        }
        picker.retint = "waiting";
        debounce.start();
    }

    on_PathChanged: {
        // A change of the picture by the user makes the shell the owner of the palette again.
        PaletteOwner.window = scene;
        _request();
    }
    on_MixChanged: _show()
    // A change of the scheme gives the same picture new colors, with no wait.
    on_LightChanged: _fadeTo(_tinted)
    onReducedChanged: Motion.reduced = reduced
    onOpenChanged: {
        if (open)
            picker.takeFocus();
        else if (picker.pending)
            picker.revert();
    }
    Component.onCompleted: {
        PaletteOwner.window = scene;
        // The scene starts with the colors of its picture, with no wait.
        debounce.stop();
        run.stop();
        picker.retint = "ready";
        _tinted = _path;
        _saved = _path;
        _to = _rolesOf(_path);
        _show();
        if (open)
            picker.takeFocus();
        if (demo !== "") {
            _reset();
            desktop.play();
            // The drawer of a scene that starts open comes out first. The demo waits for it.
            steps.wait = demo === "open" ? 250 : 800;
            steps.start();
        }
    }
    // The palette and the reduced motion are values of singletons. They live longer than the
    // scene. Only the owner puts back the palette, followDesktop and the backdrop luminance, so
    // that the values of another owner stay. The bindings below restore nothing: a binding that
    // restores its first value could restore the value of a scene that is gone.
    Component.onDestruction: {
        Motion.reduced = false;
        if (PaletteOwner.window !== scene)
            return;
        PaletteOwner.window = null;
        Theme.palette = ({});
        Theme.followDesktop = true;
        Theme.backdropLuminance = -1;
        Theme.backdropLuminanceLow = -1;
        Theme.backdropLuminanceHigh = -1;
    }

    Binding {
        target: Theme
        property: "palette"
        when: PaletteOwner.window === scene
        restoreMode: Binding.RestoreNone
        value: scene._palette
    }

    Binding {
        target: Theme
        property: "followDesktop"
        when: PaletteOwner.window === scene
        restoreMode: Binding.RestoreNone
        value: false
    }

    Binding {
        target: Theme
        property: "backdropLuminance"
        when: PaletteOwner.window === scene
        restoreMode: Binding.RestoreNone
        value: scene._backdrop[0]
    }

    Binding {
        target: Theme
        property: "backdropLuminanceLow"
        when: PaletteOwner.window === scene
        restoreMode: Binding.RestoreNone
        value: scene._backdrop[1]
    }

    Binding {
        target: Theme
        property: "backdropLuminanceHigh"
        when: PaletteOwner.window === scene
        restoreMode: Binding.RestoreNone
        value: scene._backdrop[2]
    }

    Keys.forwardTo: open ? [picker] : []

    Connections {
        target: picker

        function onColorsChanged() {
            scene._request();
        }
    }

    Timer {
        id: steps

        property int at: 0
        // The time to the next step, at the normal speed.
        property int wait: 0

        interval: wait * Motion.slow
        onTriggered: {
            const next = scene._step(at);
            ++at;
            if (next >= 0) {
                wait = next;
                start();
            }
        }
    }

    // The time that the shell waits before it starts matugen, and a time for one run of matugen.
    Timer {
        id: debounce

        interval: 150 * Motion.slow
        onTriggered: {
            if (scene.matugen) {
                run.start();
                return;
            }
            picker.retint = "failed";
            picker.retintError = "matugen is not installed. Install it to get colors from the picture.";
        }
    }

    Timer {
        id: run

        interval: 380 * Motion.slow
        onTriggered: {
            picker.retint = "ready";
            scene._fadeTo(scene._path);
            // The user applied the picture before its colors came.
            if (scene._path === scene._stored)
                scene._saved = scene._path;
        }
    }

    Fade {
        id: retintFade

        target: scene
        property: "_mix"
        to: 1
    }

    WallpaperPicture {
        id: desktop

        anchors.fill: parent
        look: scene._look
        change: picker.change
        speed: picker.speed
        origin: {
            // The position of the chip follows the width of the scene. `mapFromItem` does not
            // tell the binding that.
            scene.width;
            const point = scene.mapFromItem(statusChip, statusChip.width / 2, statusChip.height / 2);
            return Qt.point(point.x, point.y);
        }

        TapHandler {
            onTapped: scene.open = false
        }
    }

    Item {
        anchors.fill: parent
        anchors.margins: Metrics.screenInset
        anchors.topMargin: Metrics.barHeight + 2 * Metrics.surfaceGap
        anchors.bottomMargin: Metrics.controlHeight + 2 * Metrics.space20

        WindowFrame {
            anchors.bottom: parent.bottom
            width: parent.width * 0.3
            height: parent.height * 0.42
            icon: "terminal"
            title: "Afterglow"
        }

        WindowFrame {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: parent.width * 0.26
            height: parent.height * 0.5
            icon: "folder"
            title: "Pictures"
            focused: true
        }
    }

    ShellBody {
        id: body

        anchors.fill: parent
        source: statusChip
        open: scene.open
        contentWidth: picker.width
        contentHeight: picker.implicitHeight

        barContent: [
            Row {
                x: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Launcher"

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "phosphor"
                        size: Metrics.iconLarge - Metrics.space2
                        color: Theme.spectrum[0]
                    }
                }

                WorkspaceStrip {
                    anchors.verticalCenter: parent.verticalCenter
                    count: 3
                    occupied: [0, 1]
                    onPicked: index => current = index
                }

                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Files"
                    icons: ["folder"]
                    label: "Files"
                }
            },
            BarChip {
                anchors.centerIn: parent
                text: "Calendar"
                label: "16:54"
            },
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                BarChip {
                    id: statusChip

                    anchors.verticalCenter: parent.verticalCenter
                    text: "Quick settings"
                    icons: ["wifi", "volume", "battery"]
                    active: scene.open
                    onClicked: scene.open = !scene.open
                }

                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notifications"
                    icons: ["bell"]
                }

                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Power"
                    icons: ["power"]
                }
            }
        ]

        WallpaperPanel {
            id: picker

            width: Math.min(920, scene.width - 2 * Metrics.screenInset - 2 * Metrics.space32)
            animated: !Session.capture || scene.demo !== ""
            opacity: scene.open ? 1 : 0
            onCommitted: {
                body.pulse(1);
                // The shell keeps the colors of a picture that it has them for.
                if (scene._tinted === scene._path && scene._path === scene._stored)
                    scene._saved = scene._path;
            }
            onCloseRequested: scene.open = false

            Behavior on opacity {
                Fade {}
            }
        }
    }

    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Metrics.space20
        spacing: Metrics.gapLoose

        Segmented {
            id: motionChoice

            label: "Motion"
            options: [
                {
                    "value": "full",
                    "text": "Full motion"
                },
                {
                    "value": "reduced",
                    "text": "Reduced motion"
                }
            ]
            value: scene.reduced ? "reduced" : "full"
            onPicked: value => {
                scene.reduced = value === "reduced";
                motionChoice.value = Qt.binding(() => scene.reduced ? "reduced" : "full");
            }
        }

        Button {
            // A press does not take the keys from the picker.
            focusPolicy: Qt.TabFocus
            visible: scene.demo !== ""
            text: "Replay"
            onClicked: scene.replay()
        }
    }
}
