// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design

// Canonical Phosphor cursor definitions on a 24 by 24 logical grid.
//
// Covers all 34 wp_cursor_shape_v1 shapes plus dnd-ask (35 total). Each entry holds its protocol
// number, hotspot coordinates, XCursor aliases, vector paths and animation frame settings.
QtObject {
    id: root

    readonly property int gridSize: 24
    readonly property int animFrames: 12
    readonly property int animFrameDelayMs: 60
    readonly property list<int> sizes: [24, 32, 48, 64]

    readonly property var groups: [
        {
            "id": "primary",
            "title": "Primary and status",
            "summary": "Core pointer, links, menus, help and busy feedback."
        },
        {
            "id": "selection",
            "title": "Selection and text",
            "summary": "Precision reticles, cell selectors and text carets."
        },
        {
            "id": "dnd",
            "title": "Drag and drop",
            "summary": "Transfer outcomes, move compass and blocked targets."
        },
        {
            "id": "grab",
            "title": "Grab and pan",
            "summary": "Open and closed hands for direct surface panning."
        },
        {
            "id": "resize",
            "title": "Directional and axis resize",
            "summary": "Edge, corner and dual-axis resize indicators."
        },
        {
            "id": "split-zoom",
            "title": "Split, scroll and zoom",
            "summary": "Pane dividers, omnidirectional scroll and lens magnification."
        }
    ]

    readonly property var shapes: _buildShapes()
    readonly property var _index: {
        const map = {};
        for (const item of shapes)
            map[item.name] = item;
        return map;
    }

    function byName(name: string): var {
        return _index[name] ?? shapes[0];
    }

    function shapesInGroup(groupId: string): var {
        return shapes.filter(item => item.group === groupId);
    }

    // Derives cursor surface, rim and semantic badge colors from Theme palettes.
    function palette(variant: string): var {
        const isDark = variant !== "light";
        const pal = isDark ? Theme.palettes.dark : Theme.palettes.light;
        return {
            "body": pal.surface,
            "rim": pal.text,
            "detail": Theme.tint(pal.text, isDark ? 0.36 : 0.28),
            "lensBg": Theme.tint(pal.card, isDark ? 0.86 : 0.90),
            "track": Theme.tint(pal.text, isDark ? 0.22 : 0.18),
            "focus": pal.cyan,
            "accent": pal.blue,
            "success": pal.green,
            "purple": pal.purple,
            "danger": pal.rose,
            "ink": pal.ink
        };
    }

    function roleColor(pal: var, role: string): color {
        if (role === "accent")
            return pal.accent;
        if (role === "success")
            return pal.success;
        if (role === "purple")
            return pal.purple;
        if (role === "danger")
            return pal.danger;
        return pal.focus;
    }

    function _fmt(n: real): string {
        return (Math.round(n * 100) / 100).toString();
    }

    function _poly(points: var): string {
        let out = "";
        for (let i = 0; i < points.length; ++i) {
            const p = points[i];
            out += (i === 0 ? "M" : "L") + _fmt(p[0]) + " " + _fmt(p[1]);
        }
        return out + "Z";
    }

    // Rotates polygon vertices around the 24-unit grid center and scales optionally.
    function _rotPoly(points: var, deg: real, scale: real): string {
        const rad = deg * Math.PI / 180;
        const c = Math.cos(rad);
        const s = Math.sin(rad);
        const k = scale ?? 1;
        const out = [];
        for (const p of points) {
            const dx = (p[0] - 12) * k;
            const dy = (p[1] - 12) * k;
            out.push([12 + dx * c - dy * s, 12 + dx * s + dy * c]);
        }
        return _poly(out);
    }

    function circlePath(cx: real, cy: real, r: real): string {
        return `M${_fmt(cx - r)} ${_fmt(cy)}a${_fmt(r)} ${_fmt(r)} 0 1 0 ${_fmt(2 * r)} 0a${_fmt(r)} ${_fmt(r)} 0 1 0 ${_fmt(-2 * r)} 0Z`;
    }

    function roundedRectPath(x: real, y: real, w: real, h: real, r: real): string {
        const rx = Math.min(r, w / 2, h / 2);
        return `M${_fmt(x + rx)} ${_fmt(y)}h${_fmt(w - 2 * rx)}a${_fmt(rx)} ${_fmt(rx)} 0 0 1 ${_fmt(rx)} ${_fmt(rx)}v${_fmt(h - 2 * rx)}a${_fmt(rx)} ${_fmt(rx)} 0 0 1 ${_fmt(-rx)} ${_fmt(rx)}h${_fmt(-(w - 2 * rx))}a${_fmt(rx)} ${_fmt(rx)} 0 0 1 ${_fmt(-rx)} ${_fmt(-rx)}v${_fmt(-(h - 2 * rx))}a${_fmt(rx)} ${_fmt(rx)} 0 0 1 ${_fmt(rx)} ${_fmt(-rx)}Z`;
    }

    function _buildShapes(): var {
        const fullArrow = "M4.0 3.0L4.0 17.8L7.9 14.3L10.8 20.6L13.1 19.5L10.2 13.3L15.6 13.3Z";
        const compactArrow = "M4.0 3.0L4.0 15.2L7.5 12.1L13.1 12.1Z";

        // Shared geometric templates for mathematically uniform resize families.
        const axisPts = [[2.6, 12], [7.2, 7.6], [7.2, 10.6], [16.8, 10.6], [16.8, 7.6], [21.4, 12], [16.8, 16.4], [16.8, 13.4], [7.2, 13.4], [7.2, 16.4]];
        const edgeArrowPts = [[12, 3.0], [16.8, 8.0], [13.5, 8.0], [13.5, 14.8], [10.5, 14.8], [10.5, 8.0], [7.2, 8.0]];
        const edgeBarPts = [[5.4, 17.6], [18.6, 17.6], [18.6, 20.0], [5.4, 20.0]];
        const cornerArrowPts = [[4.0, 4.0], [11.2, 4.0], [8.8, 6.4], [14.0, 11.6], [11.6, 14.0], [6.4, 8.8], [4.0, 11.2]];
        const cornerBracketPts = [[17.4, 9.8], [19.8, 9.8], [19.8, 19.8], [9.8, 19.8], [9.8, 17.4], [17.4, 17.4]];
        const splitPts = [[10.7, 3.6], [13.3, 3.6], [13.3, 10.6], [16.8, 10.6], [16.8, 7.6], [21.4, 12], [16.8, 16.4], [16.8, 13.4], [13.3, 13.4], [13.3, 20.4], [10.7, 20.4], [10.7, 13.4], [7.2, 13.4], [7.2, 16.4], [2.6, 12], [7.2, 7.6], [7.2, 10.6], [10.7, 10.6]];
        const scrollChevPts = [[12, 2.8], [15.4, 6.6], [13.3, 6.6], [12, 5.2], [10.7, 6.6], [8.6, 6.6]];

        const edgeResize = deg => _rotPoly(edgeArrowPts, deg, 1) + _rotPoly(edgeBarPts, deg, 1);
        const cornerResize = deg => _rotPoly(cornerArrowPts, deg, 1) + _rotPoly(cornerBracketPts, deg, 1);

        // Sculpted magnifying glass body: outer ring centered at (10, 10) with chamfered handle.
        const zoomBody = circlePath(10, 10, 6.6) + "M15.4 13.6L20.4 18.6A1.35 1.35 0 0 1 18.5 20.5L13.5 15.5Z";

        // Architectural I-beam with notched serif caps.
        const textBeam = "M7.6 3.0H16.4V5.1H13.1V18.9H16.4V21.0H7.6V18.9H10.9V5.1H7.6Z";
        const vTextBeam = "M3.0 7.6H5.1V10.9H18.9V7.6H21.0V16.4H18.9V13.1H5.1V16.4H3.0Z";

        // Precision open-center reticle crosshair (four cardinal arms).
        const crosshairArms = roundedRectPath(11.0, 2.8, 2.0, 6.2, 0.5) + roundedRectPath(11.0, 15.0, 2.0, 6.2, 0.5) + roundedRectPath(2.8, 11.0, 6.2, 2.0, 0.5) + roundedRectPath(15.0, 11.0, 6.2, 2.0, 0.5);

        // Four-way compass move arrow.
        const movePath = "M12 2.6L16.0 6.8H13.3V10.7H17.2V8.0L21.4 12L17.2 16.0V13.3H13.3V17.2H16.0L12 21.4L8.0 17.2H10.7V13.3H6.8V16.0L2.6 12L6.8 8.0V10.7H10.7V6.8H8.0Z";

        // Omnidirectional scroll: four outward chevrons around a precision center hub.
        const allScrollPath = _rotPoly(scrollChevPts, 0, 1) + _rotPoly(scrollChevPts, 90, 1) + _rotPoly(scrollChevPts, 180, 1) + _rotPoly(scrollChevPts, 270, 1) + circlePath(12, 12, 2.8);

        // Pointing hand: crisp vertical index finger centered at x = 9.0, stepped knuckles, clean cuff.
        const pointerHand = "M7.7 4.1A1.3 1.3 0 0 1 10.3 4.1V9.3A1.3 1.3 0 0 1 12.9 9.3V10.1A1.3 1.3 0 0 1 15.5 10.1V11.0A1.25 1.25 0 0 1 18.0 11.0V15.4Q18.0 18.8 15.8 20.4H9.6Q8.0 19.6 6.8 17.4L4.2 13.0A1.35 1.35 0 0 1 6.4 11.3L7.7 12.7Z";
        const pointerDetail = "M10.3 9.4V12.4M12.9 10.2V12.8M15.5 11.1V13.3";

        // Open grab hand: four upright articulated fingers with clear fingertip notches.
        const grabHand = "M7.4 6.2A1.15 1.15 0 0 1 9.7 6.2V8.2V4.9A1.15 1.15 0 0 1 12.0 4.9V8.0V5.6A1.15 1.15 0 0 1 14.3 5.6V8.6V7.5A1.15 1.15 0 0 1 16.6 7.5V15.2Q16.6 18.5 14.7 20.0H9.3Q7.7 19.1 6.5 17.0L4.1 12.9A1.25 1.25 0 0 1 6.1 11.3L7.4 12.6Z";
        const grabDetail = "M9.7 8.0V12.0M12.0 7.8V12.0M14.3 8.4V12.2";

        // Closed grabbing fist: compact curled knuckles matching grab cuff geometry.
        const grabbingHand = "M7.3 8.8A1.25 1.25 0 0 1 9.8 8.4A1.25 1.25 0 0 1 12.3 8.2A1.25 1.25 0 0 1 14.8 8.6A1.2 1.2 0 0 1 17.2 9.4V15.0Q17.2 18.2 15.2 19.6H9.2Q7.4 18.6 6.4 16.4L5.0 13.4A1.2 1.2 0 0 1 6.9 11.9L7.3 12.3Z";
        const grabbingDetail = "M9.8 8.6V12.2M12.3 8.4V12.2M14.8 8.9V12.2";

        return [
            // ── 1. Primary and status (6) ───────────────────────────────────
            {
                "name": "default",
                "wpId": 1,
                "wpName": "default",
                "group": "primary",
                "hx": 4,
                "hy": 3,
                "aliases": ["left_ptr", "arrow", "top_left_arrow"],
                "body": fullArrow
            },
            {
                "name": "context-menu",
                "wpId": 2,
                "wpName": "context_menu",
                "group": "primary",
                "hx": 4,
                "hy": 3,
                "aliases": ["context-menu"],
                "body": compactArrow,
                "badge": {
                    "kind": "rect",
                    "x": 11.8,
                    "y": 12.2,
                    "w": 9.2,
                    "h": 8.6,
                    "r": 2.1,
                    "role": "accent",
                    "glyph": "M14.0 14.7H18.8M14.0 16.5H18.8M14.0 18.3H17.4",
                    "glyphStroke": true,
                    "glyphWidth": 1.3
                }
            },
            {
                "name": "help",
                "wpId": 3,
                "wpName": "help",
                "group": "primary",
                "hx": 4,
                "hy": 3,
                "aliases": ["question_arrow", "whats_this", "left_ptr_help"],
                "body": compactArrow,
                "badge": {
                    "kind": "circle",
                    "cx": 16.4,
                    "cy": 16.4,
                    "r": 4.4,
                    "role": "focus",
                    "glyph": "M15.1 15.1A1.4 1.4 0 1 1 17.2 16.3C16.6 16.6 16.4 16.9 16.4 17.3",
                    "glyphStroke": true,
                    "glyphWidth": 1.35,
                    "dot": [16.4, 18.9, 0.7]
                }
            },
            {
                "name": "pointer",
                "wpId": 4,
                "wpName": "pointer",
                "group": "primary",
                "hx": 9,
                "hy": 3,
                "aliases": ["hand2", "pointing_hand", "hand1"],
                "body": pointerHand,
                "detail": pointerDetail
            },
            {
                "name": "progress",
                "wpId": 5,
                "wpName": "progress",
                "group": "primary",
                "hx": 4,
                "hy": 3,
                "aliases": ["left_ptr_watch", "half-busy"],
                "animated": true,
                "frameCount": root.animFrames,
                "frameDelayMs": root.animFrameDelayMs,
                "body": compactArrow,
                "spinner": {
                    "cx": 16.4,
                    "cy": 16.4,
                    "outerR": 4.5,
                    "arcR": 2.9,
                    "arcWidth": 1.45,
                    "sweep": 235,
                    "coreR": 0
                }
            },
            {
                "name": "wait",
                "wpId": 6,
                "wpName": "wait",
                "group": "primary",
                "hx": 12,
                "hy": 12,
                "aliases": ["watch", "clock"],
                "animated": true,
                "frameCount": root.animFrames,
                "frameDelayMs": root.animFrameDelayMs,
                "body": "",
                "spinner": {
                    "cx": 12,
                    "cy": 12,
                    "outerR": 8.0,
                    "arcR": 5.4,
                    "arcWidth": 2.1,
                    "sweep": 250,
                    "coreR": 1.6
                }
            },

            // ── 2. Selection and text (4) ───────────────────────────────────
            {
                "name": "cell",
                "wpId": 7,
                "wpName": "cell",
                "group": "selection",
                "hx": 12,
                "hy": 12,
                "aliases": ["plus"],
                "body": "M10.2 3.8H13.8V10.2H20.2V13.8H13.8V20.2H10.2V13.8H3.8V10.2H10.2Z"
            },
            {
                "name": "crosshair",
                "wpId": 8,
                "wpName": "crosshair",
                "group": "selection",
                "hx": 12,
                "hy": 12,
                "aliases": ["cross", "tcross", "diamond_cross"],
                "body": crosshairArms,
                "pip": {
                    "cx": 12,
                    "cy": 12,
                    "r": 1.25,
                    "role": "focus"
                }
            },
            {
                "name": "text",
                "wpId": 9,
                "wpName": "text",
                "group": "selection",
                "hx": 12,
                "hy": 12,
                "aliases": ["xterm", "ibeam"],
                "body": textBeam
            },
            {
                "name": "vertical-text",
                "wpId": 10,
                "wpName": "vertical_text",
                "group": "selection",
                "hx": 12,
                "hy": 12,
                "aliases": ["vertical-text"],
                "body": vTextBeam
            },

            // ── 3. Drag and drop (6) ────────────────────────────────────────
            {
                "name": "alias",
                "wpId": 11,
                "wpName": "alias",
                "group": "dnd",
                "hx": 4,
                "hy": 3,
                "aliases": ["link", "dnd-link"],
                "body": compactArrow,
                "badge": {
                    "kind": "circle",
                    "cx": 16.4,
                    "cy": 16.4,
                    "r": 4.6,
                    "role": "purple",
                    "glyph": "M14.1 18.5C14.2 16.2 15.7 15.4 18.4 15.4M16.6 13.7L18.6 15.4L16.6 17.1",
                    "glyphStroke": true,
                    "glyphWidth": 1.45
                }
            },
            {
                "name": "copy",
                "wpId": 12,
                "wpName": "copy",
                "group": "dnd",
                "hx": 4,
                "hy": 3,
                "aliases": ["dnd-copy"],
                "body": compactArrow,
                "badge": {
                    "kind": "circle",
                    "cx": 16.4,
                    "cy": 16.4,
                    "r": 4.4,
                    "role": "success",
                    "glyph": "M16.4 14.1V18.7M14.1 16.4H18.7",
                    "glyphStroke": true,
                    "glyphWidth": 1.5
                }
            },
            {
                "name": "move",
                "wpId": 13,
                "wpName": "move",
                "group": "dnd",
                "hx": 12,
                "hy": 12,
                "aliases": ["fleur", "size_all", "dnd-move"],
                "body": movePath
            },
            {
                "name": "no-drop",
                "wpId": 14,
                "wpName": "no_drop",
                "group": "dnd",
                "hx": 4,
                "hy": 3,
                "aliases": ["dnd-no-drop", "forbidden"],
                "body": compactArrow,
                "badge": {
                    "kind": "circle",
                    "cx": 16.4,
                    "cy": 16.4,
                    "r": 4.6,
                    "role": "danger",
                    "glyph": circlePath(16.4, 16.4, 2.6) + "M14.5 14.5L18.3 18.3",
                    "glyphStroke": true,
                    "glyphWidth": 1.45
                }
            },
            {
                "name": "not-allowed",
                "wpId": 15,
                "wpName": "not_allowed",
                "group": "dnd",
                "hx": 12,
                "hy": 12,
                "aliases": ["crossed_circle", "circle"],
                "body": circlePath(12, 12, 7.6),
                "prohibited": {
                    "cx": 12,
                    "cy": 12,
                    "r": 5.8,
                    "strokeWidth": 2.1
                }
            },
            {
                "name": "dnd-ask",
                "wpId": 35,
                "wpName": "dnd_ask",
                "group": "dnd",
                "hx": 4,
                "hy": 3,
                "aliases": ["dnd-ask"],
                "body": compactArrow,
                "badge": {
                    "kind": "rect",
                    "x": 12.1,
                    "y": 12.1,
                    "w": 8.6,
                    "h": 8.6,
                    "r": 2.4,
                    "role": "purple",
                    "glyph": "M15.1 15.1A1.4 1.4 0 1 1 17.2 16.3C16.6 16.6 16.4 16.9 16.4 17.3",
                    "glyphStroke": true,
                    "glyphWidth": 1.35,
                    "dot": [16.4, 18.9, 0.7]
                }
            },

            // ── 4. Grab and pan (2) ─────────────────────────────────────────
            {
                "name": "grab",
                "wpId": 16,
                "wpName": "grab",
                "group": "grab",
                "hx": 12,
                "hy": 12,
                "aliases": ["openhand"],
                "body": grabHand,
                "detail": grabDetail
            },
            {
                "name": "grabbing",
                "wpId": 17,
                "wpName": "grabbing",
                "group": "grab",
                "hx": 12,
                "hy": 12,
                "aliases": ["closedhand", "dnd-none"],
                "body": grabbingHand,
                "detail": grabbingDetail
            },

            // ── 5. Directional and axis resize (12) ─────────────────────────
            {
                "name": "n-resize",
                "wpId": 19,
                "wpName": "n_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["top_side"],
                "body": edgeResize(0)
            },
            {
                "name": "s-resize",
                "wpId": 22,
                "wpName": "s_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["bottom_side"],
                "body": edgeResize(180)
            },
            {
                "name": "e-resize",
                "wpId": 18,
                "wpName": "e_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["right_side"],
                "body": edgeResize(90)
            },
            {
                "name": "w-resize",
                "wpId": 25,
                "wpName": "w_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["left_side"],
                "body": edgeResize(270)
            },
            {
                "name": "ne-resize",
                "wpId": 20,
                "wpName": "ne_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["top_right_corner"],
                "body": cornerResize(90)
            },
            {
                "name": "nw-resize",
                "wpId": 21,
                "wpName": "nw_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["top_left_corner"],
                "body": cornerResize(0)
            },
            {
                "name": "se-resize",
                "wpId": 23,
                "wpName": "se_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["bottom_right_corner"],
                "body": cornerResize(180)
            },
            {
                "name": "sw-resize",
                "wpId": 24,
                "wpName": "sw_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["bottom_left_corner"],
                "body": cornerResize(270)
            },
            {
                "name": "ew-resize",
                "wpId": 26,
                "wpName": "ew_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["sb_h_double_arrow", "size_hor", "h_double_arrow"],
                "body": _rotPoly(axisPts, 0, 1)
            },
            {
                "name": "ns-resize",
                "wpId": 27,
                "wpName": "ns_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["sb_v_double_arrow", "size_ver", "v_double_arrow"],
                "body": _rotPoly(axisPts, 90, 1)
            },
            {
                "name": "nesw-resize",
                "wpId": 28,
                "wpName": "nesw_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["size_bdiag", "fd_double_arrow"],
                "body": _rotPoly(axisPts, -45, 1.06)
            },
            {
                "name": "nwse-resize",
                "wpId": 29,
                "wpName": "nwse_resize",
                "group": "resize",
                "hx": 12,
                "hy": 12,
                "aliases": ["size_fdiag", "bd_double_arrow"],
                "body": _rotPoly(axisPts, 45, 1.06)
            },

            // ── 6. Split, scroll and zoom (5) ───────────────────────────────
            {
                "name": "col-resize",
                "wpId": 30,
                "wpName": "col_resize",
                "group": "split-zoom",
                "hx": 12,
                "hy": 12,
                "aliases": ["split_h"],
                "body": _rotPoly(splitPts, 0, 1)
            },
            {
                "name": "row-resize",
                "wpId": 31,
                "wpName": "row_resize",
                "group": "split-zoom",
                "hx": 12,
                "hy": 12,
                "aliases": ["split_v"],
                "body": _rotPoly(splitPts, 90, 1)
            },
            {
                "name": "all-scroll",
                "wpId": 32,
                "wpName": "all_scroll",
                "group": "split-zoom",
                "hx": 12,
                "hy": 12,
                "aliases": ["all-scroll"],
                "body": allScrollPath,
                "pip": {
                    "cx": 12,
                    "cy": 12,
                    "r": 1.15,
                    "role": "focus"
                }
            },
            {
                "name": "zoom-in",
                "wpId": 33,
                "wpName": "zoom_in",
                "group": "split-zoom",
                "hx": 10,
                "hy": 10,
                "aliases": ["zoom-in"],
                "body": zoomBody,
                "lens": {
                    "cx": 10,
                    "cy": 10,
                    "r": 4.6,
                    "role": "focus",
                    "glyph": "M10 7.4V12.6M7.4 10H12.6",
                    "glyphWidth": 1.55
                }
            },
            {
                "name": "zoom-out",
                "wpId": 34,
                "wpName": "zoom_out",
                "group": "split-zoom",
                "hx": 10,
                "hy": 10,
                "aliases": ["zoom-out"],
                "body": zoomBody,
                "lens": {
                    "cx": 10,
                    "cy": 10,
                    "r": 4.6,
                    "role": "focus",
                    "glyph": "M7.4 10H12.6",
                    "glyphWidth": 1.55
                }
            }
        ];
    }
}
