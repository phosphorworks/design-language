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
    property bool showWorkspaceControls: false
    property int renamingWorkspace: -1
    property int hoverWorkspace: -1
    property string draggingWindow
    property bool draggingAsTab: false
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
    readonly property real _addCard: showWorkspaceControls ? 72 : 0

    // The positions of the windows in a mode, for a small picture.
    function arrange(windows: var, mode: string): var {
        return SamplePlacement.arrange(windows, mode);
    }

    width: workspaces.length * _card + Math.max(0, workspaces.length - 1) * Metrics.gapLoose + (showWorkspaceControls ? _addCard + Metrics.gapLoose : 0) + 2 * Metrics.padCard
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

            Column {
                id: wsItem

                required property var modelData
                required property int index
                readonly property bool isCurrent: index === root.current
                readonly property bool isRenaming: root.showWorkspaceControls && index === root.renamingWorkspace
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
                                    windows: root.arrange(wsItem.modelData.windows, wsItem.isCurrent ? (root.mode !== "off" ? root.mode : "tiling") : (wsItem.modelData.mode !== undefined ? wsItem.modelData.mode : "tiling"))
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

                    // Remove workspace control as a sibling of the card button so controls never nest.
                    IconButton {
                        visible: root.showWorkspaceControls && root.workspaces.length > 1
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: Metrics.space6
                        opacity: space.hovered || hovered || activeFocus || wsItem.index === root.hoverWorkspace ? 1 : 0
                        iconName: "close"
                        iconSize: Metrics.iconSmall
                        text: "Remove workspace " + (wsItem.index + 1)
                    }
                }

                Text {
                    id: label

                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: !wsItem.isRenaming && (root.showWorkspaceControls || root.workspaces.some(workspace => (workspace.name ?? "") !== ""))
                    text: wsItem.workspaceName !== "" ? wsItem.workspaceName : root.showWorkspaceControls ? "Workspace " + (wsItem.index + 1) : ""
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
                    text: wsItem.workspaceName !== "" ? wsItem.workspaceName : "Workspace " + (wsItem.index + 1)
                    font.pixelSize: Metrics.textLabel

                    Accessible.name: "Workspace name"
                }

                Chip {
                    id: wsModeChip

                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.showWorkspaceModes && (wsItem.isCurrent || wsItem.modelData.modeLabel !== undefined)
                    text: wsItem.isCurrent ? (root.mode === "scrolling" ? "Scrolling" : root.mode === "snapping" ? "Snapping" : root.mode === "off" ? "Off" : "Tiling") : (wsItem.modelData.modeLabel ?? "")
                    tone: wsItem.isCurrent ? "accent" : "neutral"
                }
            }
        }

        // Add workspace card at the end of the strip when workspace management is active.
        T.AbstractButton {
            id: addSpace

            visible: root.showWorkspaceControls
            width: root._addCard
            height: Math.round(root._card * 10 / 16)
            hoverEnabled: true

            Accessible.name: "Add workspace"

            background: Rectangle {
                radius: Metrics.radiusCard
                color: addSpace.hovered ? Theme.hover : Theme.card
                border.width: Metrics.lineWidth
                border.color: addSpace.hovered ? Theme.accent : Theme.line

                FocusRing {
                    target: addSpace
                    around: parent.radius
                }
            }

            contentItem: Item {
                Column {
                    anchors.centerIn: parent
                    spacing: Metrics.space4

                    Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: "plus"
                        size: Metrics.iconSize
                        color: addSpace.hovered ? Theme.text : Theme.muted
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Add"
                        textFormat: Text.PlainText
                        color: addSpace.hovered ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrong
                    }
                }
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
