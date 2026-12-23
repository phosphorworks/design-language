// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Layouts
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Power
import Phosphor.Polkit
import Phosphor.Lock
import Phosphor.Picker
import Phosphor.Service.Session

// Shipped session, authentication, lock and appearance picker surfaces from Phosphor.Power,
// Phosphor.Polkit, Phosphor.Lock and Phosphor.Picker.
Story {
    id: story

    property string polarityOverride: ""
    property string lastAction: "Interact with any overlay or dialog"
    property string polkitPhase: "prompt"
    property string lockPhase: "idle"
    readonly property date fixedClock: new Date(2026, 9, 14, 14, 32, 0)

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

    SessionHost {
        id: fullSession

        canPowerOff: SessionHost.Yes
        canReboot: SessionHost.Yes
        canSuspend: SessionHost.Yes
        canHibernate: SessionHost.Yes
        onLastActionChanged: {
            if (lastAction !== "")
                story.lastAction = "PowerMenu invoked " + lastAction;
        }
    }

    SessionHost {
        id: desktopSession

        canPowerOff: SessionHost.Yes
        canReboot: SessionHost.Yes
        canSuspend: SessionHost.Yes
        canHibernate: SessionHost.No
        onLastActionChanged: {
            if (lastAction !== "")
                story.lastAction = "Desktop PowerMenu invoked " + lastAction;
        }
    }

    QtObject {
        id: mockKeyboard

        property bool capsLock: false
        property string layoutCode: "US"
        property string layoutName: "English (US)"
        property int layoutCount: 2
    }

    QtObject {
        id: mockPolkitRequest

        readonly property string actionId: "org.freedesktop.systemd1.manage-units"
        readonly property string message: "Enter your password to restart system services."
        readonly property string iconName: "dialog-password"
        readonly property string prompt: "Password:"
        readonly property bool echo: false
        readonly property var identities: ["unix-user:maya", "unix-user:root"]
        property int selectedIdentity: 0
    }

    QtObject {
        id: mockPolkitAgent

        readonly property var activeRequest: mockPolkitRequest
        // A wrong password asks again, so the prompt stays and has an error.
        readonly property string phase: story.polkitPhase === "wrong" ? "prompt" : story.polkitPhase
        readonly property bool inputReady: phase === "prompt"
        readonly property bool busy: story.polkitPhase === "checking"
        readonly property bool canRetry: story.polkitPhase === "unavailable"
        readonly property string lastError: story.polkitPhase === "wrong" ? "Incorrect password. Try again." : ""
        readonly property string info: ""
        readonly property string requesterProgram: "systemctl"
        readonly property string requesterResource: "phosphor-daemon.service"

        signal promptRequested(string prompt, bool echo)

        function respond(password: string): void {
            void password;
            story.polkitPhase = "success";
            story.lastAction = "Submitted polkit credentials";
        }

        function cancel(): void {
            story.polkitPhase = "prompt";
            promptRequested(mockPolkitRequest.prompt, mockPolkitRequest.echo);
            story.lastAction = "Canceled polkit request";
        }

        function retry(): void {
            story.polkitPhase = "prompt";
            promptRequested(mockPolkitRequest.prompt, mockPolkitRequest.echo);
            story.lastAction = "Retried polkit request";
        }

        function selectIdentity(index: int): void {
            mockPolkitRequest.selectedIdentity = index;
            story.lastAction = "Selected polkit identity " + index;
        }
    }

    QtObject {
        id: mockLockController

        property bool locked: true
        property string password: "••••••••"
        readonly property string phase: story.lockPhase
        readonly property string errorText: story.lockPhase === "error" ? "Authentication failed. Check your password." : ""

        function submit(): void {
            story.lockPhase = "authenticating";
            story.lastAction = "Submitted lock screen password";
        }

        function handleKey(event: var): bool {
            void event;
            return false;
        }
    }

    QtObject {
        id: mockPlayer

        property bool isPlaying: true
        readonly property bool canControl: true
        readonly property bool canPlay: true
        readonly property bool canPause: true
        readonly property bool canGoNext: true
        readonly property bool canGoPrevious: true
        readonly property string identity: "Sample Player"
        readonly property string trackTitle: "Quiet Frequency"
        readonly property string trackArtist: "Signal Ensemble"
        readonly property string trackAlbum: "Night Study"
        readonly property string trackArtUrl: ""

        function togglePlaying(): void {
            isPlaying = !isPlaying;
            story.lastAction = isPlaying ? "Resumed lock media" : "Paused lock media";
        }

        function next(): void {
            story.lastAction = "Skipped to next track";
        }

        function previous(): void {
            story.lastAction = "Returned to previous track";
        }
    }

    QtObject {
        id: mockLockSession

        readonly property int canSuspend: 1
        readonly property int canHibernate: 1
        readonly property int canReboot: 1
        readonly property int canPowerOff: 1

        function refreshCapabilities(): void {
        }

        function suspend(): void {
            story.lastAction = "LockPowerMenu invoked Sleep";
        }

        function hibernate(): void {
            story.lastAction = "LockPowerMenu invoked Hibernate";
        }

        function reboot(): void {
            story.lastAction = "LockPowerMenu invoked Restart";
        }

        function powerOff(): void {
            story.lastAction = "LockPowerMenu invoked Shut down";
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
        name: "Phosphor.Power: PowerMenu with full and desktop-only capabilities"
        surface: true

        Row {
            spacing: Tokens.spacing_xl

            ShellSurface {
                width: powerFull.implicitWidth + Tokens.spacing_l * 2
                height: powerFull.implicitHeight + Tokens.spacing_l * 2
                accented: true

                PowerMenu {
                    id: powerFull

                    anchors.centerIn: parent
                    session: fullSession
                    onCloseRequested: story.lastAction = "Full PowerMenu closed"
                }
            }

            ShellSurface {
                width: powerDesktop.implicitWidth + Tokens.spacing_l * 2
                height: powerDesktop.implicitHeight + Tokens.spacing_l * 2
                accented: true

                PowerMenu {
                    id: powerDesktop

                    anchors.centerIn: parent
                    session: desktopSession
                    onCloseRequested: story.lastAction = "Desktop PowerMenu closed"
                    Component.onCompleted: {
                        selectedId = "reboot";
                        armed = "reboot";
                    }
                }
            }
        }
    }

    Variant {
        name: "Phosphor.Polkit: PolkitPrompt, PolkitAction and phase states"

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                ShellButton {
                    text: "Ready"
                    highlighted: story.polkitPhase === "prompt"
                    onClicked: {
                        story.polkitPhase = "prompt";
                        mockPolkitAgent.promptRequested(mockPolkitRequest.prompt, mockPolkitRequest.echo);
                    }
                }

                ShellButton {
                    text: "Checking"
                    highlighted: story.polkitPhase === "checking"
                    onClicked: story.polkitPhase = "checking"
                }

                ShellButton {
                    text: "Wrong password"
                    highlighted: story.polkitPhase === "wrong"
                    onClicked: {
                        story.polkitPhase = "wrong";
                        mockPolkitAgent.promptRequested(mockPolkitRequest.prompt, mockPolkitRequest.echo);
                    }
                }

                ShellButton {
                    text: "Unavailable"
                    highlighted: story.polkitPhase === "unavailable"
                    onClicked: story.polkitPhase = "unavailable"
                }

                ShellButton {
                    text: "Success"
                    highlighted: story.polkitPhase === "success"
                    onClicked: story.polkitPhase = "success"
                }
            }

            Row {
                spacing: Tokens.spacing_xl

                PolkitPrompt {
                    agent: mockPolkitAgent
                    request: mockPolkitRequest
                    keyboard: mockKeyboard
                    requester: "System Services"
                    detailsOpen: true
                }

                Column {
                    spacing: Tokens.spacing_m

                    PolkitAction {
                        text: "Authenticate"
                        primary: true
                        onClicked: story.lastAction = "Pressed primary PolkitAction"
                    }

                    PolkitAction {
                        text: "Cancel"
                        onClicked: story.lastAction = "Pressed secondary PolkitAction"
                    }

                    PolkitAction {
                        text: "Disabled"
                        enabled: false
                    }
                }
            }
        }
    }

    Variant {
        name: "Phosphor.Lock: LockBackdrop, LockClock, LockCard, LockMedia and LockPowerMenu"

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                ShellButton {
                    text: "Idle"
                    highlighted: story.lockPhase === "idle"
                    onClicked: story.lockPhase = "idle"
                }

                ShellButton {
                    text: "Authenticating"
                    highlighted: story.lockPhase === "authenticating"
                    onClicked: story.lockPhase = "authenticating"
                }

                ShellButton {
                    text: "Error"
                    highlighted: story.lockPhase === "error"
                    onClicked: story.lockPhase = "error"
                }
            }

            Rectangle {
                width: 920
                height: 460
                radius: Tokens.radius_l
                color: Appearance.recess
                border.width: 1
                border.color: Appearance.outline
                clip: true

                LockBackdrop {
                    anchors.fill: parent
                }

                Row {
                    anchors.centerIn: parent
                    spacing: Tokens.spacing_xxl

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Tokens.spacing_l

                        LockClock {
                            width: 360
                            now: story.fixedClock
                            timeSize: 96
                        }

                        LockMedia {
                            player: mockPlayer
                        }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Tokens.spacing_m

                        LockCard {
                            controller: mockLockController
                            userName: "Maya"
                            keyboard: mockKeyboard
                        }

                        LockPowerMenu {
                            session: mockLockSession
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "Phosphor.Picker: LookCard, LookField, LookChoice, LookRange, LookToggle, LookPicture and AppearancePalettes"
        surface: true

        Column {
            width: 860
            spacing: Tokens.spacing_xl

            Row {
                spacing: Tokens.spacing_l

                LookCard {
                    width: 410
                    text: "Surface"

                    LookField {
                        text: "Material"
                        setting: "material"
                        options: [
                            {
                                "value": "glass",
                                "text": "Glass"
                            },
                            {
                                "value": "solid",
                                "text": "Solid"
                            }
                        ]
                        onPicked: value => story.lastAction = "LookField picked " + value
                    }

                    LookChoice {
                        text: "Density"
                        setting: "density"
                        options: [
                            {
                                "value": "comfortable",
                                "text": "Comfortable"
                            },
                            {
                                "value": "compact",
                                "text": "Compact"
                            }
                        ]
                        onPicked: value => story.lastAction = "LookChoice picked " + value
                    }

                    LookRange {
                        text: "Corner radius"
                        setting: "radius"
                        minimum: 4
                        maximum: 24
                    }

                    LookToggle {
                        text: "Glow at the edges"
                        setting: "glow"
                        onToggled: checked => story.lastAction = "LookToggle glow=" + checked
                    }
                }

                LookPicture {
                    width: 410
                    height: 230
                    path: decodeURIComponent(Qt.resolvedUrl("../../assets/cover-awake.jpg").toString().replace(/^file:\/\//, ""))
                    isCurrent: true
                    Accessible.name: "Obsidian Horizon"
                    onClicked: story.lastAction = "LookPicture pressed"
                }
            }

            AppearancePalettes {
                width: parent.width
            }
        }
    }
}
