// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design

// Single source of truth for Phosphor server-side window chrome tokens.
// Both the Chrome reference components and the Foundations specification read these values.
QtObject {
    id: spec

    // Titlebar and window button heights for comfortable and compact density.
    readonly property int titleBarComfortable: 36
    readonly property int titleBarCompact: 30
    readonly property int buttonComfortable: Metrics.targetMin
    readonly property int buttonCompact: 24
    readonly property int buttonGap: Metrics.space2
    readonly property int buttonMargin: Metrics.space6
    readonly property int contentPadding: Metrics.space12
    readonly property int focusFadeMs: 160
    readonly property real unfocusedTitleOpacity: 0.65
    readonly property real unfocusedButtonOpacity: 0.58

    // The space between two windows, and between a window and the edge of its area.
    readonly property int windowGap: Metrics.space8

    // Radii scale with Metrics.corners across floating, tiled and maximized modes.
    readonly property real floatingRadius: Metrics.radiusCard
    readonly property real tiledRadius: Math.min(Metrics.radiusControl, Metrics.radiusCard)
    readonly property real maximizedRadius: 0

    // Border widths keep floating windows crisp and active tiled panes unmistakable.
    readonly property real floatingBorderWidth: Metrics.lineWidth
    readonly property real tiledFocusedBorderWidth: Metrics.focusWidth
    readonly property real unfocusedBorderWidth: Metrics.lineWidth

    function titleBarHeight(compact: bool): int {
        return compact ? titleBarCompact : titleBarComfortable;
    }

    function buttonSize(compact: bool): int {
        return compact ? buttonCompact : buttonComfortable;
    }

    function buttonIconSize(compact: bool): int {
        return compact ? 12 : 14;
    }

    function buttonRadius(compact: bool): real {
        return Math.max(Metrics.radiusInner, Metrics.radiusControl - (compact ? 4 : 2));
    }

    function windowRadius(mode: string): real {
        if (mode === "maximized")
            return maximizedRadius;
        if (mode === "tiled" || mode === "scrolling")
            return tiledRadius;
        return floatingRadius;
    }

    function borderWidth(mode: string, focused: bool, urgent: bool): real {
        if (mode === "maximized")
            return Metrics.lineWidth;
        if ((mode === "tiled" || mode === "scrolling") && (focused || urgent))
            return tiledFocusedBorderWidth;
        return focused || urgent ? floatingBorderWidth : unfocusedBorderWidth;
    }

    function borderColor(mode: string, focused: bool, urgent: bool): color {
        if (urgent)
            return Theme.danger;
        if (mode === "maximized")
            return Theme.line;
        if (focused) {
            if (mode === "tiled" || mode === "scrolling")
                return Theme.accent;
            return Theme.tint(Theme.accent, Theme.dark ? 0.82 : 0.78);
        }
        return Theme.line;
    }

    // The opacity of a glass title bar, the same in the two modes. The panels of the shell have
    // Theme.glassOpacity.
    readonly property real glassOpacity: 0.93

    // A glass title bar has its own opacity. A solid title bar has the color of a card.
    function headerFill(focused: bool, glass: bool, urgent: bool): color {
        const base = focused ? Theme.card : Theme.surface;
        if (urgent)
            return glass ? Theme.tint(base, glassOpacity) : base;
        if (glass)
            return Theme.tint(base, focused ? glassOpacity : Math.max(0.84, glassOpacity - 0.05));
        return base;
    }

    function bodyFill(glass: bool): color {
        return glass ? Theme.tint(Theme.surface, Math.min(0.98, glassOpacity + 0.04)) : Theme.surface;
    }

    function innerRimColor(focused: bool, glass: bool): color {
        if (Theme.dark)
            return Theme.tint(Theme.text, focused ? (glass ? 0.16 : 0.1) : 0.05);
        return Theme.tint(Theme.ink, focused ? (glass ? 0.82 : 0.65) : 0.42);
    }

    function separatorColor(focused: bool): color {
        return focused ? Theme.line : Theme.tint(Theme.line, 0.7);
    }

    function shadowAlpha(focused: bool, layerIndex: int): real {
        const scale = Theme.dark ? 1.0 : 0.55;
        if (focused) {
            if (layerIndex === 0)
                return 0.42 * scale;
            if (layerIndex === 1)
                return 0.24 * scale;
            return 0.12 * scale;
        }
        if (layerIndex === 0)
            return 0.22 * scale;
        if (layerIndex === 1)
            return 0.1 * scale;
        return 0.0;
    }
}
