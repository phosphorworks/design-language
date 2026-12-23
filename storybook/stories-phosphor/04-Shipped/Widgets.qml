// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets

// Active Phosphor.Widgets primitives from the pinned phosphor-shell-libs commit. ThemeSync links
// AppearanceStore and Phosphor.Design so the widgets follow the storybook toolbar live.
Story {
    id: story

    property int tickCount: 0
    property bool decorationActive: true
    property real settleProgress: 0.5
    property string polarityOverride: ""
    readonly property int focusStopChoice: Math.max(-1, Math.min(3, Appearance.settings.focusStop ?? -1))
    readonly property list<string> paletteKeys: ["spectrum", "midnight", "ember", "ember-bright", "paper", "fjord"]
    readonly property list<string> focusStopLabels: ["Theme", "Stop 0", "Stop 1", "Stop 2", "Stop 3"]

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

    function cycleFocusStop(): void {
        const next = focusStopChoice >= 3 ? -1 : focusStopChoice + 1;
        AppearanceStore.setValue("focusStop", next);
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
        id: sampleDecoration

        Item {
            id: decoHost

            property Item contentItem: null
            property string surfacePath: ""
            property bool focused: true
            property bool layeredStages: false
            property real surfaceOpacity: 1.0
            readonly property bool decorationDrawing: true

            anchors.fill: parent
            opacity: surfaceOpacity

            SpectrumStroke {
                anchors.fill: parent
                radius: Math.min(Tokens.radius_m, Appearance.radius)
                t: 0.35
                active: true
                focused: decoHost.focused
            }
        }
    }

    Variant {
        name: "ThemeSync controls: switch polarity, palette and focus stop live"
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

            ShellComboBox {
                id: paletteCombo

                Accessible.name: "Shell palette"
                model: ["Phosphor", "Midnight", "Ember preset", "Ember", "Paper", "Fjord"]
                onActivated: index => {
                    // Four palettes also set the mode that they are made for.
                    AppearanceStore.choosePalette(story.paletteKeys[index]);
                    if (!["spectrum", "ember"].includes(story.paletteKeys[index]))
                        story.polarityOverride = Appearance.light ? "light" : "dark";
                }

                Binding {
                    target: paletteCombo
                    property: "currentIndex"
                    value: Math.max(0, story.paletteKeys.indexOf(Appearance.settings.palette))
                }
            }

            ShellButton {
                text: "Focus: " + story.focusStopLabels[story.focusStopChoice + 1]
                onClicked: story.cycleFocusStop()
            }

            ShellButton {
                text: "Reset"
                flat: true
                onClicked: story.resetToToolbar()
            }
        }
    }

    Variant {
        name: "ShellSurface: default, accented, bar surface and unshadowed"

        Row {
            spacing: Tokens.spacing_l

            ShellSurface {
                width: 196
                height: 88

                Text {
                    anchors.centerIn: parent
                    text: "Default surface"
                    color: Appearance.text
                    font.family: Tokens.font_family_ui
                    font.pixelSize: Tokens.font_size_body_s
                    font.weight: Design.Metrics.weightBody
                }
            }

            ShellSurface {
                width: 196
                height: 88
                accented: true

                Text {
                    anchors.centerIn: parent
                    text: "Accented surface"
                    color: Appearance.text
                    font.family: Tokens.font_family_ui
                    font.pixelSize: Tokens.font_size_body_s
                    font.weight: Design.Metrics.weightBody
                }
            }

            ShellSurface {
                width: 196
                height: 88
                barSurface: true
                accented: true

                Text {
                    anchors.centerIn: parent
                    text: "Bar surface"
                    color: Appearance.text
                    font.family: Tokens.font_family_ui
                    font.pixelSize: Tokens.font_size_body_s
                    font.weight: Design.Metrics.weightBody
                }
            }

            ShellSurface {
                width: 196
                height: 88
                shadowed: false

                Text {
                    anchors.centerIn: parent
                    text: "Unshadowed"
                    color: Appearance.text
                    font.family: Tokens.font_family_ui
                    font.pixelSize: Tokens.font_size_body_s
                    font.weight: Design.Metrics.weightBody
                }
            }
        }
    }

    Variant {
        name: "ShellButton: default, outlined, flat, highlighted, checkable, icons and disabled"
        surface: true

        Flow {
            width: 720
            spacing: Tokens.spacing_m

            ShellButton {
                text: "Default"
            }

            ShellButton {
                text: "Outlined"
                flat: true
                outlined: true
            }

            ShellButton {
                text: "Flat"
                flat: true
            }

            ShellButton {
                text: "Highlighted"
                highlighted: true
            }

            ShellButton {
                text: checked ? "Checked" : "Unchecked"
                checkable: true
                checked: true
                highlighted: checked
            }

            ShellButton {
                iconName: "preferences-system"
                text: "Settings"
            }

            ShellButton {
                iconName: "audio-volume-high"
                label: "Audio controls"
            }

            ShellButton {
                text: "Disabled"
                enabled: false
            }
        }
    }

    Variant {
        name: "ShellComboBox: active and disabled"
        surface: true

        Row {
            spacing: Tokens.spacing_l

            ShellComboBox {
                id: modeCombo

                Accessible.name: "Placement mode"
                model: ["Snapping", "Tiling", "Scrolling"]
                currentIndex: 1
            }

            ShellComboBox {
                Accessible.name: "Disabled selector"
                model: ["Disabled option"]
                enabled: false
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Selected: " + modeCombo.currentText
                color: Appearance.muted
                font.family: Tokens.font_family_mono
                font.pixelSize: Tokens.font_size_label_s
                font.weight: Design.Metrics.weightBody
            }
        }
    }

    Variant {
        name: "ShellIcon and ThemeIcon: inline vectors, themed icons and fallbacks"
        surface: true

        Row {
            spacing: Tokens.spacing_l

            ShellIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "audio-volume-high"
            }

            ShellIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "network-wireless"
            }

            ShellIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "preferences-system"
                color: Appearance.accent
            }

            ShellIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "nonexistent-storybook-icon"
                fallback: "application-x-executable"
            }

            ThemeIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "audio-volume-high"
                fallback: "application-x-executable"
                isMask: true
                color: Appearance.text
            }

            ThemeIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "preferences-system"
                fallback: "application-x-executable"
                isMask: false
            }

            ThemeIcon {
                width: Tokens.spacing_xl
                height: Tokens.spacing_xl
                source: "nonexistent-storybook-icon"
                fallback: "network-wireless"
                isMask: true
                color: Appearance.accent
            }
        }
    }

    Variant {
        name: "FocusRing: static focus preview and interactive keyboard focus"
        surface: true

        Row {
            spacing: Tokens.spacing_xl

            Item {
                width: 112
                height: 36

                Item {
                    id: forcedFocusProxy

                    readonly property bool visualFocus: true
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: 96
                    height: 28
                    radius: Tokens.radius_s
                    color: Appearance.accent

                    FocusRing {
                        control: forcedFocusProxy
                        controlRadius: parent.radius
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "Focused"
                        color: Theme.on_primary
                        font.family: Tokens.font_family_ui
                        font.pixelSize: Tokens.font_size_label_s
                        font.weight: Tokens.font_weight_medium
                    }
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spacing_s

                Control {
                    id: liveFocusTarget

                    implicitWidth: 96
                    implicitHeight: 30
                    focusPolicy: Qt.StrongFocus
                    Accessible.role: Accessible.Button
                    Accessible.name: "Keyboard focus target"

                    background: Rectangle {
                        radius: Tokens.radius_s
                        color: Appearance.recess
                        border.width: 1
                        border.color: Appearance.outline

                        FocusRing {
                            control: liveFocusTarget
                            controlRadius: parent.radius
                        }
                    }

                    contentItem: Text {
                        text: liveFocusTarget.visualFocus ? "Active" : "Tab here"
                        color: Appearance.text
                        font.family: Tokens.font_family_ui
                        font.pixelSize: Tokens.font_size_label_s
                        font.weight: Design.Metrics.weightBody
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                ShellButton {
                    text: "Focus"
                    onClicked: liveFocusTarget.forceActiveFocus(Qt.TabFocusReason)
                }
            }
        }
    }

    Variant {
        name: "Keycap chords and PhosphorMark variants"
        surface: true

        Row {
            spacing: Tokens.spacing_xl

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spacing_xs

                Keycap {
                    text: "Super"
                }

                Keycap {
                    text: "Shift"
                }

                Keycap {
                    text: "Return"
                }
            }

            Row {
                spacing: Tokens.spacing_m

                PhosphorMark {
                    implicitWidth: Tokens.spacing_xxl
                    implicitHeight: Tokens.spacing_xxl
                }

                PhosphorMark {
                    implicitWidth: Tokens.spacing_xxl
                    implicitHeight: Tokens.spacing_xxl
                    color: Appearance.text
                }

                PhosphorMark {
                    implicitWidth: Tokens.spacing_xxl
                    implicitHeight: Tokens.spacing_xxl
                    isMask: false
                }
            }
        }
    }

    Variant {
        name: "TabularText with tickOnChange, DecorationSlot and SettleAnimation"
        surface: true

        Row {
            spacing: Tokens.spacing_xl

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spacing_m

                TabularText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "14:32:" + String(10 + (story.tickCount % 50)).padStart(2, "0")
                    font.pixelSize: Tokens.font_size_title_m
                    tickOnChange: true
                    t: 0.15
                }

                TabularText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: (64.2 + (story.tickCount % 10) * 1.3).toFixed(1) + "%"
                    font.pixelSize: Tokens.font_size_title_m
                    tickOnChange: true
                    t: 0.55
                }

                ShellButton {
                    text: "Tick"
                    onClicked: story.tickCount += 1
                }
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.spacing_s

                Rectangle {
                    id: decoratedFrame

                    width: 140
                    height: 44
                    radius: Math.min(Tokens.radius_m, Appearance.radius)
                    color: Appearance.recess
                    border.width: decorationSlot.active ? 0 : 1
                    border.color: Appearance.outline

                    DecorationSlot {
                        id: decorationSlot

                        anchors.fill: parent
                        component: story.decorationActive ? sampleDecoration : null
                        contentItem: decoratedFrame
                        surfacePath: "shell.storybook.sample"
                        focused: true
                    }

                    Text {
                        anchors.centerIn: parent
                        text: decorationSlot.active ? "Pack active" : "Own border"
                        color: Appearance.text
                        font.family: Tokens.font_family_ui
                        font.pixelSize: Tokens.font_size_label_s
                        font.weight: Design.Metrics.weightBody
                    }
                }

                ShellButton {
                    anchors.verticalCenter: parent.verticalCenter
                    text: story.decorationActive ? "Disable" : "Enable"
                    onClicked: story.decorationActive = !story.decorationActive
                }
            }

            Column {
                spacing: Tokens.spacing_s

                Rectangle {
                    id: settleTrack

                    width: 200
                    height: 20
                    radius: Tokens.radius_full
                    color: Appearance.recess
                    border.width: 1
                    border.color: Appearance.outline

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.margins: 3
                        width: Math.max(14, (settleTrack.width - 6) * story.settleProgress)
                        radius: Tokens.radius_full
                        color: Qt.alpha(Appearance.accent, 0.35)

                        Behavior on width {
                            SettleAnimation {}
                        }
                    }

                    Rectangle {
                        y: Tokens.spacing_xxs
                        x: 2 + (settleTrack.width - width - 4) * story.settleProgress
                        width: Tokens.spacing_l
                        height: Tokens.spacing_l
                        radius: Tokens.radius_s
                        color: Appearance.accent

                        Behavior on x {
                            SettleAnimation {}
                        }
                    }
                }

                Row {
                    spacing: Tokens.spacing_s

                    ShellButton {
                        text: "15%"
                        highlighted: story.settleProgress === 0.15
                        onClicked: story.settleProgress = 0.15
                    }

                    ShellButton {
                        text: "50%"
                        highlighted: story.settleProgress === 0.5
                        onClicked: story.settleProgress = 0.5
                    }

                    ShellButton {
                        text: "85%"
                        highlighted: story.settleProgress === 0.85
                        onClicked: story.settleProgress = 0.85
                    }
                }
            }
        }
    }
}
