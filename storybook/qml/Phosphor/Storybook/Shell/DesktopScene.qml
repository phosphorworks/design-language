// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Chrome as Chrome

// The shell as one scene: the bar, and each panel that opens from it.
//
// Press a chip, and the drawer opens from that chip. Press a different chip while the drawer is
// open, and the same drawer moves to it and changes size. A detail page, an open row and a
// dismissed card change the size of the same drawer.
//
// The buttons at the bottom do what a key or an app does. They send a volume key, a notification
// and the shortcuts key, and they ask for a password. "Lock" in the power panel shows the lock
// screen.
//
// The scene is for a wide bar, so it has no overflow chip. In a small window, only the small bars of
// the media chip go away. BarStrip shows the other steps of a bar with less space.
//
// `firstStart` is a new computer: no window, no pinned app, nothing in the lists, no player and no
// adapters. The shell then shows only what is there, and no text explains an empty place.
Item {
    id: scene

    property string panel
    property bool firstStart: false
    // The windows of the current workspace, and the one that has the focus.
    readonly property var _windows: overview.workspaces[overview.current].windows
    readonly property var _focused: _windows.find(window => window.focused === true) ?? null
    property date now: new Date()
    // A surface that does not open from the bar: "shortcuts", "password", "hold" or "lock".
    property string overlay

    readonly property var _hosts: ({
            "launcher": launcherHost,
            "calendar": calendarHost,
            "media": mediaHost,
            "tray": trayHost,
            "stats": statsHost,
            "quick": quickHost,
            "inbox": inboxHost,
            "power": powerHost,
            "osd": osdHost,
            "toast": toastHost
        })

    function toggle(name: string) {
        panel = panel === name ? "" : name;
    }

    // Shows a panel for a short time. A panel that the user opened stays.
    function flash(name: string, time: int) {
        if (panel !== "" && panel !== "osd" && panel !== "toast")
            return;
        panel = name;
        closeTimer.interval = time * Motion.slow;
        closeTimer.restart();
    }

    onPanelChanged: {
        if (panel === "launcher") {
            launcher.reset();
            launcher.takeFocus();
        }
        if (panel !== "osd" && panel !== "toast")
            closeTimer.stop();
    }

    Keys.onEscapePressed: {
        panel = "";
        if (overlay !== "lock")
            overlay = "";
    }

    Timer {
        id: closeTimer

        onTriggered: scene.panel = ""
    }

    Timer {
        interval: 10000
        repeat: true
        running: true
        onTriggered: scene.now = new Date()
    }

    // The content of one panel inside the drawer. Only the content of the open panel is visible.
    component Host: Item {
        id: host

        property Item chip
        property bool current: false
        default property alias content: slot.data
        readonly property Item panel: slot.children.length > 0 ? slot.children[0] : null

        width: panel ? panel.width : 0
        implicitHeight: panel ? panel.implicitHeight : 0
        opacity: current ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            Fade {}
        }

        Item {
            id: slot
        }
    }

    // A wallpaper: a brand color on the desktop ground.
    Rectangle {
        anchors.fill: parent
        color: Theme.desktop

        Rectangle {
            x: parent.width * 0.5
            y: -parent.height * 0.2
            width: parent.width * 0.7
            height: width
            radius: width / 2
            opacity: 0.16
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Theme.accent
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }

        TapHandler {
            // The overview covers the desktop, and it has its own place for this press.
            enabled: scene.panel !== "overview"
            onTapped: scene.panel = ""
        }
    }

    Item {
        id: windows

        anchors.fill: parent
        clip: true
        visible: scene.panel !== "overview"
        anchors.margins: Metrics.screenInset
        anchors.topMargin: Metrics.barHeight + Metrics.surfaceGap + Chrome.ChromeSpec.windowGap
        anchors.bottomMargin: 64

        Repeater {
            model: SamplePlacement.arrange(scene._windows, overview.mode, false)

            // The gap is between two windows, so each position has half of it at each side.
            WindowFrame {
                required property var modelData
                readonly property real gap: Chrome.ChromeSpec.windowGap

                x: modelData.x * (windows.width + gap)
                y: modelData.y * (windows.height + gap)
                width: modelData.w * (windows.width + gap) - gap
                height: modelData.h * (windows.height + gap) - gap
                icon: modelData.icon
                title: modelData.title
                focused: modelData.focused
            }
        }
    }

    // The overview covers the full screen, and the bar stays above it.
    OverviewScreen {
        id: overview

        anchors.fill: parent
        workspaces: scene.firstStart ? SamplePlacement.sample(1) : SamplePlacement.workspaces
        current: strip.current
        onCurrentChanged: mode = modeOf(current)
        onPicked: index => strip.current = index
        onOpened: scene.panel = ""
        onDismissed: scene.panel = ""
        opacity: scene.panel === "overview" ? 1 : 0
        visible: opacity > 0
        onVisibleChanged: if (visible)
            forceActiveFocus()

        Behavior on opacity {
            Fade {}
        }
    }

    ShellBody {
        id: body

        readonly property Item active: scene._hosts[scene.panel] ?? null
        // The drawer keeps the size of its last panel while it closes.
        property Item shown: null

        anchors.fill: parent
        fused: fusedChoice.value === "fused"
        open: active !== null
        source: active ? active.chip : (shown ? shown.chip : statusChip)
        contentWidth: shown ? shown.width : 0
        contentHeight: shown ? shown.implicitHeight : 0
        onActiveChanged: if (active)
            shown = active

        barContent: [
            Row {
                x: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                BarChip {
                    id: markChip

                    anchors.verticalCenter: parent.verticalCenter
                    text: "Launcher"
                    active: scene.panel === "launcher"
                    onClicked: scene.toggle("launcher")

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "phosphor"
                        size: Metrics.iconLarge - 2
                        color: Theme.logo
                    }
                }

                WorkspaceStrip {
                    id: strip

                    anchors.verticalCenter: parent.verticalCenter
                    count: overview.workspaces.length
                    occupied: SamplePlacement.occupied(overview.workspaces)
                    onPicked: index => current = index
                }

                // The layout of the current workspace. It opens the overview.
                LayoutChip {
                    id: layoutChip

                    anchors.verticalCenter: parent.verticalCenter
                    windows: scene._windows
                    mode: overview.mode
                    active: scene.panel === "overview"
                    onClicked: scene.toggle("overview")
                }

                // The app that has the focus. With no window, there is no chip.
                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: scene._focused !== null
                    text: scene._focused?.app ?? ""
                    icons: scene._focused ? [scene._focused.icon] : []
                    label: text
                }
            },
            BarChip {
                id: clockChip

                anchors.centerIn: parent
                text: "Calendar"
                label: Qt.formatTime(scene.now, "HH:mm")
                active: scene.panel === "calendar"
                onClicked: scene.toggle("calendar")
            },
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                MediaChip {
                    id: mediaChip

                    // The space between the clock and the other chips, with the gap that BarStrip
                    // keeps beside the clock.
                    readonly property real _room: {
                        const others = [trayChip, statsChip, statusChip, bellChip, powerChip].filter(chip => chip !== trayChip || !scene.firstStart);
                        const used = others.reduce((sum, chip) => sum + chip.implicitWidth + Metrics.space4, 0);
                        return (scene.width - clockChip.implicitWidth) / 2 - Metrics.space12 - Metrics.space8 - used;
                    }

                    anchors.verticalCenter: parent.verticalCenter
                    visible: media.hasMedia
                    bars: _room >= coverWidth + barsWidth
                    art: media.art
                    tone: media.tone
                    playing: media.playing
                    active: scene.panel === "media"
                    onClicked: scene.toggle("media")
                }
                BarChip {
                    id: trayChip

                    anchors.verticalCenter: parent.verticalCenter
                    visible: !scene.firstStart
                    text: "Background apps"
                    icons: ["tray"]
                    alert: true
                    active: scene.panel === "tray"
                    onClicked: scene.toggle("tray")
                }
                // A long press changes the style of the chip.
                StatsChip {
                    id: statsChip

                    anchors.verticalCenter: parent.verticalCenter
                    active: scene.panel === "stats"
                    onClicked: scene.toggle("stats")
                    onPressAndHold: style = style === "numbers" ? "meters" : style === "meters" ? "traces" : "numbers"
                }
                BarChip {
                    id: statusChip

                    anchors.verticalCenter: parent.verticalCenter
                    text: quick.awake ? "Quick settings, keep awake" : "Quick settings"
                    // An adapter that the computer does not have shows no icon.
                    icons: [quick.awake ? "cup" : "", quick.hasWifi ? (quick.wifiOn ? "wifi" : "wifiOff") : "", quick.volume === 0 ? "volumeMute" : quick.volume < 0.5 ? "volumeLow" : "volume", quick.hasBattery ? "battery" : ""].filter(name => name !== "")
                    active: scene.panel === "quick"
                    onClicked: scene.toggle("quick")
                }
                BarChip {
                    id: bellChip

                    anchors.verticalCenter: parent.verticalCenter
                    text: quick.quiet ? "Notifications, do not disturb" : "Notifications"
                    icons: [quick.quiet ? "bellOff" : "bell"]
                    alert: inbox.count > 0 && !quick.quiet
                    active: scene.panel === "inbox"
                    onClicked: scene.toggle("inbox")
                }
                BarChip {
                    id: powerChip

                    objectName: "powerChip"

                    anchors.verticalCenter: parent.verticalCenter
                    text: "Power"
                    icons: ["power"]
                    active: scene.panel === "power"
                    onClicked: scene.toggle("power")
                }
            }
        ]

        Host {
            id: launcherHost

            chip: markChip
            current: body.shown === launcherHost && body.open

            LauncherPanel {
                id: launcher

                // Nothing is pinned, and there is no window.
                pinned: scene.firstStart ? [] : ["Afterglow", "Firefox", "Files"]
                windows: scene._windows.slice(0, 2).map(window => ({
                            "icon": window.icon,
                            "name": window.title,
                            "kind": "Window"
                        }))
                onLaunched: scene.panel = ""
            }
        }
        Host {
            id: calendarHost

            chip: clockChip
            current: body.shown === calendarHost && body.open

            CalendarPanel {
                today: scene.now
                events: scene.firstStart ? [] : [
                    {
                        "date": scene.now,
                        "time": "11:00",
                        "title": "Shell design review"
                    },
                    {
                        "date": scene.now,
                        "time": "15:30",
                        "title": "Focus time"
                    }
                ]
            }
        }
        Host {
            id: mediaHost

            chip: mediaChip
            current: body.shown === mediaHost && body.open

            MediaPanel {
                id: media

                hasMedia: !scene.firstStart
                onToggled: playing = !playing
            }
        }
        Host {
            id: trayHost

            chip: trayChip
            current: body.shown === trayHost && body.open

            TrayPanel {}
        }
        Host {
            id: statsHost

            chip: statsChip
            current: body.shown === statsHost && body.open

            StatsPanel {
                id: stats
            }
        }
        Host {
            id: quickHost

            chip: statusChip
            current: body.shown === quickHost && body.open
            // The panel opens on its main page each time.
            onCurrentChanged: if (!current)
                quick.page = "main"

            QuickPanel {
                id: quick

                hasWifi: !scene.firstStart
                hasBattery: !scene.firstStart
                bluetoothState: scene.firstStart ? "unavailable" : ""
                clock: scene.now.getHours() * 60 + scene.now.getMinutes()
            }
        }
        Host {
            id: inboxHost

            chip: bellChip
            current: body.shown === inboxHost && body.open

            InboxPanel {
                id: inbox

                Component.onCompleted: if (scene.firstStart)
                    items = []
                quiet: quick.quiet
                quietEnd: quick.quietEnd
                onQuietTurnedOff: quick.quiet = false
            }
        }
        Host {
            id: powerHost

            chip: powerChip
            current: body.shown === powerHost && body.open
            onCurrentChanged: if (!current)
                power.asking = ""

            PowerPanel {
                id: power

                onChosen: name => {
                    scene.panel = "";
                    if (name === "Lock")
                        scene.overlay = "lock";
                    if (["Log out", "Restart", "Shut down"].includes(name)) {
                        hold.action = name;
                        scene.overlay = "hold";
                    }
                }
            }
        }
        Host {
            id: osdHost

            chip: statusChip
            current: body.shown === osdHost && body.open

            OsdPanel {
                icon: quick.volume === 0 ? "volumeMute" : quick.volume < 0.5 ? "volumeLow" : "volume"
                value: quick.volume
            }
        }
        Host {
            id: toastHost

            chip: bellChip
            current: body.shown === toastHost && body.open

            NotificationCard {
                width: 330
                flat: true
                icon: "chat"
                tone: Theme.purple
                title: "Maya"
                body: "The shell body looks right now"
                time: "now"
                onPressed: scene.panel = "inbox"
                onDismissed: scene.panel = ""
            }
        }
    }

    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Metrics.space20
        spacing: Metrics.gapLoose

        Segmented {
            id: fusedChoice

            label: "Panels"
            options: [
                {
                    "value": "fused",
                    "text": "Fused"
                },
                {
                    "value": "detached",
                    "text": "Detached"
                }
            ]
            value: "fused"
        }
        Button {
            text: "Volume key"
            onClicked: {
                quick.volume = quick.volume >= 0.95 ? 0 : Math.min(1, quick.volume + 0.1);
                scene.flash("osd", 1400);
            }
        }
        Button {
            text: "Notification"
            onClicked: scene.flash("toast", 4000)
        }
        Button {
            text: "Shortcuts"
            onClicked: {
                scene.panel = "";
                scene.overlay = "shortcuts";
            }
        }
        Button {
            text: "Password"
            onClicked: {
                scene.panel = "";
                password.phase = "prompt";
                scene.overlay = "password";
            }
        }
    }

    // The surfaces that do not open from the bar. A dialog that the system opens has no control, so
    // it opens in the center, on a shade.
    Rectangle {
        anchors.fill: parent
        color: Theme.shade
        opacity: ["shortcuts", "password", "hold"].includes(scene.overlay) ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            Fade {}
        }

        TapHandler {
            onTapped: scene.overlay = ""
        }
    }

    ShortcutsSheet {
        readonly property bool shown: scene.overlay === "shortcuts"

        anchors.centerIn: parent
        scale: shown ? 1 : 0.94
        opacity: shown ? 1 : 0
        visible: opacity > 0

        Behavior on scale {
            FlowSpring {
                epsilon: 0.002
            }
        }
        Behavior on opacity {
            Fade {}
        }
    }

    AuthDialog {
        id: password

        readonly property bool shown: scene.overlay === "password"

        anchors.centerIn: parent
        scale: shown ? 1 : 0.94
        opacity: shown ? 1 : 0
        visible: opacity > 0
        // This sample accepts a password of four characters or more.
        onAccepted: text => {
            phase = "checking";
            passwordTimer.good = text.length >= 4;
            passwordTimer.restart();
        }
        onCancelled: scene.overlay = ""

        Behavior on scale {
            FlowSpring {
                epsilon: 0.002
            }
        }
        Behavior on opacity {
            Fade {}
        }

        Timer {
            id: passwordTimer

            property bool good: false

            interval: 900 * Motion.slow
            onTriggered: {
                if (password.phase === "checking") {
                    password.phase = good ? "done" : "error";
                    if (good)
                        restart();
                } else if (password.phase === "done") {
                    scene.overlay = "";
                }
            }
        }
    }

    SessionHold {
        id: hold

        readonly property bool shown: scene.overlay === "hold"

        anchors.centerIn: parent
        scale: shown ? 1 : 0.94
        opacity: shown ? 1 : 0
        // Visible from the first moment, so that no key gets lost before the first frame of the fade.
        visible: shown || opacity > 0
        holders: [
            {
                "name": "Text Editor"
            }
        ]
        // An item that is not visible cannot take the keyboard, and it can still be visible from the last time.
        onVisibleChanged: if (shown && visible)
            forceActiveFocus()
        // The dialog keeps the keyboard when it hides, so give it back to the chip that opened the panel.
        onShownChanged: (shown ? hold : powerChip).forceActiveFocus()
        onAccepted: scene.overlay = ""
        onRejected: scene.overlay = ""

        Behavior on scale {
            FlowSpring {
                epsilon: 0.002
            }
        }
        Behavior on opacity {
            Fade {}
        }
    }

    LockScreen {
        id: lock

        anchors.fill: parent
        now: scene.now
        opacity: scene.overlay === "lock" ? 1 : 0
        visible: opacity > 0
        onAccepted: {
            phase = "checking";
            lockTimer.restart();
        }

        Behavior on opacity {
            Fade {}
        }

        Timer {
            id: lockTimer

            interval: 700 * Motion.slow
            onTriggered: {
                lock.phase = "idle";
                scene.overlay = "";
            }
        }
    }
}
