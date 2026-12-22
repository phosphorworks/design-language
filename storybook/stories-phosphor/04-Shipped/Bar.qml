// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Layouts
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Bar

// Shipped bar chrome, drawer cards, detail primitives and quick panels from Phosphor.Bar.
Story {
    id: story

    property string polarityOverride: ""
    property string lastAction: "Interact with any bar control or panel"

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

    QtObject {
        id: mockStatusIcons

        readonly property bool showBatteryPercentage: false
        readonly property var shownIcons: [
            {
                "id": "network",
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

        property var volumes: [0.68]
        property bool muted: false

        function setVolume(value: real): void {
            volumes = [Math.max(0, Math.min(1, value))];
            story.lastAction = "Output volume set to " + Math.round(volumes[0] * 100) + "%";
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

                        notification: ({
                                "id": 1,
                                "appName": "Build Watcher",
                                "summary": "Workspace build succeeded",
                                "body": "All 10 shipped modules compiled cleanly.",
                                "urgency": 1
                            })
                        onOpenInboxRequested: story.lastAction = "Opened notification inbox"
                        onDismissRequested: id => story.lastAction = "Dismissed drawer toast " + id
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
                    }
                }
            }
        }
    }

    Variant {
        name: "PanelFrame and detail primitives: DetailCard, DetailDeviceRow, DetailVolume, DetailSwitch and DetailNotice"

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

                    DetailCard {
                        width: parent.width
                        title: "Studio Monitors"
                        kicker: "DEFAULT OUTPUT"
                        description: "48 kHz stereo optical stream."
                        iconName: "audio-card"
                        status: "Active"
                    }

                    DetailVolume {
                        width: parent.width
                        node: mockAudioNode
                        label: "Master output"
                    }

                    DetailSectionHeading {
                        width: parent.width
                        title: "Devices"
                        actionText: "Refresh"
                        onActivated: story.lastAction = "Refreshed audio devices"
                    }

                    DetailDeviceRow {
                        width: parent.width
                        title: "Studio Monitors"
                        subtitle: "USB Audio Interface"
                        iconName: "audio-speakers"
                        selected: true
                        radio: true
                    }

                    DetailDeviceRow {
                        width: parent.width
                        title: "Headphones"
                        subtitle: "Front panel jack"
                        iconName: "audio-headphones"
                        radio: true
                    }
                }
            }

            PanelFrame {
                title: "Panel states"
                subtitle: "Switch, notice and empty state"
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

                    DetailNotice {
                        width: parent.width
                        text: "Changes apply immediately across connected outputs."
                    }

                    DetailNotice {
                        width: parent.width
                        text: "Hardware radio switch prevents wireless changes."
                        error: true
                    }

                    DetailEmptyState {
                        width: parent.width
                        title: "No paired devices"
                        description: "Turn on pairing mode on a nearby accessory."
                        iconName: "network-bluetooth"
                        actionText: "Scan again"
                        onActivated: story.lastAction = "Started accessory scan"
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
