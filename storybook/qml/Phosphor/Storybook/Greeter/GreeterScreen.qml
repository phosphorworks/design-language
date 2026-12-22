// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// One output of Lanthorn, the greeter of the suite: the wallpaper, the layout, and the shell body with the widgets of
// the bar. A widget with a panel opens it from its control, in the drawer of the shell body.
//
// `layout` is the id of a layout in GreeterRegistry. A layout that does not load gives the safe
// layout (`failed`). A layout that needs a larger screen gives the layout "centered". `look` is
// the wallpaper. `zoom` draws the output at a scale, for a mockup of an output with a scale of
// its own. "Large text" of the accessibility panel adds a quarter to it.
//
// `stage` is the life of the greeter. "boot" is the time before the greeter shows. "greeter" is
// the login. "session" is the handoff. The wash goes away and the widgets leave. The bar gets
// the shape and the controls of the bar of the session. The large clock moves to the clock of
// that bar. The picture and the palette do not change, so the first frame of the session is the
// last frame of the greeter. With reduced motion each of these changes is a fade.
//
// An output that is not `active` shows the picture and the clock. The account and the bar are on
// one output only, and the keys go there from each output.
Item {
    id: screen

    property GreeterModel greeter: GreeterModel {}
    property string layout: "centered"
    property string look
    property real zoom: 1
    property bool active: true
    property string stage: "greeter"
    // The wash: how much of the desktop ground is over the picture. It is the smallest part that
    // gives the secondary text 4.5 to 1 and the accent 3 to 1. The two must pass on the darkest
    // part and on the lightest part of the picture. A layout that is `bare` has its account on
    // the picture, so its plates pass too.
    readonly property real wash: GreeterSamples.wash(look, Theme.desktop, Theme.muted, Theme.accent, _layout !== null && !failed && _layout.bare === true)
    // The wash with high contrast.
    readonly property real washHigh: Math.max(wash, 0.85)
    // The wash that the screen shows now. The session has none.
    readonly property real washNow: _session || failed ? 0 : greeter.highContrast ? washHigh : wash
    // The widgets become this much smaller when they leave.
    readonly property real leaveScale: 0.97

    readonly property var _entry: GreeterRegistry.layout(layout)
    readonly property bool failed: _entry === null || _entry.fails
    readonly property real _zoom: zoom * (greeter.largeText ? 1.25 : 1)
    readonly property bool _small: !failed && _entry.minimum !== undefined && (width / _zoom < _entry.minimum.width || height / _zoom < _entry.minimum.height)
    readonly property url _source: failed ? Qt.resolvedUrl("layouts/Fallback.qml") : _small ? GreeterRegistry.layout("centered").source : _entry.source
    readonly property Item _layout: layoutLoader.item
    readonly property bool _login: stage === "greeter"
    readonly property bool _session: stage === "session"
    readonly property bool _animated: greeter.animated
    // The bar of the session: the place that the bar of the greeter goes to.
    readonly property rect _sessionBar: Qt.rect(Metrics.screenInset, Metrics.screenInset - Metrics.space2, content.width - 2 * Metrics.screenInset, Metrics.barHeight)
    readonly property rect _greeterBar: _layout && !failed ? _layout.bar : _sessionBar
    readonly property string _edge: _layout && !failed && !_session ? _layout.edge : "top"
    // Before the greeter shows, its bar is outside the screen.
    readonly property real _away: stage === "boot" ? (_edge === "bottom" ? 1 : -1) * (Metrics.barHeight + 2 * Metrics.screenInset) : 0
    readonly property rect _bar: _session ? _sessionBar : _greeterBar
    property real _barX: _bar.x
    property real _barY: _bar.y + _away
    property real _barW: _bar.width
    property real _barH: _bar.height
    // The large clock on its way to the bar, from 0 to 1.
    property real _fly: _session ? 1 : 0
    property point _flyFrom
    readonly property bool _flying: _session && !Motion.reduced && _animated && _hadClock && _fly < 0.985
    property bool _hadClock: false
    property Component _panel
    // The control of the last panel. The drawer closes into it, so the screen keeps it.
    property Item _panelSource
    property string _frontLook
    property string _backLook
    property real _blend: 1

    function takeFocus() {
        if (_layout)
            _layout.takeFocus();
    }

    clip: true
    Component.onCompleted: {
        _frontLook = look;
        if (greeter.panelSource)
            _panelSource = greeter.panelSource;
    }
    Keys.onEscapePressed: event => {
        event.accepted = greeter.panel !== "";
        greeter.panel = "";
    }

    onStageChanged: {
        // This handler can run before the bindings on `stage` have their new values.
        if (stage !== "session")
            return;
        greeter.panel = "";
        const clock = _layout && !failed ? _layout.clock : null;
        _hadClock = clock !== null;
        if (clock)
            _flyFrom = content.mapFromItem(clock, 0, 0);
    }

    Binding {
        target: screen.greeter
        property: "stage"
        value: screen.stage
    }

    Connections {
        target: screen.greeter

        function onPanelContentChanged() {
            if (screen.greeter.panelContent)
                screen._panel = screen.greeter.panelContent;
        }

        function onPanelSourceChanged() {
            if (screen.greeter.panelSource)
                screen._panelSource = screen.greeter.panelSource;
        }

        // The keys go back to the field when a panel closes.
        function onPanelChanged() {
            if (screen.greeter.panel === "" && !Session.capture)
                screen.takeFocus();
        }
    }

    Behavior on _barX {
        enabled: screen._animated

        FlowSpring {}
    }
    Behavior on _barY {
        enabled: screen._animated

        FlowSpring {}
    }
    Behavior on _barW {
        enabled: screen._animated

        FlowSpring {}
    }
    Behavior on _barH {
        enabled: screen._animated

        FlowSpring {}
    }
    Behavior on _fly {
        enabled: screen._animated

        FlowSpring {
            epsilon: 0.001
        }
    }

    // A new look, for example the look of a different account, fades in over the old look.
    onLookChanged: {
        if (!_animated) {
            _frontLook = look;
            return;
        }
        _backLook = _frontLook;
        _frontLook = look;
        lookFade.stop();
        _blend = 0;
        lookFade.start();
    }

    Fade {
        id: lookFade

        target: screen
        property: "_blend"
        to: 1
        duration: Motion.glowFade
    }

    GreeterWallpaper {
        anchors.fill: parent
        visible: screen._blend < 1
        look: screen.failed ? "" : screen._backLook
    }

    GreeterWallpaper {
        anchors.fill: parent
        opacity: screen._blend
        look: screen.failed ? "" : screen._frontLook
    }

    // The wash. High contrast makes it heavier.
    Rectangle {
        anchors.fill: parent
        color: Theme.desktop
        opacity: screen.washNow

        Behavior on opacity {
            enabled: screen._animated

            Fade {
                duration: Motion.glowFade
            }
        }
    }

    Item {
        id: content

        width: screen.width / screen._zoom
        height: screen.height / screen._zoom
        scale: screen._zoom
        transformOrigin: Item.TopLeft

        // A press outside a panel closes it.
        TapHandler {
            onTapped: screen.greeter.panel = ""
        }

        // An output with no account shows the clock.
        GreeterSlot {
            anchors.centerIn: parent
            visible: !screen.active
            widget: screen.active ? "" : "clock"
            greeter: screen.greeter
            opacity: screen._login ? 1 : 0

            Behavior on opacity {
                enabled: screen._animated

                Fade {}
            }
        }

        Loader {
            id: layoutLoader

            width: parent.width
            height: parent.height
            active: screen.active
            opacity: screen._login ? 1 : 0
            // The widgets come up when the greeter shows, and go back a small distance when the
            // session starts.
            y: screen.stage === "boot" ? Metrics.space32 : 0
            scale: screen._session ? screen.leaveScale : 1
            Component.onCompleted: _load()
            onLoaded: if (!Session.capture)
                item.takeFocus()

            function _load() {
                const values = {
                    "greeter": screen.greeter
                };
                if (screen.failed)
                    values.failedName = screen._entry ? screen._entry.name : screen.layout;
                setSource(screen._source, values);
            }

            Connections {
                target: screen

                function on_SourceChanged() {
                    layoutLoader._load();
                }
            }

            Behavior on opacity {
                enabled: screen._animated

                Fade {}
            }
            Behavior on y {
                enabled: screen._animated

                FlowSpring {}
            }
            Behavior on scale {
                enabled: screen._animated

                FlowSpring {
                    epsilon: 0.001
                }
            }
        }

        Binding {
            target: screen._layout
            property: "barWidth"
            when: screen._layout !== null && !screen.failed
            value: startRow.width + middleRow.width + endRow.width + 2 * Metrics.space8
        }

        ShellBody {
            id: body

            anchors.fill: parent
            visible: screen.active && !screen.failed
            edge: screen._edge
            fused: screen._layout && !screen.failed ? screen._layout.fused : true
            bar: Qt.rect(screen._barX, screen._barY, screen._barW, screen._barH)
            source: screen._panelSource
            open: screen._login && screen.greeter.panel !== "" && screen.greeter.panelSource !== null && screen.greeter.panelSource === screen._panelSource
            contentWidth: panelLoader.item ? panelLoader.item.width : 0
            contentHeight: panelLoader.item ? Math.max(panelLoader.item.implicitHeight, panelLoader.item.height) : 0

            barContent: [
                // The widgets of the greeter.
                Item {
                    anchors.fill: parent
                    opacity: screen._login ? 1 : 0
                    visible: opacity > 0

                    Behavior on opacity {
                        enabled: screen._animated

                        Fade {}
                    }

                    Row {
                        id: startRow

                        x: Metrics.space8
                        height: parent.height
                        spacing: Metrics.space4

                        Repeater {
                            model: screen._layout && !screen.failed ? screen._layout.start : []

                            GreeterSlot {
                                required property string modelData

                                height: parent.height
                                widget: modelData
                                place: "bar"
                                greeter: screen.greeter
                            }
                        }
                    }

                    Row {
                        id: middleRow

                        anchors.horizontalCenter: parent.horizontalCenter
                        height: parent.height
                        spacing: Metrics.space4

                        Repeater {
                            model: screen._layout && !screen.failed ? screen._layout.middle : []

                            GreeterSlot {
                                required property string modelData

                                height: parent.height
                                widget: modelData
                                place: "bar"
                                greeter: screen.greeter
                            }
                        }
                    }

                    Row {
                        id: endRow

                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        height: parent.height
                        spacing: Metrics.space4

                        Repeater {
                            model: screen._layout && !screen.failed ? screen._layout.end : []

                            GreeterSlot {
                                required property string modelData

                                height: parent.height
                                widget: modelData
                                place: "bar"
                                greeter: screen.greeter
                            }
                        }
                    }
                },
                // The controls of the bar of the session. They show when the session starts.
                Item {
                    anchors.fill: parent
                    opacity: screen._session ? 1 : 0
                    visible: opacity > 0

                    Behavior on opacity {
                        enabled: screen._animated

                        Fade {}
                    }

                    Row {
                        x: Metrics.space8
                        height: parent.height
                        spacing: Metrics.space4

                        BarChip {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Launcher"

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "phosphor"
                                size: Metrics.iconLarge
                                color: Theme.spectrum[0]
                            }
                        }

                        WorkspaceStrip {
                            anchors.verticalCenter: parent.verticalCenter
                            count: 2
                            occupied: [0]
                        }
                    }

                    BarChip {
                        id: sessionClock

                        anchors.centerIn: parent
                        text: "Calendar"
                        label: Qt.formatTime(screen.greeter.now, "HH:mm")
                        // The large clock arrives here. The value shows when it is there.
                        opacity: screen._flying ? 0 : 1
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        height: parent.height
                        spacing: Metrics.space4

                        BarChip {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Quick settings"
                            icons: ["wifi", "volume", "battery"]
                        }
                        BarChip {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Notifications"
                            icons: ["bell"]
                        }
                        BarChip {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Power"
                            icons: ["power"]
                        }
                    }
                }
            ]

            Loader {
                id: panelLoader

                sourceComponent: screen._panel
            }
        }

        // The large clock on its way to the clock of the bar.
        Text {
            readonly property real _small: Metrics.textBody / Metrics.textDisplay
            // The clock of the session is in the center of its bar.
            readonly property point _to: Qt.point(screen._sessionBar.x + (screen._sessionBar.width - implicitWidth * _small) / 2, screen._sessionBar.y + (screen._sessionBar.height - implicitHeight * _small) / 2)

            visible: screen._flying
            x: screen._flyFrom.x + (_to.x - screen._flyFrom.x) * screen._fly
            y: screen._flyFrom.y + (_to.y - screen._flyFrom.y) * screen._fly
            scale: 1 + (_small - 1) * screen._fly
            transformOrigin: Item.TopLeft
            text: Qt.formatTime(screen.greeter.now, "HH:mm")
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textDisplay
            font.weight: Metrics.weightBody
            font.features: {
                "tnum": 1
            }
        }
    }

    // The time before the greeter shows.
    Rectangle {
        anchors.fill: parent
        color: Theme.desktop
        opacity: screen.stage === "boot" ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            enabled: screen._animated

            Fade {
                duration: Motion.glowFade
            }
        }
    }
}
