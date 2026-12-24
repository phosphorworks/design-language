// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets

// Shipped window and placement widgets from Phosphor.Widgets: WindowMapCard, WindowThumbnail,
// PlacementMiniature and WorkspaceNavigator.
Story {
    id: story

    property string lastMiniatureAction: "Click any cell to select it"
    property string lastNavigatorAction: "Select or activate a window"
    property string polarityOverride: ""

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

    function thumbnailStatusLabel(status: int): string {
        switch (status) {
        case WindowThumbnail.Loading:
            return "Loading";
        case WindowThumbnail.Ready:
            return "Ready";
        case WindowThumbnail.Unavailable:
            return "Unavailable";
        default:
            return "Null";
        }
    }

    Component.onCompleted: {
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, {
            "palette": "spectrum",
            "focusStop": -1,
            "visualizer": "ribbon"
        }, toolbarValues()));
    }

    Connections {
        target: Session

        function onGlobalsChanged(): void {
            story.syncFromToolbar();
        }
    }

    ThemeSync {}

    QtObject {
        id: mockMiniatureModel

        property int mode: 1
        property real aspect: 16 / 9
        property var cells: tilingCells
        property var lens: ({})
        property int overflowLeft: 0
        property int overflowRight: 0
        property int stripExtentPx: 1920
        property int desktopCount: 3
        property int currentDesktop: 0

        readonly property var snappingCells: [
            {
                "id": "zone-1",
                "x": 0.0,
                "y": 0.0,
                "w": 0.5,
                "h": 1.0,
                "t": 0.1,
                "colorIndex": 0,
                "occupied": true,
                "focused": true,
                "urgent": false,
                "label": "1",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Terminal",
                "windowId": "win-term",
                "columnIndex": -1
            },
            {
                "id": "zone-2",
                "x": 0.5,
                "y": 0.0,
                "w": 0.5,
                "h": 0.5,
                "t": 0.5,
                "colorIndex": 1,
                "occupied": true,
                "focused": false,
                "urgent": false,
                "label": "2",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "Documentation",
                "windowId": "win-web",
                "columnIndex": -1
            },
            {
                "id": "zone-3",
                "x": 0.5,
                "y": 0.5,
                "w": 0.5,
                "h": 0.5,
                "t": 0.85,
                "colorIndex": 2,
                "occupied": false,
                "focused": false,
                "urgent": false,
                "label": "3",
                "appId": "",
                "iconName": "",
                "title": "",
                "windowId": "",
                "columnIndex": -1
            }
        ]

        readonly property var tilingCells: [
            {
                "id": "tile-1",
                "x": 0.0,
                "y": 0.0,
                "w": 0.58,
                "h": 1.0,
                "t": 0.15,
                "colorIndex": 0,
                "occupied": true,
                "focused": true,
                "urgent": false,
                "label": "T1",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Terminal (build)",
                "windowId": "win-term",
                "columnIndex": -1
            },
            {
                "id": "tile-2",
                "x": 0.58,
                "y": 0.0,
                "w": 0.42,
                "h": 0.52,
                "t": 0.55,
                "colorIndex": 1,
                "occupied": true,
                "focused": false,
                "urgent": false,
                "label": "T2",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "API Reference",
                "windowId": "win-web",
                "columnIndex": -1
            },
            {
                "id": "tile-3",
                "x": 0.58,
                "y": 0.52,
                "w": 0.42,
                "h": 0.48,
                "t": 0.9,
                "colorIndex": 2,
                "occupied": true,
                "focused": false,
                "urgent": true,
                "label": "T3",
                "appId": "folder",
                "iconName": "folder",
                "title": "Project Files",
                "windowId": "win-files",
                "columnIndex": -1
            }
        ]

        readonly property var scrollingCells: [
            {
                "id": "col-1",
                "x": 0.0,
                "y": 0.0,
                "w": 0.34,
                "h": 1.0,
                "t": 0.1,
                "colorIndex": 0,
                "occupied": true,
                "focused": false,
                "urgent": false,
                "label": "C1",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Terminal",
                "windowId": "win-term",
                "columnIndex": 0
            },
            {
                "id": "col-2",
                "x": 0.34,
                "y": 0.0,
                "w": 0.36,
                "h": 1.0,
                "t": 0.5,
                "colorIndex": 1,
                "occupied": true,
                "focused": true,
                "urgent": false,
                "label": "C2",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "Browser",
                "windowId": "win-web",
                "columnIndex": 1
            },
            {
                "id": "col-3",
                "x": 0.70,
                "y": 0.0,
                "w": 0.30,
                "h": 1.0,
                "t": 0.9,
                "colorIndex": 2,
                "occupied": true,
                "focused": false,
                "urgent": false,
                "label": "C3",
                "appId": "folder",
                "iconName": "folder",
                "title": "Files",
                "windowId": "win-files",
                "columnIndex": 2
            }
        ]

        signal changed

        function setMode(nextMode: int): void {
            mode = nextMode;
            if (nextMode === 0) {
                cells = snappingCells;
                lens = {};
                overflowLeft = 0;
                overflowRight = 0;
            } else if (nextMode === 2) {
                cells = scrollingCells;
                lens = {
                    "x": 0.16,
                    "w": 0.64,
                    "vertical": false
                };
                overflowLeft = 1;
                overflowRight = 2;
            } else {
                cells = tilingCells;
                lens = {};
                overflowLeft = 0;
                overflowRight = 0;
            }
            changed();
        }
    }

    QtObject {
        id: mockNavigatorMap

        property int mode: 1
        readonly property var cells: mockMiniatureModel.tilingCells
        readonly property var windows: [
            {
                "id": "tile-1",
                "windowId": "win-term",
                "appId": "utilities-terminal",
                "iconName": "utilities-terminal",
                "title": "Terminal (workspace build)",
                "occupied": true,
                "focused": true,
                "urgent": false,
                "offscreen": false,
                "minimized": false,
                "colorIndex": 0,
                "columnIndex": 0
            },
            {
                "id": "tile-2",
                "windowId": "win-web",
                "appId": "internet-web-browser",
                "iconName": "internet-web-browser",
                "title": "Qt Quick Documentation",
                "occupied": true,
                "focused": false,
                "urgent": false,
                "offscreen": false,
                "minimized": false,
                "colorIndex": 1,
                "columnIndex": 1
            },
            {
                "id": "tile-3",
                "windowId": "win-files",
                "appId": "folder",
                "iconName": "folder",
                "title": "Project Assets",
                "occupied": true,
                "focused": false,
                "urgent": true,
                "offscreen": false,
                "minimized": false,
                "colorIndex": 2,
                "columnIndex": 2
            },
            {
                "id": "tile-4",
                "windowId": "win-audio",
                "appId": "audio-x-generic",
                "iconName": "audio-x-generic",
                "title": "Audio Mixer",
                "occupied": true,
                "focused": false,
                "urgent": false,
                "offscreen": true,
                "minimized": false,
                "colorIndex": 3,
                "columnIndex": 3
            }
        ]
        readonly property var lens: mode === 2 ? ({
                "x": 0.1,
                "w": 0.65,
                "vertical": false
            }) : ({})

        function activate(id: string): void {
            story.lastNavigatorAction = "Activated cell " + id;
        }

        function activateNavigationWindow(windowId: string): void {
            story.lastNavigatorAction = "Activated window " + windowId;
        }

        function moveCell(fromId: string, toId: string): void {
            story.lastNavigatorAction = "Moved " + fromId + " to " + toId;
        }

        function placeNavigationWindowInZone(windowId: string, zoneId: string): void {
            story.lastNavigatorAction = "Placed " + windowId + " into " + zoneId;
        }

        function tabCell(fromId: string, toId: string): void {
            story.lastNavigatorAction = "Tabbed " + fromId + " onto " + toId;
        }
    }

    Variant {
        name: "ThemeSync polarity toggle"
        surface: true

        Design.PushButton {
            icon.name: Appearance.light ? "sun" : "moon"
            text: Appearance.light ? "Light" : "Dark"
            onClicked: {
                story.polarityOverride = Appearance.light ? "dark" : "light";
                story.syncFromToolbar();
            }
        }
    }

    Variant {
        name: "WindowMapCard: normal, selected, cursor, tab drop target, empty zone and WindowThumbnail fallback"
        surface: true

        Flow {
            width: 960
            spacing: Tokens.spacing_m

            WindowMapCard {
                width: 170
                height: 108
                colorIndex: 0
                livePreview: false
                windowInfo: ({
                        "windowId": "win-1",
                        "appId": "utilities-terminal",
                        "iconName": "utilities-terminal",
                        "title": "Terminal",
                        "occupied": true
                    })
            }

            WindowMapCard {
                width: 170
                height: 108
                colorIndex: 1
                selected: true
                livePreview: false
                windowInfo: ({
                        "windowId": "win-2",
                        "appId": "internet-web-browser",
                        "iconName": "internet-web-browser",
                        "title": "Selected window",
                        "occupied": true
                    })
            }

            WindowMapCard {
                width: 170
                height: 108
                colorIndex: 2
                cursor: true
                ringRoom: Tokens.spacing_xs
                livePreview: false
                windowInfo: ({
                        "windowId": "win-3",
                        "appId": "folder",
                        "iconName": "folder",
                        "title": "Keyboard cursor",
                        "occupied": true
                    })
            }

            WindowMapCard {
                width: 170
                height: 108
                colorIndex: 3
                tabDropTarget: true
                livePreview: false
                windowInfo: ({
                        "windowId": "win-4",
                        "appId": "audio-x-generic",
                        "iconName": "audio-x-generic",
                        "title": "Tab drop target",
                        "occupied": true
                    })
            }

            WindowMapCard {
                width: 170
                height: 108
                colorIndex: 0
                livePreview: false
                windowInfo: ({
                        "occupied": false,
                        "zoneNumber": 3
                    })
            }

            Rectangle {
                width: 220
                height: 108
                radius: Math.min(Tokens.radius_m, Appearance.radius)
                color: Appearance.recess
                border.width: 1
                border.color: Appearance.outline
                clip: true

                WindowThumbnail {
                    id: sampleThumbnail

                    anchors.fill: parent
                    windowId: "sample-window-1"
                    active: true
                    fillMode: WindowThumbnail.PreserveAspectCrop
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - Tokens.spacing_l
                    visible: !sampleThumbnail.hasFrame
                    spacing: Tokens.spacing_xs

                    ShellIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Tokens.spacing_xl
                        height: Tokens.spacing_xl
                        source: "preferences-system-windows"
                        color: Appearance.muted
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "WindowThumbnail (" + story.thumbnailStatusLabel(sampleThumbnail.status) + ")"
                        color: Appearance.text
                        font.family: Tokens.font_family_mono
                        font.pixelSize: Tokens.font_size_label_s
                        font.weight: Design.Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "Fallback when no compositor capture attaches."
                        color: Appearance.muted
                        font.family: Tokens.font_family_ui
                        font.pixelSize: Tokens.font_size_label_s
                        font.weight: Design.Metrics.weightBody
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    Variant {
        name: "WindowMapCard rows: normal, urgent and offscreen"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            WindowMapCard {
                width: 240
                row: true
                colorIndex: 0
                livePreview: false
                windowInfo: ({
                        "windowId": "row-1",
                        "appId": "utilities-terminal",
                        "iconName": "utilities-terminal",
                        "title": "Row card (normal)",
                        "occupied": true
                    })
            }

            WindowMapCard {
                width: 240
                row: true
                colorIndex: 2
                livePreview: false
                windowInfo: ({
                        "windowId": "row-2",
                        "appId": "folder",
                        "iconName": "folder",
                        "title": "Row card (urgent)",
                        "occupied": true,
                        "urgent": true
                    })
            }

            WindowMapCard {
                width: 240
                row: true
                colorIndex: 3
                livePreview: false
                windowInfo: ({
                        "windowId": "row-3",
                        "appId": "audio-x-generic",
                        "iconName": "audio-x-generic",
                        "title": "Row card (offscreen)",
                        "occupied": true,
                        "offscreen": true
                    })
            }
        }
    }

    Variant {
        name: "PlacementMiniature: interactive, continuous edges and bar chip scale"
        surface: true

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                Design.PushButton {
                    text: "Snapping"
                    highlighted: mockMiniatureModel.mode === 0
                    onClicked: mockMiniatureModel.setMode(0)
                }

                Design.PushButton {
                    text: "Tiling"
                    highlighted: mockMiniatureModel.mode === 1
                    onClicked: mockMiniatureModel.setMode(1)
                }

                Design.PushButton {
                    text: "Scrolling"
                    highlighted: mockMiniatureModel.mode === 2
                    onClicked: mockMiniatureModel.setMode(2)
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    leftPadding: Tokens.spacing_m
                    text: story.lastMiniatureAction
                    color: Appearance.muted
                    font.family: Tokens.font_family_mono
                    font.pixelSize: Tokens.font_size_label_s
                    font.weight: Design.Metrics.weightBody
                }
            }

            Row {
                spacing: Tokens.spacing_l

                PlacementMiniature {
                    id: interactiveMiniature

                    implicitWidth: 288
                    model: mockMiniatureModel
                    interactive: true
                    labels: true
                    ground: Appearance.card
                    selectedCellId: "tile-1"
                    onCellClicked: id => {
                        selectedCellId = id;
                        story.lastMiniatureAction = "Selected cell " + id;
                    }

                    Connections {
                        target: mockMiniatureModel

                        function onChanged(): void {
                            const current = mockMiniatureModel.cells || [];
                            if (!current.some(cell => cell.id === interactiveMiniature.selectedCellId))
                                interactiveMiniature.selectedCellId = current.length > 0 ? current[0].id : "";
                        }
                    }
                }

                PlacementMiniature {
                    implicitWidth: 224
                    model: mockMiniatureModel
                    separatedCells: false
                    labels: true
                    ground: Appearance.card
                }

                PlacementMiniature {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: 72
                    model: mockMiniatureModel
                    ground: Appearance.card
                }
            }
        }
    }

    Variant {
        name: "WorkspaceNavigator: tiling view and scrolling strip"

        Column {
            width: 820
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                Design.PushButton {
                    text: "Tiling view"
                    highlighted: mockNavigatorMap.mode === 1
                    onClicked: mockNavigatorMap.mode = 1
                }

                Design.PushButton {
                    text: "Scrolling strip"
                    highlighted: mockNavigatorMap.mode === 2
                    onClicked: mockNavigatorMap.mode = 2
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    leftPadding: Tokens.spacing_m
                    text: story.lastNavigatorAction
                    color: Appearance.muted
                    font.family: Tokens.font_family_mono
                    font.pixelSize: Tokens.font_size_label_s
                    font.weight: Design.Metrics.weightBody
                }
            }

            ShellSurface {
                width: parent.width
                height: navigator.implicitHeight + Tokens.spacing_l * 2
                shadowed: false

                WorkspaceNavigator {
                    id: navigator

                    anchors.fill: parent
                    anchors.margins: Tokens.spacing_l
                    map: mockNavigatorMap
                    livePreviews: false
                    selectOnly: false
                    onSelectedIdChanged: {
                        if (selectedId !== "")
                            story.lastNavigatorAction = "Selected window " + selectedId;
                    }
                }
            }
        }
    }
}
