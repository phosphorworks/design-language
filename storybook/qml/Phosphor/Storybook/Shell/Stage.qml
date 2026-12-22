// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The stage: the desktop becomes smaller, and the workspaces are at its side.
//
// The windows in the middle are the live previews of the current workspace. A press selects a
// window, and the selected window has the cyan edge. When the mode changes, the windows move to
// their new positions. In the scrolling mode the strip is wider than the screen. The user moves
// the strip, and the bar below the stage shows the part of the strip that the screen shows.
//
// The user moves a window with the pointer. A window over the picture of a workspace goes to that
// workspace: `moveTo` is that workspace, and its picture has the accent edge. In the snapping
// mode, a window over a zone goes to that zone: `zoneAt` is that zone. Holding Shift while
// dragging a window onto another window (`tabTarget`) adds the window as a tab.
//
// `showWorkspaceControls` exposes workspace add, remove and inline rename controls in the side
// filmstrip. `showMapCards` shows the WindowMapCard strip below the stage.
Item {
    id: root

    property int current: 0
    property int selected: 0 // the window that has the focus
    property string mode: "tiling" // snapping, tiling, scrolling
    // The workspace below the window that the user moves. A value below 0 is no workspace.
    property int moveTo: -1
    // The zone below the window that the user moves. A value below 0 is no zone.
    property int zoneAt: -1
    // Target window index for Shift-drop tabbing. A value below 0 disables the preview.
    property int tabTarget: -1
    // Window index rendered as a multi-tab group.
    property int tabbedIndex: -1
    // Workspace filmstrip management controls: add, remove and inline rename.
    property bool showWorkspaceControls: false
    property int renamingWorkspace: -1
    property int hoverWorkspace: -1
    // Compact WindowMapCard strip below the stage preview.
    property bool showMapCards: false
    property var workspaces: SamplePlacement.workspaces

    signal picked(int index)

    readonly property var _windows: Array.isArray(workspaces) && current >= 0 && current < workspaces.length && workspaces[current] ? SamplePlacement.arrange(workspaces[current].windows ?? [], mode, false) : []
    readonly property real _gap: Metrics.surfaceGap
    property bool _ready: false

    implicitWidth: 960
    implicitHeight: 560

    property bool _started: false

    // Shows the selected window when it is outside the screen.
    function _reveal() {
        if (mode !== "scrolling" || selected < 0 || selected >= _windows.length)
            return;
        const box = _windows[selected];
        const left = box.x * screen.width, right = (box.x + box.w) * screen.width;
        if (left < strip.contentX)
            strip.contentX = left;
        else if (right > strip.contentX + screen.width)
            strip.contentX = right - screen.width;
    }

    Component.onCompleted: {
        _started = true;
        _reveal();
        Qt.callLater(() => root._ready = !Session.capture);
    }
    // A different workspace starts with its first window. The values that the owner sets at the
    // start stay.
    onCurrentChanged: if (_started)
        selected = 0
    onSelectedChanged: _reveal()
    onModeChanged: _reveal()

    Rectangle {
        anchors.fill: parent
        color: Theme.desktop
    }

    Column {
        id: side

        x: Metrics.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Metrics.gap

        Repeater {
            model: root.workspaces

            Column {
                id: wsItem

                required property var modelData
                required property int index
                readonly property bool isCurrent: index === root.current
                readonly property bool isRenaming: root.showWorkspaceControls && index === root.renamingWorkspace
                readonly property string workspaceName: (modelData.name ?? "") !== "" ? modelData.name : "Workspace " + (index + 1)

                width: 140
                spacing: Metrics.space4

                Item {
                    width: parent.width
                    height: 82

                    T.AbstractButton {
                        id: space

                        anchors.fill: parent
                        scale: down ? Metrics.pressScale : 1
                        onClicked: root.picked(wsItem.index)

                        Accessible.name: wsItem.workspaceName

                        Behavior on scale {
                            enabled: !Session.capture

                            SnapSpring {
                                epsilon: 0.002
                            }
                        }

                        contentItem: LayoutPreview {
                            windows: SamplePlacement.arrange(wsItem.modelData.windows, wsItem.isCurrent ? root.mode : "tiling")
                        }

                        background: Rectangle {
                            radius: Metrics.radiusCard
                            color: wsItem.isCurrent ? Theme.selected : space.hovered ? Theme.hover : Theme.card
                            border.width: wsItem.index === root.moveTo ? Metrics.focusWidth : 0
                            border.color: Theme.accent

                            Behavior on color {
                                Tint {}
                            }

                            FocusRing {
                                target: space
                                around: parent.radius
                            }
                        }

                        padding: Metrics.space6
                    }

                    // Remove workspace affordance in the corner when workspace management is active.
                    IconButton {
                        id: removeWsBtn

                        visible: root.showWorkspaceControls && root.workspaces.length > 1
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: Metrics.space4
                        opacity: space.hovered || hovered || activeFocus || wsItem.index === root.hoverWorkspace ? 1 : 0
                        iconName: "close"
                        iconSize: Metrics.iconSmall
                        text: "Remove workspace " + (wsItem.index + 1)
                    }
                }

                Text {
                    visible: root.showWorkspaceControls && !wsItem.isRenaming
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: wsItem.workspaceName
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: wsItem.isCurrent ? Theme.text : Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: wsItem.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                }

                TextField {
                    visible: wsItem.isRenaming
                    width: parent.width
                    implicitHeight: Metrics.controlHeight
                    text: wsItem.workspaceName
                    font.pixelSize: Metrics.textCaption

                    Accessible.name: "Workspace name"
                }
            }
        }

        Button {
            visible: root.showWorkspaceControls
            width: 140
            icon.name: "plus"
            text: "Add workspace"
        }
    }

    // The desktop of the current workspace, smaller.
    Item {
        id: screen

        readonly property real _reservedBottom: footer.height + Metrics.gapSection + (root.showMapCards ? mapCardStrip.height + Metrics.gap : 0)

        x: side.x + side.width + Metrics.pageMargin
        width: root.width - x - Metrics.pageMargin
        height: Math.min(root.height - 2 * Metrics.pageMargin - _reservedBottom, width * 10 / 16)
        y: (root.height - height - _reservedBottom) / 2

        Flickable {
            id: strip

            anchors.fill: parent
            contentWidth: Math.max(1, ...root._windows.map(box => box.x + box.w)) * screen.width
            contentHeight: height
            interactive: contentWidth > width + 1
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Behavior on contentX {
                enabled: root._ready && !strip.dragging && !strip.flicking

                FlowSpring {}
            }

            Repeater {
                model: root._windows

                WindowFrame {
                    id: frame

                    required property var modelData
                    required property int index
                    readonly property bool isTabTarget: index === root.tabTarget
                    readonly property bool isTabbed: index === root.tabbedIndex

                    x: modelData.x * screen.width + root._gap / 2
                    y: modelData.y * screen.height + root._gap / 2
                    width: modelData.w * screen.width - root._gap
                    height: modelData.h * screen.height - root._gap
                    icon: modelData.icon
                    title: modelData.title
                    focused: index === root.selected
                    // The window that the user moves is small and dim, so the target shows.
                    readonly property bool moving: index === root.selected && (root.moveTo >= 0 || root.zoneAt >= 0 || root.tabTarget >= 0)
                    opacity: moving ? 0.55 : 1
                    scale: moving ? 0.86 : 1
                    buttons: width > 220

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

                    // Tab bar inside a tabbed window group.
                    Rectangle {
                        id: tabBar

                        visible: frame.isTabbed
                        width: parent.width
                        height: 26
                        color: Theme.sidebar

                        Row {
                            x: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Chip {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: frame.modelData.icon
                                text: frame.modelData.title
                                tone: "accent"
                            }

                            Chip {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "file"
                                text: "Notes.md"
                            }
                        }
                    }

                    // Live-style miniature preview content inside the window frame.
                    Item {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: tabBar.visible ? tabBar.bottom : parent.top
                        anchors.bottom: parent.bottom
                        anchors.margins: Metrics.space10

                        // Sidebar block for editor/files/browser previews.
                        Rectangle {
                            id: miniNav

                            visible: frame.modelData.icon === "edit" || frame.modelData.icon === "folder" || frame.modelData.icon === "chat"
                            width: Math.min(72, parent.width * 0.24)
                            height: parent.height
                            radius: Metrics.radiusInner
                            color: Theme.sidebar

                            Column {
                                anchors.fill: parent
                                anchors.margins: Metrics.space6
                                spacing: Metrics.space6

                                Repeater {
                                    model: 4

                                    Rectangle {
                                        required property int index

                                        width: parent.width * (index === 0 ? 0.9 : 0.72)
                                        height: Metrics.space6
                                        radius: Metrics.space2
                                        color: index === 0 ? Theme.accent : Theme.track
                                        opacity: index === 0 ? 0.7 : 0.85
                                    }
                                }
                            }
                        }

                        // Main body lines simulating live content.
                        Column {
                            anchors.left: miniNav.visible ? miniNav.right : parent.left
                            anchors.leftMargin: miniNav.visible ? Metrics.space8 : 0
                            anchors.right: parent.right
                            anchors.top: parent.top
                            spacing: Metrics.space6

                            Rectangle {
                                width: parent.width * 0.52
                                height: Metrics.space8
                                radius: Metrics.markerWidth
                                color: Theme.track
                            }

                            Repeater {
                                model: [0.88, 0.74, 0.94, 0.62, 0.8]

                                Rectangle {
                                    required property real modelData

                                    width: parent.width * modelData
                                    height: Metrics.space6
                                    radius: Metrics.space2
                                    color: Theme.card
                                }
                            }
                        }
                    }

                    // Shift-drop tab target highlight and badge.
                    Rectangle {
                        visible: frame.isTabTarget
                        anchors.fill: parent
                        radius: Metrics.radiusControl
                        color: Theme.tint(Theme.accent, 0.16)
                        border.width: Metrics.focusWidth
                        border.color: Theme.accent

                        Chip {
                            anchors.centerIn: parent
                            iconName: "tabs"
                            text: "Add as tab"
                            tone: "accent"
                        }
                    }

                    TapHandler {
                        onTapped: root.selected = frame.index
                    }
                }
            }

            // Floating Shift-drop drag pill near the tab target window.
            Rectangle {
                visible: root.tabTarget >= 0 && root.selected >= 0 && root.selected < root._windows.length && root.tabTarget < root._windows.length
                x: visible ? Math.min(screen.width - width - Metrics.space8, Math.max(Metrics.space8, root._windows[root.tabTarget].x * screen.width + Metrics.space16)) : 0
                y: visible ? root._windows[root.tabTarget].y * screen.height + Metrics.space16 : 0
                width: dragPillRow.implicitWidth + 2 * Metrics.space12
                height: Metrics.controlHeight
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: Metrics.focusWidth
                border.color: Theme.accent

                Row {
                    id: dragPillRow

                    anchors.centerIn: parent
                    spacing: Metrics.space6

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "tabs"
                        size: Metrics.iconSmall
                        color: Theme.accent
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.selected >= 0 && root.selected < root._windows.length ? "Add " + root._windows[root.selected].title + " as tab" : "Add as tab"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightStrong
                    }
                }
            }

            // The zones of the layout, while the user moves a window in the snapping mode.
            Repeater {
                model: root.zoneAt >= 0 ? root._windows : []

                ZoneFrame {
                    required property var modelData
                    required property int index

                    x: modelData.x * screen.width + root._gap / 2
                    y: modelData.y * screen.height + root._gap / 2
                    width: modelData.w * screen.width - root._gap
                    height: modelData.h * screen.height - root._gap
                    radius: Metrics.radiusControl
                    label: index + 1
                    active: index === root.zoneAt
                }
            }
        }
    }

    // Compact WindowMapCard row below the stage preview.
    Row {
        id: mapCardStrip

        visible: root.showMapCards
        anchors.horizontalCenter: screen.horizontalCenter
        y: screen.y + screen.height + Metrics.gap
        spacing: Metrics.gap

        Repeater {
            model: root._windows.slice(0, 4)

            T.AbstractButton {
                id: mapCard

                required property var modelData
                required property int index
                readonly property bool isSelected: index === root.selected
                readonly property bool isTabTarget: index === root.tabTarget

                width: 148
                height: Metrics.tileHeight
                onClicked: root.selected = index

                Accessible.name: modelData.title

                background: Rectangle {
                    radius: Metrics.radiusControl
                    color: mapCard.isTabTarget ? Theme.selected : mapCard.isSelected ? Theme.card : Theme.surface
                    border.width: mapCard.isTabTarget || mapCard.isSelected ? Metrics.focusWidth : Metrics.lineWidth
                    border.color: mapCard.isTabTarget ? Theme.accent : mapCard.isSelected ? Theme.text : Theme.line

                    FocusRing {
                        target: mapCard
                        around: parent.radius
                    }
                }

                contentItem: Item {
                    Icon {
                        id: cardIcon

                        x: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        name: mapCard.modelData.icon
                        size: Metrics.iconSize
                        color: mapCard.isSelected ? Theme.accent : Theme.muted
                    }

                    Column {
                        anchors.left: cardIcon.right
                        anchors.leftMargin: Metrics.space8
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space2

                        Text {
                            width: parent.width
                            text: mapCard.modelData.title
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightStrong
                        }

                        Text {
                            width: parent.width
                            text: mapCard.isTabTarget ? "Drop to tab" : mapCard.index === root.tabbedIndex ? "2 tabs" : mapCard.isSelected ? "Focused" : "Window"
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: mapCard.isTabTarget ? Theme.accent : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                        }
                    }
                }
            }
        }
    }

    Column {
        id: footer

        anchors.horizontalCenter: screen.horizontalCenter
        y: (root.showMapCards ? mapCardStrip.y + mapCardStrip.height : screen.y + screen.height) + Metrics.gapSection
        spacing: Metrics.gapLoose

        // The part of the strip that the screen shows.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 200
            height: 4
            radius: 2
            color: Theme.track
            opacity: strip.interactive ? 1 : 0

            Behavior on opacity {
                Fade {}
            }

            Rectangle {
                x: parent.width * strip.contentX / Math.max(1, strip.contentWidth)
                width: parent.width * strip.width / Math.max(1, strip.contentWidth)
                height: parent.height
                radius: 2
                color: Theme.accent
            }
        }

        Segmented {
            anchors.horizontalCenter: parent.horizontalCenter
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
                }
            ]
            value: root.mode
            onPicked: value => root.mode = value
        }
    }
}
