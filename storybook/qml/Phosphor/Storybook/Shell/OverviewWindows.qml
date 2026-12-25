// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design
import Phosphor.Storybook.Placement

// The windows of the selected workspace, large enough to read their titles. The shell shows the live windows, and
// this sample draws them.
//
// A press opens a window. The context menu moves it to a workspace or to a zone with no drag. An empty zone is a
// quiet frame with its number, and a press on it puts the selected window there. A window with tabs shows their
// names. The strip of the scrolling mode is wider than the screen, so the user moves it.
//
// A window that wants attention has a red dot in its title bar. A window behind a tab has it on the tab.
T.Control {
    id: root

    property var windows: [] // from SamplePlacement.place()
    property var zones: [] // the zones of the layout, each as [x, y, w, h]
    property string mode: "tiling"
    property int selected: 0
    // The zone below the window that the user moves. A value below 0 is no zone.
    property int zoneAt: -1

    // The part of the strip in view, from 0 to 1.
    readonly property bool scrolls: strip.contentWidth > strip.width + 1
    readonly property real viewStart: strip.contentX / Math.max(1, strip.contentWidth)
    readonly property real viewEnd: (strip.contentX + strip.width) / Math.max(1, strip.contentWidth)
    // The windows of the strip that want attention. `from` and `to` are the edges of the part that has the dot.
    // That part is the corner of the window, or the full window when the dot is on a tab.
    readonly property var marks: !scrolls ? [] : [].concat(...windows.map(window => {
        const place = _place(window), end = place.x + place.width, size = strip.contentWidth, found = [];
        if (window.urgent === true)
            found.push({
                "title": window.title,
                "from": (end - Metrics.space12 - Metrics.space8) / size,
                "to": (end - Metrics.space12) / size
            });
        (window.tabs ?? []).filter(tab => tab.urgent === true).forEach(tab => found.push({
                "title": tab.title,
                "from": place.x / size,
                "to": end / size
            }));
        return found;
    }))

    // False while a press only closes a menu above. A MouseArea does not keep a press from a TapHandler below it.
    property bool takesPress: true

    signal opened(int index)
    signal menuAsked(int index, point position)
    signal filled(int zone)

    readonly property real _end: Math.max(1, ...windows.map(box => box.x + box.w))
    property bool _ready: false

    function _place(box: var): rect {
        return PlacementSamples.frame([box.x, box.y, box.w, box.h], width, height, _end);
    }

    // The middle of the selected window.
    function middle(): point {
        const box = windows[selected];
        if (!box || box.floating)
            return Qt.point(width / 2, height / 2);
        const place = _place(box);
        return Qt.point(place.x + place.width / 2 - strip.contentX, place.y + place.height / 3);
    }

    function reveal() {
        const box = windows[selected];
        if (!box || box.floating || !scrolls)
            return;
        const place = _place(box);
        const left = place.x - Metrics.space8, right = place.x + place.width + Metrics.space8;
        if (left < strip.contentX)
            strip.contentX = left;
        else if (right > strip.contentX + strip.width)
            strip.contentX = right - strip.width;
    }

    activeFocusOnTab: true
    onSelectedChanged: reveal()
    onWidthChanged: reveal()
    onWindowsChanged: Qt.callLater(reveal)
    Component.onCompleted: {
        reveal();
        Qt.callLater(() => root._ready = !Session.capture);
    }

    Accessible.role: Accessible.List
    Accessible.name: "Windows"
    Accessible.description: {
        const window = windows[selected];
        return !window ? "" : window.asks ? window.title + ", needs attention" : window.title;
    }

    contentItem: Flickable {
        id: strip

        contentWidth: root._end * width
        contentHeight: height
        interactive: root.scrolls
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Behavior on contentX {
            enabled: root._ready && !strip.dragging && !strip.flicking

            FlowSpring {}
        }

        Repeater {
            model: root.zones

            T.AbstractButton {
                id: zone

                required property var modelData
                required property int index
                readonly property rect place: PlacementSamples.frame(modelData, root.width, root.height)

                visible: !root.windows.some(window => window.zone === index)
                x: place.x
                y: place.y
                width: place.width
                height: place.height
                focusPolicy: Qt.NoFocus
                onClicked: root.filled(index)

                Accessible.name: "Zone " + (index + 1) + ", empty"
                Accessible.description: "Puts the selected window here"

                background: ZoneFrame {
                    radius: Metrics.radiusControl
                    label: zone.index + 1

                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: zone.hovered ? Theme.hover : "transparent"

                        Behavior on color {
                            Tint {}
                        }
                    }
                }
            }
        }

        Repeater {
            model: root.windows

            WindowFrame {
                id: frame

                required property var modelData
                required property int index
                readonly property rect place: root._place(modelData)
                readonly property var tabs: modelData.tabs ?? []

                objectName: "window"
                visible: !modelData.floating && x + width > strip.contentX && x < strip.contentX + strip.width
                x: place.x
                y: place.y
                width: place.width
                height: place.height
                // A window that floats comes to the front when the user selects it.
                z: index === root.selected ? 1 : 0
                radius: Metrics.radiusControl
                icon: modelData.icon
                // Some renderers do not clip an icon that is past the edge of the strip.
                art: x + Metrics.padCard + Metrics.iconSmall > strip.contentX ? null : noIcon
                title: modelData.title
                focused: index === root.selected
                buttons: false

                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.title
                Accessible.description: modelData.urgent === true ? "Needs attention" : ""
                Accessible.selected: focused

                Behavior on x {
                    enabled: root._ready

                    FlowSpring {}
                }
                Behavior on y {
                    enabled: root._ready

                    FlowSpring {}
                }
                Behavior on width {
                    enabled: root._ready

                    FlowSpring {}
                }
                Behavior on height {
                    enabled: root._ready

                    FlowSpring {}
                }

                // The cursor of the arrow keys.
                Rectangle {
                    parent: frame
                    anchors.fill: parent
                    anchors.margins: frame.border.width + Metrics.space2
                    visible: frame.focused && root.visualFocus
                    radius: frame.radius - anchors.margins
                    color: "transparent"
                    border.width: Metrics.focusWidth
                    border.color: Theme.focus
                }

                // On the frame and not in its content, so it is in the title bar.
                Badge {
                    parent: frame
                    z: 1
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Metrics.space12
                    visible: frame.modelData.urgent === true
                }

                Rectangle {
                    id: tabBar

                    visible: frame.tabs.length > 0
                    width: parent.width
                    height: visible ? 26 : 0
                    color: Theme.sidebar

                    Row {
                        x: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Chip {
                            text: frame.modelData.title
                            tone: "accent"
                        }

                        Repeater {
                            model: frame.tabs

                            Chip {
                                id: tab

                                required property var modelData

                                text: modelData.title

                                Accessible.description: modelData.urgent === true ? "Needs attention" : ""

                                // At the corner, as on an app in the dock.
                                Badge {
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.margins: -Metrics.space2
                                    visible: tab.modelData.urgent === true
                                }
                            }
                        }
                    }
                }

                // Some lines in the place of the live picture.
                Item {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: tabBar.bottom
                    anchors.bottom: parent.bottom
                    anchors.margins: Metrics.space10

                    Rectangle {
                        id: list

                        visible: ["edit", "folder", "chat"].includes(frame.modelData.icon)
                        width: visible ? Math.min(72, parent.width * 0.24) : 0
                        height: parent.height
                        radius: Metrics.radiusInner
                        color: Theme.sidebar
                    }

                    Column {
                        anchors.left: list.right
                        anchors.leftMargin: list.visible ? Metrics.space8 : 0
                        anchors.right: parent.right
                        spacing: Metrics.space6

                        Repeater {
                            model: [0.52, 0.88, 0.74, 0.94, 0.62, 0.8]

                            Rectangle {
                                required property real modelData

                                width: parent.width * modelData
                                height: Metrics.space6
                                radius: Metrics.space2
                                color: Theme.track
                            }
                        }
                    }
                }

                TapHandler {
                    enabled: root.takesPress
                    onTapped: root.opened(frame.index)
                }
                TapHandler {
                    enabled: root.takesPress
                    acceptedButtons: Qt.RightButton
                    onTapped: point => root.menuAsked(frame.index, root.mapFromItem(null, point.scenePosition))
                }
            }
        }

        // The zones of the layout, while the user moves a window.
        Repeater {
            model: root.zoneAt >= 0 ? root.zones : []

            ZoneFrame {
                required property var modelData
                required property int index
                readonly property rect place: PlacementSamples.frame(modelData, root.width, root.height)

                x: place.x
                y: place.y
                z: 2
                width: place.width
                height: place.height
                radius: Metrics.radiusControl
                label: index + 1
                active: index === root.zoneAt
            }
        }
    }

    Component {
        id: noIcon

        Item {}
    }
}
