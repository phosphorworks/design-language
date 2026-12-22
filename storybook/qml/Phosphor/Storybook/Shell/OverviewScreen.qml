// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The overview: a view that covers the full screen below the bar. It has the workspaces in one row,
// each as a small picture of its windows, and the placement mode of the current workspace.
//
// The workspaces are dynamic, so the row has no button that adds or removes one. The row never
// becomes a grid. When the pictures do not fit, the row scrolls, and the bar below it shows the part
// that the screen shows.
//
// A picture shows the real layout, so the user finds a window by its position. The current
// workspace has the selection tint. The focused window has the accent edge. A workspace shows its
// name only when the user gave it a name. When the mode changes, the windows in the picture move
// to their new positions.
//
// The overview has no title, no second list of the same windows and no key hints.
//
// The actions of the current workspace are next to the mode: each mode has the actions that
// change its windows. An action is for the workspace or for the window that has the focus, which
// the picture shows with the accent edge. "off" is a workspace where the windows float.
Item {
    id: root

    property int current: 0
    property string mode: "tiling" // snapping, tiling, scrolling, off
    // The space at the top that the bar takes.
    property real barSpace: Metrics.barHeight + 2 * Metrics.surfaceGap
    // Optional project session chip, active tag chips and drag preview.
    property string project
    property list<string> activeTags
    property int renamingWorkspace: -1
    property string draggingWindow
    property bool draggingAsTab: false
    property int dropTarget: -1
    readonly property var actions: ({
            "snapping": [["zones", "Snap all"], ["edit", "Edit the layout"]],
            "tiling": [["sync", "Arrange again"], ["star", "Make it the main window"]],
            "scrolling": [["fullscreen", "Fill the column"], ["scrolling", "Same width"]],
            "off": []
        })
    // Each workspace: { name, windows, mode? }. See LayoutPreview for a window.
    property var workspaces: SamplePlacement.workspaces

    signal picked(int index)
    signal dismissed

    // The pictures share the width of the screen. A picture is never too small to read.
    readonly property real _room: width - 2 * Metrics.pageMargin
    readonly property real _card: Math.max(160, Math.min(380, Math.floor((_room - (workspaces.length - 1) * Metrics.gapLoose) / Math.max(1, workspaces.length))))
    readonly property bool _named: workspaces.some((workspace, index) => (workspace.name ?? "") !== "" || index === renamingWorkspace)

    // The positions of the windows in a mode, for a small picture.
    function arrange(windows: var, mode: string): var {
        return SamplePlacement.arrange(windows, mode);
    }

    // Moves the row so that the current workspace shows.
    function _reveal() {
        const left = current * (_card + Metrics.gapLoose);
        const middle = left + _card / 2 - strip.width / 2;
        strip.contentX = Math.max(0, Math.min(strip.contentWidth - strip.width, middle));
    }

    implicitWidth: 1180
    implicitHeight: 560
    onCurrentChanged: _reveal()
    onWidthChanged: _reveal()
    Component.onCompleted: _reveal()

    // The shade over the desktop. A press on it closes the overview.
    Rectangle {
        anchors.fill: parent
        color: Theme.shade

        TapHandler {
            onTapped: root.dismissed()
        }
    }

    Column {
        id: content

        x: Metrics.pageMargin
        y: root.barSpace + Math.max(0, (root.height - root.barSpace - height) / 2)
        width: root._room
        spacing: Metrics.gapSection

        Row {
            visible: root.project !== "" || root.activeTags.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Metrics.space6

            Chip {
                visible: root.project !== ""
                iconName: "layers"
                text: root.project
                Accessible.name: "Project " + root.project
            }

            Repeater {
                model: root.activeTags

                Chip {
                    required property string modelData

                    iconName: "tag"
                    text: modelData
                    tone: "accent"
                }
            }
        }

        Flickable {
            id: strip

            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(contentWidth, content.width)
            height: spaces.height
            contentWidth: spaces.width
            contentHeight: height
            interactive: contentWidth > width + 1
            boundsBehavior: Flickable.StopAtBounds
            clip: interactive

            Behavior on contentX {
                enabled: !Session.capture && !strip.dragging && !strip.flicking

                FlowSpring {}
            }

            Row {
                id: spaces

                spacing: Metrics.gapLoose

                Repeater {
                    model: root.workspaces

                    Column {
                        id: wsItem

                        required property var modelData
                        required property int index
                        readonly property bool isCurrent: index === root.current
                        readonly property bool isRenaming: index === root.renamingWorkspace
                        readonly property string workspaceName: (modelData.name ?? "") !== "" ? modelData.name : ""

                        width: root._card
                        spacing: Metrics.space6

                        Item {
                            width: parent.width
                            height: Math.round(root._card * 10 / 16)

                            T.AbstractButton {
                                id: space

                                anchors.fill: parent
                                scale: down ? Metrics.pressScale : 1
                                onClicked: root.picked(wsItem.index)

                                Accessible.name: wsItem.workspaceName !== "" ? wsItem.workspaceName : "Workspace " + (wsItem.index + 1)
                                Accessible.selected: wsItem.index === root.current

                                Behavior on scale {
                                    enabled: !Session.capture

                                    SnapSpring {
                                        epsilon: 0.002
                                    }
                                }

                                contentItem: Item {
                                    Rectangle {
                                        id: picture

                                        anchors.fill: parent
                                        radius: Metrics.radiusCard
                                        color: wsItem.isCurrent ? Theme.selected : space.hovered ? Theme.hover : Theme.card
                                        border.width: root.dropTarget === wsItem.index ? Metrics.focusWidth : 0
                                        border.color: root.draggingAsTab ? Theme.accent : Theme.target
                                        clip: true

                                        Behavior on color {
                                            Tint {}
                                        }

                                        FocusRing {
                                            target: space
                                            around: parent.radius
                                        }

                                        LayoutPreview {
                                            anchors.fill: parent
                                            anchors.margins: Metrics.space8
                                            // The current workspace follows the mode switch below. Other workspaces
                                            // use their own mode when provided, else tiling.
                                            windows: root.arrange(wsItem.isCurrent ? wsItem.modelData.windows : SamplePlacement.focusAt(wsItem.modelData.windows, -1), wsItem.isCurrent ? root.mode : wsItem.modelData.mode ?? "tiling")
                                        }

                                        // Preview of a window card during a drag into this workspace or tab group.
                                        Rectangle {
                                            id: dragCard

                                            visible: root.draggingWindow !== "" && root.dropTarget === wsItem.index
                                            anchors.centerIn: parent
                                            width: Math.min(parent.width - Metrics.space16, 156)
                                            height: dragRow.implicitHeight + 2 * Metrics.gap
                                            radius: Metrics.radiusControl
                                            color: Theme.surface
                                            border.width: Metrics.lineWidth
                                            border.color: root.draggingAsTab ? Theme.accent : Theme.target

                                            Row {
                                                id: dragRow

                                                anchors.centerIn: parent
                                                spacing: Metrics.space6

                                                Icon {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    name: root.draggingAsTab ? "tabs" : "window"
                                                    size: Metrics.iconSmall
                                                    color: root.draggingAsTab ? Theme.accent : Theme.target
                                                }

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: Math.min(implicitWidth, dragCard.width - 2 * Metrics.gap - Metrics.iconSmall - Metrics.space6)
                                                    text: root.draggingAsTab ? "Tab " + root.draggingWindow : root.draggingWindow
                                                    textFormat: Text.PlainText
                                                    elide: Text.ElideRight
                                                    color: Theme.text
                                                    font.family: Metrics.fontUi
                                                    font.pixelSize: Metrics.textCaption
                                                    font.weight: Metrics.weightStrong
                                                }
                                            }
                                        }
                                    }
                                }

                                background: Item {}
                            }
                        }

                        Text {
                            id: label

                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            visible: !wsItem.isRenaming && root._named
                            text: wsItem.workspaceName
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: wsItem.isCurrent ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: wsItem.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                        }

                        TextField {
                            id: renameField

                            width: parent.width
                            implicitHeight: Metrics.controlHeight
                            visible: wsItem.isRenaming
                            text: wsItem.workspaceName
                            placeholderText: "Name"
                            font.pixelSize: Metrics.textLabel

                            Accessible.name: "Workspace name"
                        }
                    }
                }
            }
        }

        // The part of the row that the screen shows.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200
            height: 4
            radius: 2
            visible: strip.interactive
            color: Theme.track

            Rectangle {
                x: parent.width * strip.contentX / Math.max(1, strip.contentWidth)
                width: parent.width * strip.width / Math.max(1, strip.contentWidth)
                height: parent.height
                radius: 2
                color: Theme.accent
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Metrics.gapSection

            Segmented {
                anchors.verticalCenter: parent.verticalCenter
                label: "Placement"
                options: [
                    {
                        "value": "snapping",
                        "text": "Snapping"
                    },
                    {
                        "value": "tiling",
                        "text": "Tiling"
                    },
                    {
                        "value": "scrolling",
                        "text": "Scrolling"
                    },
                    {
                        "value": "off",
                        "text": "Off"
                    }
                ]
                value: root.mode
                onPicked: value => root.mode = value
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space4

                Repeater {
                    model: root.actions[root.mode] ?? []

                    Button {
                        required property var modelData

                        flat: true
                        icon.name: modelData[0]
                        text: modelData[1]
                    }
                }

                // The stage shows the workspace at its full size.
                Button {
                    flat: true
                    icon.name: "layers"
                    text: "Stage"
                }
            }
        }
    }
}
