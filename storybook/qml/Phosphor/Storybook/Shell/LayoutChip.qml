// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The placement of the current workspace, as a small picture of its windows. The chip opens the
// overview. No word tells the mode: the name of the chip gives it to a screen reader.
//
// A window with `floating` has its own `x`, `y`, `w` and `h`, each as a part of the screen. It is
// over the windows of the layout, and the one with the focus is on top. When each window floats,
// the picture has the outline of the screen with the windows inside it. The bar of the shell does
// the same (PlacementMap in Phosphor.Bar).
BarChip {
    id: root

    property var windows: []
    property string mode: "tiling" // snapping, tiling, scrolling, off
    readonly property var _modes: ({
            "snapping": "Snapping",
            "tiling": "Tiling",
            "scrolling": "Scrolling",
            "off": "Off"
        })
    // With the placement off, each window floats.
    readonly property var _windows: {
        const boxes = mode === "off" ? SamplePlacement.arrange(windows, mode) : [];
        return windows.map((window, index) => mode !== "off" || window.floating === true ? window : Object.assign({}, boxes[index], {
                "floating": true
            }));
    }
    readonly property var _placed: _windows.filter(window => window.floating !== true)
    readonly property var _loose: {
        const loose = _windows.filter(window => window.floating === true);
        return loose.filter(window => window.focused !== true).concat(loose.filter(window => window.focused === true));
    }

    // Puts a window inside the outline. A small window is still large enough to see.
    function _onScreen(window: var): var {
        const inset = (size, at, length, least) => {
            const inner = size - 4;
            const long = Math.min(inner, Math.max(least, length * inner));
            return [(2 + Math.min(inner - long, at * inner)) / size, long / size];
        };
        const [x, w] = inset(28, window.x, window.w, 8);
        const [y, h] = inset(18, window.y, window.h, 6);
        return Object.assign({}, window, {
            "x": x,
            "y": y,
            "w": w,
            "h": h
        });
    }

    text: "Overview, placement: " + _modes[mode]

    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 18

        LayoutPreview {
            anchors.fill: parent
            clip: root._loose.length > 0
            windowColor: root.ink
            windows: SamplePlacement.arrange(root._placed, root.mode).concat(root._placed.length > 0 ? root._loose : root._loose.map(root._onScreen))
        }

        // A workspace with no window is an empty screen. Windows that float are on a screen.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            visible: root._placed.length === 0
            radius: 2
            color: "transparent"
            border.width: Metrics.lineWidth
            border.color: root.ink
        }
    }
}
