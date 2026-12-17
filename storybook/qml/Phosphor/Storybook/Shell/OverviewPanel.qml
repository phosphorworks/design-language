// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The overview: each workspace as a small picture of its windows, and the placement mode of the
// current workspace.
//
// A picture shows the real layout, so the user finds a window by its position. The current
// workspace has the selection tint. The focused window has the cyan edge. A workspace shows its
// name only when the user gave it a name. When the mode changes, the windows in the picture move
// to their new positions.
//
// The overview has no title, no second list of the same windows and no key hints.
//
// The actions of the current workspace are next to the mode: each mode has the actions that
// change its windows. An action is for the workspace or for the window that has the focus, which
// the picture shows with the cyan edge. "off" is a workspace where placement is off.
Column {
    id: root

    property int current: 0
    property string mode: "tiling" // snapping, tiling, scrolling, off
    // Optional project session chip, active tag chips, per-workspace layout modes and drag preview.
    property string project
    property list<string> activeTags
    property bool showWorkspaceModes: false
    property string draggingWindow
    property int dropTarget: -1
    readonly property var actions: ({
            "snapping": [["zones", "Snap all"], ["edit", "Edit the layout"]],
            "tiling": [["sync", "Arrange again"], ["star", "Make it the main window"]],
            "scrolling": [["fullscreen", "Fill the column"], ["scrolling", "Same width"]],
            "off": []
        })
    // Each workspace: { name, windows, mode?, modeLabel? }. See LayoutPreview for a window.
    property var workspaces: SamplePlacement.workspaces

    signal picked(int index)

    readonly property real _card: 196

    // The positions of the windows in a mode, for a small picture.
    function arrange(windows: var, mode: string): var {
        return SamplePlacement.arrange(windows, mode);
    }

    width: workspaces.length * _card + (workspaces.length - 1) * Metrics.gapLoose + 2 * Metrics.padCard
    padding: Metrics.padCard
    topPadding: Metrics.pad
    spacing: Metrics.gapLoose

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

    Row {
        spacing: Metrics.gapLoose

        Repeater {
            model: root.workspaces

            T.AbstractButton {
                id: space

                required property var modelData
                required property int index
                readonly property bool isCurrent: index === root.current

                width: root._card
                height: picture.height + (label.visible ? label.height + Metrics.space8 : 0) + (wsModeChip.visible ? wsModeChip.height + Metrics.space6 : 0)
                scale: down ? Metrics.pressScale : 1
                onClicked: root.picked(index)

                Accessible.name: modelData.name !== "" ? modelData.name : "Workspace " + (index + 1)

                Behavior on scale {
                    SnapSpring {
                        epsilon: 0.002
                    }
                }

                contentItem: Item {
                    Rectangle {
                        id: picture

                        width: parent.width
                        height: Math.round(width * 10 / 16)
                        radius: Metrics.radiusCard
                        color: space.isCurrent ? Theme.selected : space.hovered ? Theme.hover : Theme.card
                        border.width: root.dropTarget === space.index ? Metrics.focusWidth : 0
                        border.color: Theme.purple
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
                            windows: root.arrange(space.modelData.windows, space.isCurrent ? (root.mode !== "off" ? root.mode : "tiling") : (space.modelData.mode !== undefined ? space.modelData.mode : "tiling"))
                        }

                        // Preview of a window card during a drag into this workspace.
                        Rectangle {
                            id: dragCard

                            visible: root.draggingWindow !== "" && root.dropTarget === space.index
                            anchors.centerIn: parent
                            width: Math.min(parent.width - Metrics.space16, 132)
                            height: dragRow.implicitHeight + 2 * Metrics.gap
                            radius: Metrics.radiusControl
                            color: Theme.surface
                            border.width: Metrics.lineWidth
                            border.color: Theme.purple

                            Row {
                                id: dragRow

                                anchors.centerIn: parent
                                spacing: Metrics.space6

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "window"
                                    size: Metrics.iconSmall
                                    color: Theme.purple
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.min(implicitWidth, dragCard.width - 2 * Metrics.gap - Metrics.iconSmall - Metrics.space6)
                                    text: root.draggingWindow
                                    elide: Text.ElideRight
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textCaption
                                    font.weight: Metrics.weightStrong
                                }
                            }
                        }
                    }

                    Text {
                        id: label

                        anchors.top: picture.bottom
                        anchors.topMargin: Metrics.space8
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: root.workspaces.some(workspace => workspace.name !== "")
                        text: space.modelData.name
                        elide: Text.ElideRight
                        color: space.isCurrent ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: space.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                    }

                    Chip {
                        id: wsModeChip

                        anchors.top: label.visible ? label.bottom : picture.bottom
                        anchors.topMargin: Metrics.space6
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.showWorkspaceModes && (space.isCurrent || space.modelData.modeLabel !== undefined)
                        text: space.isCurrent ? (root.mode === "scrolling" ? "Scrolling" : root.mode === "snapping" ? "Snapping" : root.mode === "off" ? "Off" : "Tiling") : (space.modelData.modeLabel ?? "")
                        tone: space.isCurrent ? "accent" : "neutral"
                    }
                }

                background: Item {}
            }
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
