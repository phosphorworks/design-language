// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Placement

// The canvas for a template of a scrolling strip. The frame is the screen, and the columns start
// at its left edge. A strip that is wider than the screen continues past the frame: position
// shows which columns are on the screen at the start.
//
// A column is { w, tabbed }, with the width as a share of the screen. The number in a column is
// its width. The icon in its corner shows how it holds its windows: one above the other, or as
// tabs.
Item {
    id: root

    property var columns: []
    property int selected: -1
    // A strip that goes down the screen: the columns are rows, and the strip continues below the
    // frame.
    property bool vertical: false

    signal picked(int index)
    signal changed(var columns)

    readonly property real gap: Metrics.space8
    readonly property rect frame: vertical ? Qt.rect(Math.round((width - _frameWidth) / 2), 96, _frameWidth, _frameHeight) : Qt.rect(Metrics.space20, (height - _frameHeight) / 2 + 24, _frameWidth, _frameHeight)
    readonly property real _frameWidth: vertical ? Math.round(_frameHeight * 16 / 9) : Math.round(width * 0.62)
    readonly property real _frameHeight: vertical ? Math.round(height * 0.5) : Math.round(_frameWidth * 9 / 16)
    // The length of the screen along the strip.
    readonly property real _along: vertical ? frame.height : frame.width
    readonly property var _starts: {
        const starts = [];
        let at = 0;
        for (const column of columns) {
            starts.push(at);
            at += column.w;
        }
        return starts;
    }

    // The end of the strip, as a share of the screen.
    readonly property real _end: Math.max(1, columns.length > 0 ? _starts[columns.length - 1] + columns[columns.length - 1].w : 1)

    function _set(index, change) {
        const next = columns.slice();
        next[index] = Object.assign({}, next[index], change);
        changed(next);
    }

    function _move(index, by) {
        const to = index + by;
        if (to < 0 || to >= columns.length)
            return;
        const next = columns.slice();
        const column = next.splice(index, 1)[0];
        next.splice(to, 0, column);
        changed(next);
        picked(to);
    }

    function _act(index, id) {
        if (id === "start")
            _move(index, -1);
        else if (id === "end")
            _move(index, 1);
        else if (id === "mode")
            _set(index, {
                "tabbed": !columns[index].tabbed
            });
        else if (id === "remove") {
            changed(columns.filter((column, at) => at !== index));
            picked(-1);
        }
    }

    TapHandler {
        onTapped: root.picked(-1)
    }

    // The screen.
    Rectangle {
        x: root.frame.x
        y: root.frame.y
        width: root.frame.width
        height: root.frame.height
        radius: Metrics.radiusControl
        color: Theme.tint(Theme.surface, 0.35)
        border.width: Metrics.lineWidth
        border.color: Theme.tint(Theme.text, 0.4)
    }

    Icon {
        x: root.frame.x + Metrics.space4
        y: root.frame.y - height - Metrics.space6
        name: "screen"
        size: Metrics.iconSmall
        color: Theme.muted
    }

    Loader {
        x: root.frame.x
        y: root.frame.y
        width: root.frame.width
        height: root.frame.height
        active: root.columns.length === 0

        sourceComponent: EmptyState {
            iconName: "scrolling"
            text: "No columns"

            Button {
                text: "Add a column"
                icon.name: "plus"
            }
        }
    }

    Repeater {
        model: root.columns.length

        ZoneFrame {
            id: column

            required property int index
            readonly property var entry: root.columns[index] ?? ({})
            readonly property bool picked: index === root.selected
            // A column that starts past the edge of the screen is not on the screen at the start.
            readonly property bool later: root._starts[index] >= 0.999

            readonly property rect place: root.vertical ? PlacementSamples.frame([0, root._starts[index], 1, entry.w], root.frame.width, root.frame.height, 1, root._end) : PlacementSamples.frame([root._starts[index], 0, entry.w, 1], root.frame.width, root.frame.height, root._end)

            x: root.frame.x + place.x
            y: root.frame.y + place.y
            width: place.width
            height: place.height
            label: Math.round(entry.w * 100) + "%"
            active: picked
            opacity: later ? 0.5 : 1

            TapHandler {
                onTapped: root.picked(column.index)
            }

            Icon {
                x: Metrics.space12
                y: Metrics.space12
                name: column.entry.tabbed ? "tabs" : "layers"
                size: Metrics.iconSmall
                color: column.picked ? Theme.accent : Theme.muted
            }

            // The divider after the column. It changes the width of this column only.
            Loader {
                x: root.vertical ? (parent.width - width) / 2 : parent.width - width / 2 + root.gap / 2
                y: root.vertical ? parent.height - height / 2 + root.gap / 2 : (parent.height - height) / 2
                active: column.picked

                sourceComponent: SplitHandle {
                    orientation: root.vertical ? Qt.Horizontal : Qt.Vertical
                    label: "Size of column " + (column.index + 1)
                    onMoved: delta => root._set(column.index, {
                            "w": Math.max(0.1, Math.min(1, column.entry.w + delta / root._along))
                        })
                    onNudged: direction => root._set(column.index, {
                            "w": Math.max(0.1, Math.min(1, column.entry.w + direction * 0.01))
                        })
                }
            }

            // The actions of the column. In a strip that goes down the screen, a row is short, so
            // the actions are at its right end and not below its number.
            Loader {
                x: root.vertical ? parent.width - width - Metrics.space12 : (parent.width - width) / 2
                y: root.vertical ? (parent.height - height) / 2 : parent.height - height - Metrics.space12
                active: column.picked

                sourceComponent: ZoneTools {
                    tools: [
                        {
                            "id": "start",
                            "icon": root.vertical ? "chevronUp" : "chevronLeft",
                            "text": "Move toward the start"
                        },
                        {
                            "id": "end",
                            "icon": root.vertical ? "chevronDown" : "chevronRight",
                            "text": "Move toward the end"
                        },
                        {
                            "line": true
                        },
                        {
                            "id": "mode",
                            "icon": column.entry.tabbed ? "layers" : "tabs",
                            "text": column.entry.tabbed ? "Put the windows one above the other" : "Show the windows as tabs"
                        },
                        {
                            "id": "remove",
                            "icon": "trash",
                            "text": "Remove the column"
                        }
                    ]
                    onPicked: id => root._act(column.index, id)
                }
            }
        }
    }
}
