// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Apps

// The colors of a look, given to Theme. A scene of the greeter has one. It owns Theme.palette
// (PaletteOwner) from its start, as a settings window does after a change by the user. It does
// not follow the appearance of the desktop. The palette has no "dark" key: the scheme of the
// storybook gives the mode, and the toolbar keeps its scheme choice.
//
// A new look fades each role to its new color while `animated` is true. A look with no palette
// gives the colors of the scheme. Theme.backdropLuminance is the luminance of the picture, so
// that the glass of the shell keeps the contrast of its text.
Item {
    id: root

    property string look
    property bool animated: true

    // The system palette gives the mode of the system scheme when Qt does not know it.
    readonly property SystemPalette _system: SystemPalette {
        colorGroup: SystemPalette.Active
    }
    // The mode that the roles are for. Theme.dark cannot give it, because it follows the background
    // of the palette that this item writes. The system scheme follows the rule of Theme.dark: the
    // scheme of Qt, else the luminance of the window color.
    readonly property bool _light: {
        if (Theme.scheme !== "system")
            return Theme.scheme === "light";
        if (Qt.styleHints.colorScheme === Qt.ColorScheme.Unknown)
            return Theme.contrast(_system.window, Qt.rgba(0, 0, 0, 1)) >= 11;
        return Qt.styleHints.colorScheme === Qt.ColorScheme.Light;
    }
    // The colors that the greeter has now, and the colors that it changes to.
    property var _from: ({})
    property var _to: ({})
    property real _mix: 1
    property var _palette: ({})

    function _blend(a: color, b: color, part: real): color {
        return Qt.rgba(a.r + (b.r - a.r) * part, a.g + (b.g - a.g) * part, a.b + (b.b - a.b) * part, a.a + (b.a - a.a) * part);
    }

    // The palette during a change of colors. A role changes with a fade, as a color does.
    function _show() {
        if (_mix >= 1) {
            _palette = _to;
            return;
        }
        const palette = {};
        for (const name of Object.keys(_to))
            palette[name] = _blend(_from[name] ?? _to[name], _to[name], _mix);
        _palette = palette;
    }

    function _retint(fade: bool) {
        paletteFade.stop();
        _from = _palette;
        _to = GreeterSamples.roles(look, !_light);
        // A palette with no roles has no colors to fade from or to.
        if (!fade || Object.keys(_to).length === 0 || Object.keys(_from).length === 0) {
            _mix = 1;
            _show();
            return;
        }
        _mix = 0;
        paletteFade.start();
    }

    onLookChanged: {
        // A change of the look by the user makes this item the owner of the palette again.
        PaletteOwner.window = root;
        _retint(animated);
    }
    on_MixChanged: _show()
    on_LightChanged: _retint(false)
    Component.onCompleted: {
        PaletteOwner.window = root;
        _retint(false);
    }
    // The palette is a value of a singleton. It lives longer than this item. Only the owner puts
    // back the palette, followDesktop and backdropLuminance, so that the values of another owner
    // stay.
    Component.onDestruction: {
        if (PaletteOwner.window !== root)
            return;
        PaletteOwner.window = null;
        Theme.palette = ({});
        Theme.followDesktop = true;
        Theme.backdropLuminance = -1;
    }

    Binding {
        target: Theme
        property: "palette"
        when: PaletteOwner.window === root
        restoreMode: Binding.RestoreNone
        value: root._palette
    }

    Binding {
        target: Theme
        property: "followDesktop"
        when: PaletteOwner.window === root
        restoreMode: Binding.RestoreNone
        value: false
    }

    Binding {
        target: Theme
        property: "backdropLuminance"
        when: PaletteOwner.window === root
        restoreMode: Binding.RestoreNone
        value: GreeterSamples.luminance(root.look)
    }

    Fade {
        id: paletteFade

        target: root
        property: "_mix"
        to: 1
        duration: Motion.glowFade
    }
}
