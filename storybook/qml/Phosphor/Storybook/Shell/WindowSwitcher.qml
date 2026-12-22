// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The window switcher of Alt+Tab: one row with a picture of each window.
//
// The windows are in the order of their last use, so the first Tab selects the window before this
// one. The user holds Alt, moves with Tab and Shift+Tab, and releases Alt to open the window. The
// title of the selected window is the only text.
//
// The icon of the app is in a corner of each picture. Thus the user sees which windows are of one
// app. A window that needs the user has a red dot. A minimized window has its last picture, dim.
// The row never becomes a grid. When the windows do not fit, it scrolls to the selected window.
Rectangle {
    id: root

    property int current: 1
    // The most width that the switcher gets. The shell gives the width of the screen, less a margin.
    property real room: 1060
    // Each window: { kind, look, title, urgent?, minimized? }, with the last used window first.
    // `kind` and `look` select the sample picture and the sample icon.
    property var windows: [
        {
            "kind": "editor",
            "title": "Shell.qml"
        },
        {
            "kind": "browser",
            "title": "Phosphor design language"
        },
        {
            "kind": "terminal",
            "title": "ctest --preset standalone"
        },
        {
            "kind": "browser",
            "look": 2,
            "title": "Qt Quick documentation"
        },
        {
            "kind": "chat",
            "title": "Maya",
            "urgent": true
        }
    ]

    readonly property real _cell: 184
    readonly property int _at: Math.max(0, Math.min(current, windows.length - 1))

    signal picked(int index)

    // Moves the row so that the selected window shows.
    function _reveal() {
        const middle = (_at + 0.5) * _cell + _at * strip.spacing - view.width / 2;
        view.contentX = Math.max(0, Math.min(view.contentWidth - view.width, middle));
    }

    on_AtChanged: _reveal()
    Component.onCompleted: _reveal()

    // One window has space for a title that is longer than its picture.
    implicitWidth: Math.max(view.width, Math.min(360, room - 2 * Metrics.padCard)) + 2 * Metrics.padCard
    implicitHeight: content.implicitHeight + 2 * Metrics.padCard
    radius: Metrics.radiusSurface
    color: Theme.shellSurface
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Accessible.role: Accessible.List
    Accessible.name: "Windows"

    Column {
        id: content

        x: Metrics.padCard
        y: Metrics.padCard
        width: parent.width - 2 * Metrics.padCard
        spacing: Metrics.gapLoose

        Flickable {
            id: view

            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(contentWidth, root.room - 2 * Metrics.padCard)
            height: strip.height
            contentWidth: strip.width
            contentHeight: height
            interactive: contentWidth > width + 1
            boundsBehavior: Flickable.StopAtBounds
            clip: interactive
            onWidthChanged: root._reveal()
            onContentWidthChanged: root._reveal()

            Behavior on contentX {
                enabled: !Session.capture && !view.dragging

                FlowSpring {}
            }

            Row {
                id: strip

                spacing: Metrics.gap

                Repeater {
                    model: root.windows

                    // The selected window has the tint of the current row and the accent edge.
                    Rectangle {
                        id: cell

                        required property var modelData
                        required property int index
                        readonly property bool isCurrent: index === root._at
                        readonly property bool isMinimized: modelData.minimized === true

                        function pick() {
                            root.current = index;
                            root.picked(index);
                        }

                        width: root._cell
                        height: 124
                        radius: Metrics.radiusCard
                        color: isCurrent ? Theme.selected : pointer.hovered ? Theme.hover : "transparent"
                        border.width: isCurrent ? Metrics.focusWidth : 0
                        border.color: Theme.accent
                        scale: press.pressed ? Metrics.pressScale : 1

                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.title + (isMinimized ? ", minimized" : "") + (modelData.urgent === true ? ", needs you" : "")
                        Accessible.selected: isCurrent
                        Accessible.onPressAction: pick()

                        Behavior on color {
                            Tint {}
                        }
                        Behavior on scale {
                            SnapSpring {
                                epsilon: 0.002
                            }
                        }

                        WindowPicture {
                            anchors.fill: parent
                            anchors.margins: Metrics.space8
                            kind: cell.modelData.kind
                            look: cell.modelData.look ?? 0
                            opacity: cell.isMinimized ? 0.35 : 1
                        }

                        // The icon stands over the edge of the picture, so that a dark icon shows on a
                        // dark window. It stays bright when the window is minimized.
                        AppIconSample {
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            anchors.margins: Metrics.space4
                            kind: cell.modelData.kind
                            size: 32
                        }

                        Badge {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: Metrics.space4
                            shown: cell.modelData.urgent === true
                        }

                        HoverHandler {
                            id: pointer
                        }

                        TapHandler {
                            id: press

                            onTapped: cell.pick()
                        }
                    }
                }
            }
        }

        // A title that is too long ends with three dots.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.windows[root._at]?.title ?? ""
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textHeading
            font.weight: Metrics.weightStrong
        }
    }
}
