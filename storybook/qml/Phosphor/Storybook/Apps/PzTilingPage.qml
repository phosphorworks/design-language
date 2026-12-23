// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The General tab of Tiling. The picture above the group shows the result
// and changes with each control.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant

    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]
    // The values of the rows below the picture.
    property real main: variant === "changed" ? 60 : 50
    property int mainCount: 1
    property int count: 5
    readonly property var windows: variant === "parameters" ? _dwindle() : _mainAndStack()

    // Each window takes a part of the free area, at the left and at the top in turn.
    function _dwindle(): var {
        const list = [];
        let area = {
            "x": 0,
            "y": 0,
            "w": 1,
            "h": 1
        };
        for (let i = 0; i < count; ++i) {
            const part = i === count - 1 ? 1 : main / 100;
            const wide = i % 2 === 0;
            list.push({
                "x": area.x,
                "y": area.y,
                "w": wide ? area.w * part : area.w,
                "h": wide ? area.h : area.h * part,
                "focused": i === 0
            });
            area = wide ? {
                "x": area.x + area.w * part,
                "y": area.y,
                "w": area.w * (1 - part),
                "h": area.h
            } : {
                "x": area.x,
                "y": area.y + area.h * part,
                "w": area.w,
                "h": area.h * (1 - part)
            };
        }
        return list;
    }

    function _mainAndStack(): var {
        const inMain = Math.min(mainCount, count);
        const others = count - inMain;
        const width = others > 0 ? main / 100 : 1;
        const list = [];
        for (let i = 0; i < inMain; ++i)
            list.push({
                "x": 0,
                "y": i / inMain,
                "w": width,
                "h": 1 / inMain,
                "focused": i === 0
            });
        for (let i = 0; i < others; ++i)
            list.push({
                "x": width,
                "y": i / others,
                "w": 1 - width,
                "h": 1 / others
            });
        return list;
    }

    spacing: Metrics.space20

    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 168
        radius: Metrics.radiusCard
        color: Theme.field

        LayoutPreview {
            anchors.centerIn: parent
            width: 256
            height: 144
            windows: root.windows
        }
    }

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "tiling-general"
        variant: root.variant
        modules: root.modules
        modes: root.modes
        onEdited: (setting, value) => {
            if (setting === "Size of the main area")
                root.main = value;
            else if (setting === "Windows in the main area")
                root.mainCount = value;
            else if (setting === "Most windows")
                root.count = value;
        }
    }
}
