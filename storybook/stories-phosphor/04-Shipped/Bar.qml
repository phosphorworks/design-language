// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Layouts
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Bar
import Phosphor.Service.UPower

// Shipped bar chrome, drawer cards, page parts and quick panels from Phosphor.Bar.
Story {
    id: story

    property string polarityOverride: ""
    property string lastAction: "Interact with any bar control or panel"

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

    QtObject {
        id: mockStatusIcons

        readonly property bool showBatteryPercentage: false
        readonly property var shownIcons: [
            {
                "id": "wifi",
                "title": "Wi-Fi",
                "summary": "Studio-5G",
                "iconName": "network-wireless",
                "off": false,
                "attention": false
            },
            {
                "id": "bluetooth",
                "title": "Bluetooth",
                "summary": "On",
                "iconName": "network-bluetooth",
                "off": false,
                "attention": false
            },
            {
                "id": "audio",
                "title": "Audio",
                "summary": "68%",
                "iconName": "audio-volume-high",
                "off": false,
                "attention": false
            }
        ]
        readonly property var overflowIcons: [
            {
                "id": "nightlight",
                "title": "Night light",
                "summary": "On",
                "iconName": "brightness-high",
                "off": false,
                "attention": false
            }
        ]
    }

    QtObject {
        id: mockAudioNode

        readonly property var volumes: [volumeLevel]
        property real volumeLevel: 0.68
        property bool muted: false

        function setVolumeLevel(value: real): void {
            volumeLevel = value;
            story.lastAction = "Output volume set to " + Math.round(value * 100) + "%";
        }

        function setMuted(value: bool): void {
            muted = value;
            story.lastAction = muted ? "Output muted" : "Output unmuted";
        }
    }

    QtObject {
        id: mockDarkMode

        property string mode: "dark"
        property bool systemAvailable: true
        property bool systemKnown: true
        property bool systemDark: true
        property bool previewActive: false
        property string error: ""
        readonly property bool effectiveDark: mode === "dark" || (mode === "system" && systemDark)

        function setMode(nextMode: string): void {
            mode = nextMode;
            story.lastAction = "Dark mode set to " + nextMode;
        }

        function refresh(): void {
            story.lastAction = "Refreshed system appearance preference";
        }
    }

    QtObject {
        id: mockPowerProfiles

        property bool powerAvailable: true
        property bool powerPending: false
        property string powerError: ""
        property string powerProfile: "balanced"
        property string performanceDegraded: ""
        readonly property var powerProfiles: ["power-saver", "balanced", "performance"]

        function setPowerProfile(profile: string): void {
            powerProfile = profile;
            story.lastAction = "Power profile set to " + profile;
        }

        function refreshPower(): void {
            story.lastAction = "Refreshed power profiles";
        }
    }

    QtObject {
        id: mockBattery

        readonly property bool available: true
        readonly property bool pending: false
        readonly property var displayDevice: ({
                "isPresent": true,
                "percentage": 82,
                "state": UPowerDevice.Discharging,
                "timeToEmpty": 12000,
                "timeToFull": 0
            })
    }

    QtObject {
        id: mockAirplane

        property bool available: true
        property bool enabled: false
        property bool pending: false
        property string error: ""
        property bool restoreAvailable: false
        property bool wifiAvailable: true
        property bool wifiHardwareEnabled: true
        property bool wifiEnabled: true
        property bool bluetoothAvailable: true
        property bool bluetoothEnabled: true
        property bool wwanAvailable: false
        property bool wwanHardwareEnabled: false
        property bool wwanEnabled: false

        function setEnabled(next: bool): void {
            enabled = next;
            wifiEnabled = !next;
            bluetoothEnabled = !next;
            story.lastAction = next ? "Airplane mode turned on" : "Airplane mode turned off";
        }

        function setWifiEnabled(next: bool): void {
            wifiEnabled = next;
            if (next)
                enabled = false;
            story.lastAction = next ? "Wi-Fi turned on" : "Wi-Fi turned off";
        }

        function setBluetoothEnabled(next: bool): void {
            bluetoothEnabled = next;
            story.lastAction = next ? "Bluetooth turned on" : "Bluetooth turned off";
        }

        function setWwanEnabled(next: bool): void {
            wwanEnabled = next;
        }

        function restoreRadios(): void {
            enabled = false;
            wifiEnabled = true;
            bluetoothEnabled = true;
            restoreAvailable = false;
        }

        function refresh(): void {
            story.lastAction = "Refreshed wireless radios";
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
                font.weight: Design.Metrics.weightBody
            }
        }
    }

    Variant {
        name: "Bar triggers: LauncherButton, AppearanceButton, NotificationButton, PowerButton and ControlCenterButton"
        surface: true

        Row {
            spacing: Tokens.spacing_l

            LauncherButton {
                anchors.verticalCenter: parent.verticalCenter
                onActivated: story.lastAction = "Launcher button activated"
            }

            AppearanceButton {
                anchors.verticalCenter: parent.verticalCenter
                onActivated: story.lastAction = "Appearance button activated"
            }

            NotificationButton {
                anchors.verticalCenter: parent.verticalCenter
                onActivated: story.lastAction = "Notification button activated"
            }

            NotificationButton {
                anchors.verticalCenter: parent.verticalCenter
                expanded: true
                onActivated: story.lastAction = "Expanded notification button activated"
            }

            PowerButton {
                anchors.verticalCenter: parent.verticalCenter
                onActivated: story.lastAction = "Power button activated"
            }

            PowerButton {
                anchors.verticalCenter: parent.verticalCenter
                expanded: true
                onActivated: story.lastAction = "Expanded power button activated"
            }

            ControlCenterButton {
                anchors.verticalCenter: parent.verticalCenter
                controller: mockStatusIcons
                onActivated: story.lastAction = "Control center button activated"
            }
        }
    }

    Variant {
        name: "OsdDrawerPanel and ToastDrawerCard: chip-anchored bar drawer surfaces"
        surface: true

        Column {
            spacing: Tokens.spacing_l

            Flow {
                width: 820
                spacing: Tokens.spacing_m

                ShellSurface {
                    width: osdVolume.implicitWidth
                    height: osdVolume.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdVolume

                        kind: "volume"
                        value: 68
                    }
                }

                ShellSurface {
                    width: osdMuted.implicitWidth
                    height: osdMuted.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdMuted

                        kind: "volume"
                        value: 0
                    }
                }

                ShellSurface {
                    width: osdBright.implicitWidth
                    height: osdBright.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdBright

                        kind: "brightness"
                        value: 84
                    }
                }

                ShellSurface {
                    width: osdMic.implicitWidth
                    height: osdMic.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdMic

                        kind: "mic"
                        active: false
                    }
                }

                ShellSurface {
                    width: osdCaps.implicitWidth
                    height: osdCaps.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdCaps

                        kind: "caps"
                        active: true
                    }
                }

                ShellSurface {
                    width: osdKeyboard.implicitWidth
                    height: osdKeyboard.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdKeyboard

                        kind: "keyboard"
                        value: 60
                    }
                }

                ShellSurface {
                    width: osdProfile.implicitWidth
                    height: osdProfile.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdProfile

                        kind: "profile"
                        profile: "performance"
                        text: "Performance"
                    }
                }

                ShellSurface {
                    width: osdTrack.implicitWidth
                    height: osdTrack.implicitHeight
                    shadowed: false

                    OsdDrawerPanel {
                        id: osdTrack

                        kind: "track"
                        text: "Quiet Frequency"
                        subtext: "Signal Ensemble"
                    }
                }
            }

            Flow {
                width: 820
                spacing: Tokens.spacing_m

                ShellSurface {
                    width: toastNormal.implicitWidth
                    height: toastNormal.implicitHeight
                    shadowed: false

                    ToastDrawerCard {
                        id: toastNormal

                        timeoutProgress: 0.6
                        notification: ({
                                "id": 1,
                                "appName": "Build Watcher",
                                "summary": "Workspace build succeeded",
                                "body": "All 10 shipped modules compiled cleanly.",
                                "actions": [
                                    {
                                        "key": "open",
                                        "label": "Open folder"
                                    }
                                ],
                                "urgency": 1
                            })
                        onOpenInboxRequested: story.lastAction = "Opened notification inbox"
                        onDismissRequested: id => story.lastAction = "Dismissed drawer toast " + id
                        onActionRequested: (id, key) => story.lastAction = "Activated " + key + " on drawer toast " + id
                    }
                }

                ShellSurface {
                    width: toastUrgent.implicitWidth
                    height: toastUrgent.implicitHeight
                    shadowed: false

                    ToastDrawerCard {
                        id: toastUrgent

                        notification: ({
                                "id": 2,
                                "appName": "Battery Monitor",
                                "summary": "Battery level low",
                                "body": "12% remaining on internal cell.",
                                "urgency": 2
                            })
                        onOpenInboxRequested: story.lastAction = "Opened urgent notification"
                        onDismissRequested: id => story.lastAction = "Dismissed drawer toast " + id
                        onActionRequested: (id, key) => story.lastAction = "Activated " + key + " on drawer toast " + id
                    }
                }
            }
        }
    }

    Variant {
        name: "PanelFrame and page parts: PanelCard, PanelRow, PanelVolume, PanelMessage, PanelProblem, PanelDim and DetailSwitch"

        Row {
            spacing: Tokens.spacing_l

            PanelFrame {
                title: "Audio output"
                subtitle: "2 devices ready"
                iconName: "audio-volume-high"
                panelWidth: 360
                maxBodyHeight: 520

                Column {
                    width: parent.width
                    spacing: Tokens.spacing_m

                    PanelCard {
                        title: "Studio Monitors"
                        description: "48 kHz stereo optical stream"
                        value: "Active"
                        icon: "volume"
                        status: "Default output"

                        PanelFact {
                            label: "Latency"
                            value: "12 ms"
                        }
                    }

                    PanelVolume {
                        node: mockAudioNode
                        name: "Master output"
                        label: "Master output"
                    }

                    Column {
                        width: parent.width

                        PanelRow {
                            icon: "volume"
                            text: "Studio Monitors"
                            description: "USB Audio Interface"
                            selected: true
                            radio: true
                            onClicked: story.lastAction = "Selected Studio Monitors"
                        }

                        PanelRow {
                            icon: "headphones"
                            text: "Headphones"
                            description: "Front panel jack"
                            radio: true
                            onClicked: story.lastAction = "Selected Headphones"
                        }
                    }
                }
            }

            PanelFrame {
                title: "Panel states"
                subtitle: "Switch, message, problem and empty state"
                iconName: "preferences-system"
                panelWidth: 340
                maxBodyHeight: 520

                Column {
                    width: parent.width
                    spacing: Tokens.spacing_m

                    RowLayout {
                        width: parent.width

                        DetailText {
                            Layout.fillWidth: true
                            text: "Keep panel pinned while editing"
                        }

                        DetailSwitch {
                            id: sampleSwitch

                            Accessible.name: "Keep panel pinned while editing"
                            on: true
                            onClicked: {
                                on = !on;
                                story.lastAction = on ? "Sample switch turned on" : "Sample switch turned off";
                            }
                        }
                    }

                    PanelMessage {
                        text: "Hardware radio switch prevents wireless changes."
                    }

                    PanelProblem {
                        text: "The scan did not start."
                        action: "Scan again"
                        onActivated: story.lastAction = "Started accessory scan"
                    }

                    PanelDim {
                        icon: "bluetooth"
                        text: "No paired devices"
                    }
                }
            }
        }
    }

    Variant {
        name: "QuickDetailFrame panels: DarkModePanel, PowerProfilesPanel and AirplanePanel"

        Flow {
            width: 860
            spacing: Tokens.spacing_l

            DarkModePanel {
                controller: mockDarkMode
                panelWidth: 390
                onAppearanceRequested: page => story.lastAction = "Requested appearance page " + page
            }

            PowerProfilesPanel {
                controller: mockPowerProfiles
                serviceHost: mockBattery
                panelWidth: 390
                onPanelRequested: panelId => story.lastAction = "Requested panel " + panelId
            }

            AirplanePanel {
                controller: mockAirplane
                panelWidth: 390
            }
        }
    }
}
