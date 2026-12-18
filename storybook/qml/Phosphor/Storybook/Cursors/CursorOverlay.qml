// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// Live Phosphor cursor follower anchored at the active shape hotspot.
//
// Interactive stories place this overlay above their content and hide the system pointer inside
// hover zones with Qt.BlankCursor so hovering previews the custom cursor live.
Item {
    id: root

    property bool active: false
    property string cursorName: "default"
    property string variant: "dark"
    property real cursorSize: 32
    property real pointerX: 0
    property real pointerY: 0

    readonly property var _spec: CursorShapes.byName(cursorName)
    readonly property real _scale: cursorSize / CursorShapes.gridSize

    visible: active && !Session.capture
    z: 100

    CursorGlyph {
        name: root.cursorName
        variant: root.variant
        size: root.cursorSize
        x: Math.round(root.pointerX - root._spec.hx * root._scale)
        y: Math.round(root.pointerY - root._spec.hy * root._scale)
    }
}
