// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Layouts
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
    property bool volumeMuted: false
    property real brightnessLevel: 82

    function toolbarValues(): var {
        const scheme = polarityOverride !== "" ? polarityOverride : Session.globals.scheme;
        const light = scheme === "light" || (scheme === "system" && Qt.styleHints.colorScheme === Qt.ColorScheme.Light);
        const material = light ? "light" : (Session.globals.material === "solid" ? "solid" : "glass");
        const radius = Math.max(4, Math.min(24, Math.round(Session.globals.corners)));
        return {
            "material": material,
            "density": Session.globals.density === "compact" ? "compact" : "comfortable",
            "radius": radius,
            "glow": Session.globals.glow === true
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
            iconName: "network-wireless"
            label: "Wi-Fi"
            sublabel: story.wifiActive ? "Studio-5G" : "Disconnected"
            active: story.wifiActive
            detailPanelId: "network"
            controlGroup: "connections"
            onToggled: {
                story.wifiActive = !story.wifiActive;
                story.lastAction = story.wifiActive ? "Wi-Fi connected" : "Wi-Fi disconnected";
            }
        }
    }

    Component {
        id: bluetoothTileComponent

        Tile {
            iconName: "network-bluetooth"
            label: "Bluetooth"
            sublabel: story.bluetoothActive ? "Headphones" : "Off"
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
            iconName: story.volumeMuted || story.volumeLevel <= 0 ? "audio-volume-muted" : "audio-volume-high"
            label: "Volume"
            deviceName: "Studio Monitors"
            value: story.volumeLevel
            readout: story.volumeMuted ? "Muted" : Math.round(story.volumeLevel) + "%"
            muted: story.volumeMuted
            hasIconAction: true
            detailPanelId: "audio"
            controlGroup: "levels"
            onMoved: next => {
                story.volumeLevel = Math.round(next);
                story.volumeMuted = false;
                story.lastAction = "Volume set to " + story.volumeLevel + "%";
            }
            onIconActivated: {
                story.volumeMuted = !story.volumeMuted;
                story.lastAction = story.volumeMuted ? "Volume muted" : "Volume unmuted";
            }
        }
    }

    Component {
        id: brightnessSliderComponent

        SliderTile {
            iconName: "brightness-high"
            label: "Brightness"
            deviceName: "Built-in display"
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

            ShellButton {
                iconName: Appearance.light ? "weather-clear" : "weather-clear-night"
                text: Appearance.light ? "Light" : "Dark"
                onClicked: {
                    story.polarityOverride = Appearance.light ? "dark" : "light";
                    story.syncFromToolbar();
                }
            }

            ShellButton {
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
            }
        }
    }

    Variant {
        name: "Tile: active, inactive, pending and unavailable states"
        surface: true

        Grid {
            columns: 2
            rowSpacing: Tokens.spacing_m
            columnSpacing: Tokens.spacing_l

            Tile {
                width: 320
                iconName: "network-wireless"
                label: "Wi-Fi"
                sublabel: "Studio-5G"
                active: true
                railT: 0.15
                detailPanelId: "network"
                onToggled: story.lastAction = "Toggled active Wi-Fi tile"
                onDetailRequested: story.lastAction = "Opened Wi-Fi details"
            }

            Tile {
                width: 320
                iconName: "network-bluetooth"
                label: "Bluetooth"
                sublabel: "Off"
                active: false
                railT: 0.4
                detailPanelId: "bluetooth"
                onToggled: story.lastAction = "Toggled inactive Bluetooth tile"
                onDetailRequested: story.lastAction = "Opened Bluetooth details"
            }

            Tile {
                width: 320
                iconName: "network-vpn"
                label: "Work VPN"
                sublabel: "Connecting"
                active: false
                pending: true
                railT: 0.65
                detailEnabled: false
                onToggled: story.lastAction = "Toggled pending VPN tile"
            }

            Tile {
                width: 320
                iconName: "network-mobile-100"
                label: "Cellular"
                sublabel: "No modem detected"
                available: false
                railT: 0.85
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
                iconName: "audio-volume-high"
                label: "Output"
                deviceName: "Studio Monitors"
                value: story.volumeLevel
                readout: Math.round(story.volumeLevel) + "%"
                hasIconAction: true
                railT: 0.25
                detailPanelId: "audio"
                onMoved: next => {
                    story.volumeLevel = Math.round(next);
                    story.lastAction = "SliderTile volume set to " + story.volumeLevel + "%";
                }
                onIconActivated: story.lastAction = "Mute button pressed on SliderTile"
            }

            SliderTile {
                width: 340
                iconName: "audio-volume-muted"
                label: "Output"
                deviceName: "Headphones"
                value: 45
                readout: "Muted"
                muted: true
                hasIconAction: true
                railT: 0.5
                detailPanelId: "audio"
            }

            SliderTile {
                width: 340
                iconName: "brightness-high"
                label: "Brightness"
                deviceName: "Built-in display"
                value: story.brightnessLevel
                readout: Math.round(story.brightnessLevel) + "%"
                railT: 0.72
                detailEnabled: false
                onMoved: next => {
                    story.brightnessLevel = Math.round(next);
                    story.lastAction = "SliderTile brightness set to " + story.brightnessLevel + "%";
                }
            }

            SliderTile {
                width: 340
                iconName: "display-brightness"
                label: "External monitor"
                deviceName: "DDC unavailable"
                value: 50
                readout: "Unavailable"
                available: false
                railT: 0.9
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
                darkModeSummary: Appearance.light ? "Light" : "Dark"
                airplaneEnabled: false
                airplaneSummary: "Off"
                batterySummary: "84% charging"
                powerSummary: "Balanced"
                notificationSummary: "3 unread"
                wallpaperSummary: "Obsidian Horizon"
                onFocusToggled: {
                    focusEnabled = !focusEnabled;
                    story.lastAction = focusEnabled ? "Focus mode enabled" : "Focus mode disabled";
                }
                onNightLightToggled: {
                    nightLightEnabled = !nightLightEnabled;
                    story.lastAction = nightLightEnabled ? "Night light enabled" : "Night light disabled";
                }
                onPanelRequested: panelId => story.lastAction = "ControlCenter requested panel " + panelId
                onCloseRequested: story.lastAction = "ControlCenter close requested"
            }

            ShellSurface {
                width: 360
                height: 220
                accented: true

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
                            wrapMode: Text.WordWrap
                        }

                        Text {
                            width: parent.width
                            text: "Signal strength is 92% with 433 Mbps link rate."
                            color: Appearance.muted
                            font.family: Tokens.font_family_ui
                            font.pixelSize: Tokens.font_size_label_s
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }
}
