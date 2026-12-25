// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Dashboard

// Shipped keyboard cheatsheet primitives, Cheatsheet overlay and StageOverview from Phosphor.Dashboard.
Story {
    id: story

    property string polarityOverride: ""
    property string selectedSidebarScope: "tiling"
    property bool assignedOnly: false
    property var expandedSampleRows: ({
            "family:move_window": true
        })
    property string lastAction: "Switch scopes or select a workspace window"

    function toolbarValues(): var {
        const scheme = polarityOverride !== "" ? polarityOverride : Session.globals.scheme;
        const light = scheme === "light" || (scheme === "system" && Qt.styleHints.colorScheme === Qt.ColorScheme.Light);
        const material = Session.globals.material === "solid" ? "solid" : "glass";
        const radius = Math.max(4, Math.min(24, Math.round(Session.globals.corners)));
        return {
            "colorMode": light ? "light" : "dark",
            "material": material,
            "density": Session.globals.density === "compact" ? "compact" : "comfortable",
            "radius": radius,
            "glow": Session.globals.glow === true,
            "uiFont": Session.globals.uiFont,
            "monoFont": Session.globals.monoFont
        };
    }

    function syncFromToolbar(): void {
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, toolbarValues()));
    }

    function resetToToolbar(): void {
        polarityOverride = "";
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, {
            "palette": "spectrum",
            "focusStop": -1,
            "visualizer": "ribbon"
        }, toolbarValues()));
    }

    Component.onCompleted: resetToToolbar()

    Connections {
        target: Session

        function onGlobalsChanged(): void {
            story.syncFromToolbar();
        }
    }

    ThemeSync {
        reducedMotion: Session.capture
    }

    readonly property var sampleCatalog: [
        {
            "id": "focus_zone_left",
            "label": "Focus window left",
            "description": "Move keyboard focus to the window on the left.",
            "mode": "tiling",
            "category": "focus",
            "external": false,
            "triggers": ["Meta+Left", "Meta+H"]
        },
        {
            "id": "focus_zone_right",
            "label": "Focus window right",
            "description": "Move keyboard focus to the window on the right.",
            "mode": "tiling",
            "category": "focus",
            "external": false,
            "triggers": ["Meta+Right", "Meta+L"]
        },
        {
            "id": "focus_master",
            "label": "Focus master window",
            "description": "Jump focus directly to the master slot.",
            "mode": "tiling",
            "category": "focus",
            "external": false,
            "triggers": ["Meta+M"]
        },
        {
            "id": "swap_master",
            "label": "Promote window to master",
            "description": "Swap the active window into the master slot.",
            "mode": "tiling",
            "category": "arrange",
            "external": false,
            "triggers": ["Meta+Return"]
        },
        {
            "id": "increase_master_ratio",
            "label": "Widen master split",
            "description": "Increase the master area ratio by 5 percent.",
            "mode": "tiling",
            "category": "sizing",
            "external": false,
            "triggers": ["Meta+Shift+Right"]
        },
        {
            "id": "toggle_window_float",
            "label": "Toggle floating window",
            "description": "Float or tile the focused window.",
            "mode": "general",
            "category": "general",
            "external": false,
            "triggers": ["Meta+F"]
        },
        {
            "id": "snap_to_zone_1",
            "label": "Snap to zone 1",
            "description": "Place the active window into zone 1.",
            "mode": "snapping",
            "category": "zones",
            "external": false,
            "triggers": ["Meta+1"]
        },
        {
            "id": "scroll_center_column",
            "label": "Center active column",
            "description": "Scroll the strip so the active column sits centered.",
            "mode": "scrolling",
            "category": "view",
            "external": false,
            "triggers": ["Meta+C"]
        }
    ]

    readonly property var sampleShellBindings: ({
            "launcher": ["Meta+Space"],
            "overview": ["Meta+Tab"],
            "lock": ["Meta+Shift+L"]
        })

    readonly property var sampleGroup: ({
            "id": "focus",
            "label": "Focus and arrange",
            "rows": [
                {
                    "id": "focus_master",
                    "label": "Focus master window",
                    "description": "Jump focus directly to the master slot.",
                    "triggers": ["Meta+M"],
                    "bindings": [["Meta", "M"]],
                    "assigned": true,
                    "external": false
                },
                {
                    "id": "swap_master",
                    "label": "Promote window to master",
                    "description": "Swap the active window into the master slot.",
                    "triggers": ["Meta+Return"],
                    "bindings": [["Meta", "Enter"]],
                    "assigned": true,
                    "external": false
                },
                {
                    "id": "rotate_windows_clockwise",
                    "label": "Rotate the windows clockwise",
                    "description": "Move each window to the next slot.",
                    "triggers": [],
                    "bindings": [],
                    "assigned": false,
                    "external": false
                },
                {
                    "id": "family:move_window",
                    "label": "Move a window",
                    "description": "",
                    "family": true,
                    "triggers": [],
                    "bindings": [],
                    "keyParts": [],
                    "assigned": true,
                    "external": false,
                    "children": [
                        {
                            "id": "move_window_left",
                            "label": "Move left",
                            "description": "Swap with the tile on the left.",
                            "triggers": ["Meta+Shift+Left"],
                            "bindings": [["Meta", "Shift", "←"]],
                            "assigned": true,
                            "external": false
                        },
                        {
                            "id": "move_window_right",
                            "label": "Move right",
                            "description": "Swap with the tile on the right.",
                            "triggers": ["Meta+Shift+Right"],
                            "bindings": [["Meta", "Shift", "→"]],
                            "assigned": true,
                            "external": false
                        }
                    ]
                }
            ]
        })

    ListModel {
        id: mockWorkspaceModel

        ListElement {
            workspaceId: "ws-1"
            name: "Build"
            isActive: true
            canRemove: true
        }

        ListElement {
            workspaceId: "ws-2"
            name: "Docs"
            isActive: false
            canRemove: true
        }

        ListElement {
            workspaceId: "ws-3"
            name: "Media"
            isActive: false
            canRemove: true
        }
    }

    QtObject {
        id: mockWorkspaces

        property int activeIndex: 1
        readonly property int count: mockWorkspaceModel.count
        readonly property string activeName: activeIndex >= 1 && activeIndex <= mockWorkspaceModel.count ? mockWorkspaceModel.get(activeIndex - 1).name : "Desktop " + activeIndex
        readonly property bool canCreateWorkspace: true
        readonly property ListModel model: mockWorkspaceModel

        function switchTo(workspaceId: string): void {
            for (let i = 0; i < mockWorkspaceModel.count; ++i) {
                if (mockWorkspaceModel.get(i).workspaceId === workspaceId) {
                    activeIndex = i + 1;
                    break;
                }
            }
            for (let i = 0; i < mockWorkspaceModel.count; ++i)
                mockWorkspaceModel.setProperty(i, "isActive", i + 1 === activeIndex);
            story.lastAction = "Switched to workspace " + workspaceId;
        }

        function createWorkspace(): void {
            story.lastAction = "Requested new workspace";
        }

        function removeWorkspace(workspaceId: string): void {
            story.lastAction = "Requested removal of workspace " + workspaceId;
        }
    }

    QtObject {
        id: mockDesktopMap0

        property int mode: 1
        readonly property int currentDesktop: 0
        readonly property int desktopCount: 3
        readonly property int overflowLeft: 0
        readonly property int overflowRight: 0
        readonly property string screenName: "DP-1"
        readonly property real aspect: 16 / 9
        readonly property int stripExtentPx: 1920
        readonly property var lens: ({})

        signal changed
        readonly property var cells: [
            {
                "id": "d0-1",
                "x": 0.0,
                "y": 0.0,
                "w": 0.56,
                "h": 1.0,
                "t": 0.15,
                "colorIndex": 0,
                "occupied": true,
                "focused": true,
                "urgent": false,
                "label": "1",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Afterglow Terminal",
                "windowId": "win-term",
                "columnIndex": -1
            },
            {
                "id": "d0-2",
                "x": 0.56,
                "y": 0.0,
                "w": 0.44,
                "h": 0.52,
                "t": 0.55,
                "colorIndex": 1,
                "occupied": true,
                "focused": false,
                "urgent": false,
                "label": "2",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "Phosphor Storybook",
                "windowId": "win-web",
                "columnIndex": -1
            },
            {
                "id": "d0-3",
                "x": 0.56,
                "y": 0.52,
                "w": 0.44,
                "h": 0.48,
                "t": 0.85,
                "colorIndex": 2,
                "occupied": true,
                "focused": false,
                "urgent": false,
                "label": "3",
                "appId": "folder",
                "iconName": "folder",
                "title": "Workspace Tree",
                "windowId": "win-files",
                "columnIndex": -1
            }
        ]
        readonly property var windows: [
            {
                "id": "d0-1",
                "windowId": "win-term",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Afterglow Terminal",
                "occupied": true,
                "focused": true,
                "urgent": false,
                "offscreen": false,
                "minimized": false,
                "colorIndex": 0,
                "columnIndex": 0
            },
            {
                "id": "d0-2",
                "windowId": "win-web",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "Phosphor Storybook",
                "occupied": true,
                "focused": false,
                "urgent": false,
                "offscreen": false,
                "minimized": false,
                "colorIndex": 1,
                "columnIndex": 1
            },
            {
                "id": "d0-3",
                "windowId": "win-files",
                "appId": "folder",
                "iconName": "folder",
                "title": "Workspace Tree",
                "occupied": true,
                "focused": false,
                "urgent": false,
                "offscreen": false,
                "minimized": false,
                "colorIndex": 2,
                "columnIndex": 2
            }
        ]

        function refreshMenu(): void {
        }

        function refreshGeometry(): void {
        }

        function setPlacementMode(nextMode: int): void {
            mode = nextMode;
            story.lastAction = "Placement mode set to " + nextMode;
        }

        function activate(id: string): void {
            story.lastAction = "Activated cell " + id;
        }

        function activateNavigationWindow(windowId: string): void {
            story.lastAction = "Activated window " + windowId;
        }

        function moveCell(fromId: string, toId: string): void {
            story.lastAction = "Moved " + fromId + " to " + toId;
        }

        function tabCell(fromId: string, toId: string): void {
            story.lastAction = "Tabbed " + fromId + " onto " + toId;
        }

        function moveToDesktop(cellId: string, desktop: int): void {
            story.lastAction = "Moved " + cellId + " to desktop " + desktop;
        }

        function moveNavigationWindowToDesktop(windowId: string, desktop: int): void {
            story.lastAction = "Moved " + windowId + " to desktop " + desktop;
        }

        function placeNavigationWindowInZone(windowId: string, zoneId: string): void {
            story.lastAction = "Placed " + windowId + " into " + zoneId;
        }

        function scrollViewByPx(delta: real): void {
            void delta;
        }
    }

    // A strip with a window off the screen and a window behind a tab that want attention.
    QtObject {
        id: mockStripMap

        property int mode: 2
        readonly property int currentDesktop: 0
        readonly property int desktopCount: 3
        readonly property int overflowLeft: 0
        readonly property int overflowRight: 2
        readonly property string screenName: "DP-1"
        readonly property real aspect: 16 / 9
        readonly property int stripExtentPx: 3840
        readonly property var lens: ({})
        readonly property var cells: []
        readonly property var windows: [
            {
                "id": "strip-0",
                "windowId": "strip-0",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Afterglow Terminal",
                "x": 0,
                "y": 0,
                "w": 0.5,
                "h": 1,
                "columnIndex": 0,
                "colorIndex": 0,
                "focused": true,
                "urgent": false,
                "offscreen": false,
                "hidden": false
            },
            {
                "id": "strip-1",
                "windowId": "strip-1",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "Phosphor Storybook",
                "x": 0.5,
                "y": 0,
                "w": 0.5,
                "h": 1,
                "columnIndex": 1,
                "colorIndex": 1,
                "focused": false,
                "urgent": false,
                "offscreen": false,
                "hidden": false
            },
            {
                "id": "strip-2",
                "windowId": "strip-2",
                "appId": "text-editor",
                "iconName": "text-editor",
                "title": "Notes.md",
                "x": 0.5,
                "y": 0,
                "w": 0.5,
                "h": 1,
                "columnIndex": 1,
                "colorIndex": 2,
                "focused": false,
                "urgent": true,
                "offscreen": false,
                "hidden": true
            },
            {
                "id": "strip-3",
                "windowId": "strip-3",
                "appId": "folder",
                "iconName": "folder",
                "title": "Workspace Tree",
                "x": 1,
                "y": 0,
                "w": 0.5,
                "h": 1,
                "columnIndex": 2,
                "colorIndex": 3,
                "focused": false,
                "urgent": false,
                "offscreen": true,
                "hidden": false
            },
            {
                "id": "strip-4",
                "windowId": "strip-4",
                "appId": "mail-client",
                "iconName": "mail-client",
                "title": "Messages",
                "x": 1.5,
                "y": 0,
                "w": 0.5,
                "h": 1,
                "columnIndex": 3,
                "colorIndex": 4,
                "focused": false,
                "urgent": true,
                "offscreen": true,
                "hidden": false
            }
        ]

        signal changed

        function refreshMenu(): void {
        }

        function refreshGeometry(): void {
        }

        function setPlacementMode(nextMode: int): void {
            story.lastAction = "Placement mode set to " + nextMode;
        }

        function activate(id: string): void {
            story.lastAction = "Activated cell " + id;
        }

        function activateNavigationWindow(windowId: string): void {
            story.lastAction = "Activated window " + windowId;
        }

        function moveCell(fromId: string, toId: string): void {
            story.lastAction = "Moved " + fromId + " to " + toId;
        }

        function tabCell(fromId: string, toId: string): void {
            story.lastAction = "Tabbed " + fromId + " onto " + toId;
        }

        function moveToDesktop(cellId: string, desktop: int): void {
            story.lastAction = "Moved " + cellId + " to desktop " + desktop;
        }

        function moveNavigationWindowToDesktop(windowId: string, desktop: int): void {
            story.lastAction = "Moved " + windowId + " to desktop " + desktop;
        }

        function placeNavigationWindowInZone(windowId: string, zoneId: string): void {
            story.lastAction = "Placed " + windowId + " into " + zoneId;
        }

        function scrollViewByPx(delta: real): void {
            void delta;
        }
    }

    Variant {
        name: "ThemeSync controls and live status readout"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            Design.PushButton {
                icon.name: Appearance.light ? "sun" : "moon"
                text: Appearance.light ? "Light" : "Dark"
                onClicked: {
                    story.polarityOverride = Appearance.light ? "dark" : "light";
                    story.syncFromToolbar();
                }
            }

            Design.PushButton {
                text: "Reset"
                flat: true
                onClicked: story.resetToToolbar()
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: story.lastAction
                color: Appearance.muted
                font.family: Tokens.font_family_mono
                font.pixelSize: Tokens.font_size_label_s
                font.weight: Design.Metrics.weightBody
            }
        }
    }

    Variant {
        name: "ShortcutKeys, ShortcutSidebar and ShortcutGroup primitives"
        surface: true

        Row {
            spacing: Tokens.spacing_xl

            ShortcutSidebar {
                width: 196
                height: 440
                scope: story.selectedSidebarScope
                currentMode: "tiling"
                assignedOnly: story.assignedOnly
                onAssignedOnlyToggled: only => {
                    story.assignedOnly = only;
                    story.lastAction = only ? "Showing only the assigned shortcuts" : "Showing all shortcuts";
                }
                onChosen: next => {
                    story.selectedSidebarScope = next;
                    story.lastAction = "Selected shortcut scope " + next;
                }
            }

            Column {
                width: 440
                spacing: Tokens.spacing_l

                Row {
                    spacing: Tokens.spacing_l

                    ShortcutKeys {
                        width: 130
                        bindings: [["Meta", "Enter"]]
                    }

                    ShortcutKeys {
                        width: 240
                        bindings: [["Meta", "←"], ["Meta", "H"]]
                    }
                }

                ShortcutGroup {
                    width: parent.width
                    group: story.assignedOnly ? Object.assign({}, story.sampleGroup, {
                        "rows": story.sampleGroup.rows.filter(row => row.assigned)
                    }) : story.sampleGroup
                    expandedRows: story.expandedSampleRows
                    onExpansionToggled: id => {
                        const next = Object.assign({}, story.expandedSampleRows);
                        next[id] = !next[id];
                        story.expandedSampleRows = next;
                    }
                }
            }
        }
    }

    Variant {
        name: "Cheatsheet: full keyboard shortcut reference overlay"

        Rectangle {
            width: 960
            height: 540
            radius: Tokens.radius_l
            color: Appearance.recess
            border.width: 1
            border.color: Appearance.outline
            clip: true

            Cheatsheet {
                anchors.fill: parent
                open: true
                progress: 1
                scope: "tiling"
                map: mockDesktopMap0
                catalog: story.sampleCatalog
                shellBindings: story.sampleShellBindings
                onCloseRequested: story.lastAction = "Cheatsheet close requested"
            }
        }
    }

    Variant {
        name: "StageOverview: the workspaces, the windows in their places and the choice of the placement mode"

        Rectangle {
            width: 960
            height: 540
            radius: Tokens.radius_l
            color: Appearance.recess
            border.width: 1
            border.color: Appearance.outline
            clip: true

            StageOverview {
                anchors.fill: parent
                open: true
                progress: 1
                screenName: "DP-1"
                workspaces: mockWorkspaces
                mapFor: function (desktopIndex) {
                    void desktopIndex;
                    return mockDesktopMap0;
                }
                onCloseRequested: story.lastAction = "StageOverview close requested"
            }
        }
    }

    Variant {
        name: "StageOverview: the red dot is a window off the screen or behind a tab that wants attention"

        Rectangle {
            width: 960
            height: 540
            radius: Tokens.radius_l
            color: Appearance.recess
            border.width: 1
            border.color: Appearance.outline
            clip: true

            StageOverview {
                anchors.fill: parent
                open: true
                progress: 1
                screenName: "DP-1"
                workspaces: mockWorkspaces
                mapFor: function (desktopIndex) {
                    void desktopIndex;
                    return mockStripMap;
                }
                onCloseRequested: story.lastAction = "StageOverview close requested"
            }
        }
    }
}
