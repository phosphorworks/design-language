// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Layouts
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.ControlCenter

// Shipped ControlCenter surface, connection Tiles, SliderTiles and DetailPanel from Phosphor.ControlCenter.
Story {
    id: story

    property string polarityOverride: ""
    property string lastAction: "Toggle a tile or drag a level slider"
    property bool wifiActive: true
    property bool bluetoothActive: false
    property real volumeLevel: 68
    property real brightnessLevel: 82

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

    ThemeSync {}

    Component {
        id: wifiTileComponent

        Tile {
            iconName: story.wifiActive ? "wifi" : "wifiOff"
            label: "Wi-Fi"
            value: story.wifiActive ? "Studio-5G" : ""
            sublabel: story.wifiActive ? "Connected" : "Off"
            active: story.wifiActive
            detailPanelId: "network"
            controlGroup: "connections"
            onToggled: {
                story.wifiActive = !story.wifiActive;
                story.lastAction = story.wifiActive ? "Wi-Fi turned on" : "Wi-Fi turned off";
            }
        }
    }

    Component {
        id: bluetoothTileComponent

        Tile {
            iconName: "bluetooth"
            label: "Bluetooth"
            value: story.bluetoothActive ? "Headphones" : ""
            sublabel: story.bluetoothActive ? "Connected to Headphones" : "Off"
            active: story.bluetoothActive
            detailPanelId: "bluetooth"
            controlGroup: "connections"
            onToggled: {
                story.bluetoothActive = !story.bluetoothActive;
                story.lastAction = story.bluetoothActive ? "Bluetooth turned on" : "Bluetooth turned off";
            }
        }
    }

    Component {
        id: volumeSliderComponent

        SliderTile {
            iconName: story.volumeLevel <= 0 ? "volumeMute" : story.volumeLevel < 50 ? "volumeLow" : "volume"
            label: "Volume"
            value: story.volumeLevel
            readout: Math.round(story.volumeLevel) + "%"
            detailPanelId: "audio"
            controlGroup: "levels"
            onMoved: next => {
                story.volumeLevel = Math.round(next);
                story.lastAction = "Volume set to " + story.volumeLevel + "%";
            }
        }
    }

    Component {
        id: brightnessSliderComponent

        SliderTile {
            iconName: "sun"
            label: "Brightness"
            value: story.brightnessLevel
            readout: Math.round(story.brightnessLevel) + "%"
            detailEnabled: false
            controlGroup: "levels"
            onMoved: next => {
                story.brightnessLevel = Math.round(next);
                story.lastAction = "Brightness set to " + story.brightnessLevel + "%";
            }
        }
    }

    QtObject {
        id: mockPlayer

        property bool isPlaying: true
        readonly property bool canControl: true
        readonly property bool canPlay: true
        readonly property bool canPause: true
        readonly property bool canGoNext: true
        readonly property string trackTitle: "Quiet Frequency"
        readonly property string trackArtist: "Signal Ensemble"
        readonly property string trackArtUrl: Qt.resolvedUrl("../../assets/cover-awake.jpg")

        function togglePlaying(): void {
            isPlaying = !isPlaying;
            story.lastAction = isPlaying ? "Resumed the track" : "Paused the track";
        }

        function next(): void {
            story.lastAction = "Skipped to the next track";
        }
    }

    QtObject {
        id: mockTileProvider

        function createTile(tileId: string, parent: Item): Item {
            if (tileId === "network")
                return wifiTileComponent.createObject(parent);
            if (tileId === "bluetooth")
                return bluetoothTileComponent.createObject(parent);
            if (tileId === "audio")
                return volumeSliderComponent.createObject(parent);
            if (tileId === "brightness")
                return brightnessSliderComponent.createObject(parent);
            return null;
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
        name: "Tile: active, inactive, without details and unavailable"
        surface: true

        Grid {
            columns: 2
            rowSpacing: Tokens.spacing_m
            columnSpacing: Tokens.spacing_l

            Tile {
                width: 320
                iconName: "wifi"
                label: "Wi-Fi"
                value: "Studio-5G"
                sublabel: "Connected"
                active: true
                detailPanelId: "network"
                onToggled: story.lastAction = "Toggled active Wi-Fi tile"
                onDetailRequested: story.lastAction = "Opened Wi-Fi details"
            }

            Tile {
                width: 320
                iconName: "bluetooth"
                label: "Bluetooth"
                sublabel: "Off"
                active: false
                detailPanelId: "bluetooth"
                onToggled: story.lastAction = "Toggled inactive Bluetooth tile"
                onDetailRequested: story.lastAction = "Opened Bluetooth details"
            }

            Tile {
                width: 320
                iconName: "shield"
                label: "Work VPN"
                sublabel: "Not connected"
                active: false
                detailEnabled: false
                onToggled: story.lastAction = "Toggled VPN tile"
            }

            Tile {
                width: 320
                iconName: "phone"
                label: "Cellular"
                sublabel: "No modem detected"
                available: false
                detailEnabled: false
            }
        }
    }

    Variant {
        name: "SliderTile: active volume, muted audio, brightness and unavailable"
        surface: true

        Grid {
            columns: 2
            rowSpacing: Tokens.spacing_m
            columnSpacing: Tokens.spacing_l

            SliderTile {
                width: 340
                iconName: "volume"
                label: "Output"
                value: story.volumeLevel
                readout: Math.round(story.volumeLevel) + "%"
                detailPanelId: "audio"
                onMoved: next => {
                    story.volumeLevel = Math.round(next);
                    story.lastAction = "SliderTile volume set to " + story.volumeLevel + "%";
                }
            }

            SliderTile {
                width: 340
                iconName: "volumeMute"
                label: "Output"
                value: 45
                readout: "Muted"
                detailPanelId: "audio"
            }

            SliderTile {
                width: 340
                iconName: "sun"
                label: "Brightness"
                value: story.brightnessLevel
                readout: Math.round(story.brightnessLevel) + "%"
                detailEnabled: false
                onMoved: next => {
                    story.brightnessLevel = Math.round(next);
                    story.lastAction = "SliderTile brightness set to " + story.brightnessLevel + "%";
                }
            }

            SliderTile {
                width: 340
                iconName: "screen"
                label: "External monitor"
                value: 50
                readout: "Unavailable"
                available: false
                detailEnabled: false
            }
        }
    }

    Variant {
        name: "ControlCenter surface and DetailPanel drill-down"

        Row {
            spacing: Tokens.spacing_xl

            ControlCenter {
                id: shippedControlCenter

                provider: mockTileProvider
                tileIds: ["network", "bluetooth", "audio", "brightness"]
                focusEnabled: false
                focusAvailable: true
                nightLightAvailable: true
                nightLightEnabled: true
                darkModeEnabled: !Appearance.light
                airplaneEnabled: false
                batteryAvailable: true
                batteryCharging: true
                batterySummary: "84%"
                batteryTime: "Full in 40 min"
                powerProfile: "balanced"
                mediaPlayer: mockPlayer
                wallpaperSummary: "Obsidian Horizon"
                onFocusToggled: {
                    focusEnabled = !focusEnabled;
                    story.lastAction = focusEnabled ? "Do not disturb is on" : "Do not disturb is off";
                }
                onNightLightToggled: {
                    nightLightEnabled = !nightLightEnabled;
                    story.lastAction = nightLightEnabled ? "Night light enabled" : "Night light disabled";
                }
                onDarkModeToggled: {
                    story.polarityOverride = Appearance.light ? "dark" : "light";
                    story.syncFromToolbar();
                }
                onAirplaneToggled: {
                    airplaneEnabled = !airplaneEnabled;
                    story.lastAction = airplaneEnabled ? "Airplane mode enabled" : "Airplane mode disabled";
                }
                onPanelRequested: panelId => story.lastAction = "ControlCenter requested panel " + panelId
                onCloseRequested: story.lastAction = "ControlCenter close requested"
            }

            ShellSurface {
                width: 360
                height: 220

                DetailPanel {
                    id: detailPreview

                    anchors.fill: parent
                    anchors.margins: Tokens.spacing_l
                    tileId: "network"
                    title: "Wi-Fi details"
                    open: true
                    onDismissed: reason => {
                        void reason;
                        story.lastAction = "DetailPanel dismissed";
                    }

                    Column {
                        width: parent.width
                        spacing: Tokens.spacing_s

                        Text {
                            width: parent.width
                            text: "Connected to Studio-5G (5 GHz, WPA3)."
                            color: Appearance.text
                            font.family: Tokens.font_family_ui
                            font.pixelSize: Tokens.font_size_body_s
                            font.weight: Design.Metrics.weightBody
                            wrapMode: Text.WordWrap
                        }

                        Text {
                            width: parent.width
                            text: "Signal strength is 92% with 433 Mbps link rate."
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
    }

    // The host refused a tile, and the reason shows at the end where the panel grows. So nothing moves.
    component RefusedControlCenter: ControlCenter {
        provider: mockTileProvider
        tileIds: ["network", "bluetooth", "audio", "brightness"]
        nightLightAvailable: true
        darkModeEnabled: !Appearance.light
        batteryAvailable: true
        batterySummary: "84%"
        batteryTime: "6 h 10 min"
        powerProfile: "balanced"
        mediaPlayer: mockPlayer
        wallpaperSummary: "Obsidian Horizon"
    }

    Variant {
        name: "ControlCenter: a tile that cannot change, with the bar at the top"

        Row {
            spacing: Tokens.spacing_xl

            RefusedControlCenter {
                growsUp: false
                refusal: "Could not turn on the night light. nightlight.json has a mistake."
            }

            RefusedControlCenter {
                growsUp: false
                refusal: (Appearance.light ? "Could not turn on dark mode." : "Could not turn off dark mode.") + " appearance.json has a mistake."
            }

            RefusedControlCenter {
                growsUp: false
                refusal: "Could not turn on airplane mode. The system refused it."
            }
        }
    }

    Variant {
        name: "ControlCenter: a tile that cannot change, with the bar at the bottom"

        RefusedControlCenter {
            growsUp: true
            refusal: "Could not turn on the night light. nightlight.json has a mistake."
        }
    }
}
