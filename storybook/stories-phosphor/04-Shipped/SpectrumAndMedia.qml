// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets

// Shipped spectrum primitives and MediaCard from Phosphor.Widgets, driven by mock spectrum samples
// so renders stay deterministic without opening live audio capture.
Story {
    id: story

    property bool spectrumPlaying: true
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
        id: mockSpectrum

        readonly property list<real> samples: [0.18, 0.34, 0.56, 0.72, 0.88, 0.64, 0.48, 0.76, 0.92, 0.81, 0.58, 0.42, 0.67, 0.84, 0.73, 0.51, 0.39, 0.62, 0.78, 0.66, 0.44, 0.31, 0.53, 0.37, 0.25, 0.19, 0.28, 0.21, 0.16, 0.14, 0.12, 0.10]

        function setActive(consumer: QtObject, active: bool): void {
            void consumer;
            void active;
        }
    }

    QtObject {
        id: mockPlayer

        property bool isPlaying: true
        readonly property bool canControl: true
        readonly property bool canPlay: true
        readonly property bool canPause: true
        readonly property string identity: "Sample Player"
        readonly property string trackTitle: "Midnight Telemetry"
        readonly property string trackArtist: "Signal Ensemble"
        readonly property string trackAlbum: "Surface Study"
        readonly property string trackArtUrl: ""

        function togglePlaying(): void {
            isPlaying = !isPlaying;
        }
    }

    Variant {
        name: "ThemeSync polarity toggle"
        surface: true

        ShellButton {
            iconName: Appearance.light ? "weather-clear" : "weather-clear-night"
            text: Appearance.light ? "Light" : "Dark"
            onClicked: {
                story.polarityOverride = Appearance.light ? "dark" : "light";
                story.syncFromToolbar();
            }
        }
    }

    Variant {
        name: "SpectrumRail: full rail and sliced rail with gleam"
        surface: true

        Column {
            spacing: Tokens.spacing_m

            SpectrumRail {
                width: 240
                thickness: 4
            }

            SpectrumRail {
                width: 240
                thickness: 4
                sliceStart: 0.2
                sliceEnd: 0.78
                gleam: !Session.capture
            }
        }
    }

    Variant {
        name: "SpectrumStroke: resting, active and focused"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            Rectangle {
                width: 72
                height: 36
                radius: Tokens.radius_s
                color: Appearance.recess

                SpectrumStroke {
                    anchors.fill: parent
                    radius: parent.radius
                    t: 0.15
                }
            }

            Rectangle {
                width: 72
                height: 36
                radius: Tokens.radius_s
                color: Appearance.recess

                SpectrumStroke {
                    anchors.fill: parent
                    radius: parent.radius
                    t: 0.5
                    active: true
                }
            }

            Rectangle {
                width: 72
                height: 36
                radius: Tokens.radius_s
                color: Appearance.recess

                SpectrumStroke {
                    anchors.fill: parent
                    radius: parent.radius
                    t: 0.85
                    focused: true
                }
            }
        }
    }

    Variant {
        name: "SpectrumUnderline: partial value and interactive tick"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spacing_s

                SpectrumUnderline {
                    length: 140
                    value: 0.65
                    t: 0.35
                }

                SpectrumUnderline {
                    id: tickUnderline

                    length: 140
                    value: 1.0
                    t: 0.8
                    restOpacity: 0.35
                }
            }

            ShellButton {
                text: "Tick"
                onClicked: tickUnderline.tick()
            }
        }
    }

    Variant {
        name: "SpectrumVisualizer: ribbon, bars and halo"
        surface: true

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_l

                SpectrumVisualizer {
                    width: 180
                    height: 72
                    style: "ribbon"
                    playing: story.spectrumPlaying
                    spectrum: mockSpectrum
                }

                SpectrumVisualizer {
                    width: 180
                    height: 72
                    style: "bars"
                    playing: story.spectrumPlaying
                    spectrum: mockSpectrum
                }

                SpectrumVisualizer {
                    width: 180
                    height: 72
                    style: "halo"
                    playing: story.spectrumPlaying
                    spectrum: mockSpectrum
                }
            }

            ShellButton {
                text: story.spectrumPlaying ? "Pause wave" : "Play wave"
                onClicked: story.spectrumPlaying = !story.spectrumPlaying
            }
        }
    }

    Variant {
        name: "MediaCard with mock player and spectrum"

        MediaCard {
            player: mockPlayer
            spectrum: mockSpectrum
        }
    }
}
