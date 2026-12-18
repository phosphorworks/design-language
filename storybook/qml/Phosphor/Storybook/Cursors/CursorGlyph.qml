// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import Phosphor.Design

// Vector renderer for one Phosphor cursor shape on its 24-unit canonical grid.
//
// Uses two-pass stroke-then-fill layering so the outer rim never intrudes into the dark or light
// cursor body. Animated shapes step across 12 frames to match XCursor frame export.
Item {
    id: root

    property string name: "default"
    property string variant: Theme.dark ? "dark" : "light"
    property real size: 24
    property bool showHotspot: false
    property bool showGrid: false
    property bool animate: true
    property int frameIndex: -1

    readonly property var _spec: CursorShapes.byName(name)
    readonly property var _pal: CursorShapes.palette(variant)
    readonly property real _scale: size / CursorShapes.gridSize
    readonly property bool _hasBody: Boolean(_spec.body && _spec.body.length > 0)
    readonly property bool _hasDetail: Boolean(_spec.detail && _spec.detail.length > 0)
    readonly property bool _hasBadge: _spec.badge !== undefined
    readonly property bool _hasSpinner: _spec.spinner !== undefined
    readonly property bool _hasLens: _spec.lens !== undefined
    readonly property bool _hasPip: _spec.pip !== undefined
    readonly property bool _hasProhibited: _spec.prohibited !== undefined
    readonly property int _activeFrame: frameIndex >= 0 ? (frameIndex % CursorShapes.animFrames) : _tickFrame
    readonly property real _spinnerAngle: -90 + _activeFrame * (360 / CursorShapes.animFrames)

    property int _tickFrame: 0

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    onVariantChanged: if (gridCanvas.visible)
        gridCanvas.requestPaint()

    Timer {
        interval: Math.max(16, CursorShapes.animFrameDelayMs * Motion.slow)
        repeat: true
        running: root.visible && root._hasSpinner && root.animate && root.frameIndex < 0 && !Session.capture
        onTriggered: root._tickFrame = (root._tickFrame + 1) % CursorShapes.animFrames
    }

    // Optional 24 by 24 pixel grid for magnified loupe inspection.
    Canvas {
        id: gridCanvas

        anchors.fill: parent
        visible: root.showGrid
        onVisibleChanged: if (visible)
            requestPaint()
        onWidthChanged: if (visible)
            requestPaint()
        onHeightChanged: if (visible)
            requestPaint()
        onPaint: {
            if (width <= 0 || height <= 0)
                return;
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const step = width / CursorShapes.gridSize;
            ctx.lineWidth = 1;
            for (let i = 0; i <= CursorShapes.gridSize; ++i) {
                const pos = Math.round(i * step) + 0.5;
                ctx.strokeStyle = (i % 6 === 0) ? Theme.tint(root._pal.rim, 0.20) : Theme.tint(root._pal.rim, 0.08);
                ctx.beginPath();
                ctx.moveTo(pos, 0);
                ctx.lineTo(pos, height);
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(0, pos);
                ctx.lineTo(width, pos);
                ctx.stroke();
            }
        }
    }

    // Primary vector layers scaled cleanly from the 24-unit grid.
    Shape {
        id: vectorLayer

        width: CursorShapes.gridSize
        height: CursorShapes.gridSize
        scale: root._scale
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        antialiasing: true

        // 1. Body outer rim (paint-order stroke pass).
        ShapePath {
            strokeColor: root._hasBody ? root._pal.rim : "transparent"
            fillColor: root._hasBody ? root._pal.rim : "transparent"
            strokeWidth: 2.5
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: root._hasBody ? root._spec.body : ""
            }
        }

        // 2. Body solid fill (sharp interior geometry).
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasBody ? root._pal.body : "transparent"

            PathSvg {
                path: root._hasBody ? root._spec.body : ""
            }
        }

        // 3. Subtle inner creases on articulated hands.
        ShapePath {
            strokeColor: root._hasDetail ? root._pal.detail : "transparent"
            fillColor: "transparent"
            strokeWidth: 0.75
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: root._hasDetail ? root._spec.detail : ""
            }
        }

        // 4. Translucent lens interior for zoom-in and zoom-out.
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasLens ? root._pal.lensBg : "transparent"

            PathSvg {
                path: root._hasLens ? CursorShapes.circlePath(root._spec.lens.cx, root._spec.lens.cy, root._spec.lens.r) : ""
            }
        }

        // 5. Lens semantic glyph (+ or -).
        ShapePath {
            strokeColor: root._hasLens ? CursorShapes.roleColor(root._pal, root._spec.lens.role) : "transparent"
            fillColor: "transparent"
            strokeWidth: root._hasLens ? root._spec.lens.glyphWidth : 1.5
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: root._hasLens ? root._spec.lens.glyph : ""
            }
        }

        // 6. Precision center pip for crosshair and all-scroll.
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasPip ? CursorShapes.roleColor(root._pal, root._spec.pip.role) : "transparent"

            PathSvg {
                path: root._hasPip ? CursorShapes.circlePath(root._spec.pip.cx, root._spec.pip.cy, root._spec.pip.r) : ""
            }
        }

        // 7. Standalone prohibited ring and diagonal bar for not-allowed.
        ShapePath {
            strokeColor: root._hasProhibited ? root._pal.danger : "transparent"
            fillColor: "transparent"
            strokeWidth: root._hasProhibited ? root._spec.prohibited.strokeWidth : 2.0
            capStyle: ShapePath.RoundCap

            PathSvg {
                path: root._hasProhibited ? CursorShapes.circlePath(root._spec.prohibited.cx, root._spec.prohibited.cy, root._spec.prohibited.r) + "M7.9 7.9L16.1 16.1" : ""
            }
        }

        // 8. Badge outer rim (circle or rounded rectangle).
        ShapePath {
            strokeColor: root._hasBadge ? root._pal.rim : "transparent"
            fillColor: root._hasBadge ? root._pal.rim : "transparent"
            strokeWidth: 2.3
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: {
                    if (!root._hasBadge)
                        return "";
                    const b = root._spec.badge;
                    return b.kind === "rect" ? CursorShapes.roundedRectPath(b.x, b.y, b.w, b.h, b.r) : CursorShapes.circlePath(b.cx, b.cy, b.r);
                }
            }
        }

        // 9. Badge semantic fill.
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasBadge ? CursorShapes.roleColor(root._pal, root._spec.badge.role) : "transparent"

            PathSvg {
                path: {
                    if (!root._hasBadge)
                        return "";
                    const b = root._spec.badge;
                    return b.kind === "rect" ? CursorShapes.roundedRectPath(b.x, b.y, b.w, b.h, b.r) : CursorShapes.circlePath(b.cx, b.cy, b.r);
                }
            }
        }

        // 10. Badge glyph stroke in contrasting ink.
        ShapePath {
            strokeColor: root._hasBadge && root._spec.badge.glyphStroke ? root._pal.ink : "transparent"
            fillColor: root._hasBadge && !root._spec.badge.glyphStroke ? root._pal.ink : "transparent"
            strokeWidth: root._hasBadge && root._spec.badge.glyphWidth ? root._spec.badge.glyphWidth : 1.35
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root._hasBadge ? root._spec.badge.glyph : ""
            }
        }

        // 11. Optional badge dot (used by help and dnd-ask question marks).
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasBadge && root._spec.badge.dot ? root._pal.ink : "transparent"

            PathSvg {
                path: {
                    if (!root._hasBadge || !root._spec.badge.dot)
                        return "";
                    const d = root._spec.badge.dot;
                    return CursorShapes.circlePath(d[0], d[1], d[2]);
                }
            }
        }

        // 12. Orbital spinner outer rim housing.
        ShapePath {
            strokeColor: root._hasSpinner ? root._pal.rim : "transparent"
            fillColor: root._hasSpinner ? root._pal.rim : "transparent"
            strokeWidth: 2.4

            PathSvg {
                path: root._hasSpinner ? CursorShapes.circlePath(root._spec.spinner.cx, root._spec.spinner.cy, root._spec.spinner.outerR) : ""
            }
        }

        // 13. Orbital spinner dark or light body housing.
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasSpinner ? root._pal.body : "transparent"

            PathSvg {
                path: root._hasSpinner ? CursorShapes.circlePath(root._spec.spinner.cx, root._spec.spinner.cy, root._spec.spinner.outerR) : ""
            }
        }

        // 14. Orbital spinner subtle circular track.
        ShapePath {
            strokeColor: root._hasSpinner ? root._pal.track : "transparent"
            fillColor: "transparent"
            strokeWidth: root._hasSpinner ? root._spec.spinner.arcWidth : 1.5

            PathSvg {
                path: root._hasSpinner ? CursorShapes.circlePath(root._spec.spinner.cx, root._spec.spinner.cy, root._spec.spinner.arcR) : ""
            }
        }

        // 15. Orbital spinner active cyan phosphor arc.
        ShapePath {
            strokeColor: root._hasSpinner ? root._pal.focus : "transparent"
            fillColor: "transparent"
            strokeWidth: root._hasSpinner ? root._spec.spinner.arcWidth : 1.5
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: root._hasSpinner ? root._spec.spinner.cx : 12
                centerY: root._hasSpinner ? root._spec.spinner.cy : 12
                radiusX: root._hasSpinner ? root._spec.spinner.arcR : 1
                radiusY: root._hasSpinner ? root._spec.spinner.arcR : 1
                startAngle: root._spinnerAngle
                sweepAngle: root._hasSpinner ? root._spec.spinner.sweep : 0
            }
        }

        // 16. Orbital spinner center core dot (present on wait).
        ShapePath {
            strokeColor: "transparent"
            fillColor: root._hasSpinner && root._spec.spinner.coreR > 0 ? root._pal.focus : "transparent"

            PathSvg {
                path: root._hasSpinner && root._spec.spinner.coreR > 0 ? CursorShapes.circlePath(root._spec.spinner.cx, root._spec.spinner.cy, root._spec.spinner.coreR) : ""
            }
        }
    }

    // Optional hotspot crosshair overlay anchored at the exact canonical (hx, hy) pixel.
    Item {
        id: hotspotOverlay

        anchors.fill: parent
        visible: root.showHotspot

        readonly property real px: root._spec.hx * root._scale
        readonly property real py: root._spec.hy * root._scale

        Rectangle {
            x: Math.round(hotspotOverlay.px)
            y: 0
            width: 1
            height: parent.height
            color: Theme.tint(Theme.danger, 0.72)
        }

        Rectangle {
            x: 0
            y: Math.round(hotspotOverlay.py)
            width: parent.width
            height: 1
            color: Theme.tint(Theme.danger, 0.72)
        }

        Rectangle {
            x: Math.round(hotspotOverlay.px - width / 2)
            y: Math.round(hotspotOverlay.py - height / 2)
            width: Math.max(7, Math.round(2.4 * root._scale))
            height: width
            radius: width / 2
            color: "transparent"
            border.width: Math.max(1.5, Math.min(2.5, root._scale * 0.55))
            border.color: Theme.danger
        }

        Rectangle {
            x: Math.round(hotspotOverlay.px - 1.5)
            y: Math.round(hotspotOverlay.py - 1.5)
            width: 3
            height: 3
            radius: 1.5
            color: Theme.palettes.light.card
        }
    }
}
