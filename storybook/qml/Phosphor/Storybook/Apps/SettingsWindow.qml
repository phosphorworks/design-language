// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The settings app: the navigation at the left, one page at the right, and a bar that appears when
// there is a change to apply.
//
// A change shows immediately in the full interface, so the interface is the preview. The bar then
// offers "Discard" and "Apply". A page has one title and its cards. It has no tagline, no sentence
// below a setting and no second column of help. The Style page changes the real theme of the
// storybook.
WindowFrame {
    id: root

    property string page: "style"
    // The values that the user applied, and the values that the controls show.
    property var saved: root._defaults
    property var draft: root._defaults
    readonly property bool dirty: JSON.stringify(saved) !== JSON.stringify(draft)
    // Changes that the window starts with, as if the user made them. A story uses this to show a
    // state.
    property var start: ({})
    // False keeps a change in this window. The window then does not change the theme of the
    // interface around it.
    property bool live: true
    // The palette that the draft gives, in the scheme that the window shows. A live window shows
    // the scheme of the session. A palette with a primary role gives the accent, so the
    // accent choice shows only without one. A preset with a "dark" key gives the mode, so the
    // scheme choice shows only without one.
    readonly property var shownPalette: _palette(Object.assign({}, draft, {
        "scheme": _value("scheme")
    }))
    readonly property bool presetGivesMode: presets.find(entry => entry.id === draft.preset).palette.dark !== undefined
    // The system palette gives the mode of the system scheme when Qt does not know it.
    readonly property SystemPalette _system: SystemPalette {
        colorGroup: SystemPalette.Active
    }
    // The values that the toolbar of the storybook also sets. A live window shows the values of the
    // session, so that a change on the toolbar also shows in the window.
    readonly property list<string> _shared: ["scheme", "accent", "corners", "density", "glow", "material"]
    // True while this window writes its values to the session.
    property bool _writing: false

    // The presets of phosphor-theme (AppearanceStore::presetValues and ShellPalette::roles in
    // phosphor-shell-libs). A preset is a palette and a small number of settings. The palette is
    // the roles that the library gives the preset, with the role names of matugen: the shell gives
    // the same map to Theme.palette. Phosphor keeps the brand palette of this repository.
    readonly property var presets: [
        {
            "id": "phosphor",
            "name": "Phosphor",
            "values": {
                "scheme": "dark",
                "accent": "blue",
                "corners": 16,
                "spread": 10,
                "density": "comfortable",
                "edge": "top",
                "media": true,
                "glow": true,
                "material": "glass"
            },
            "palette": ({})
        },
        {
            "id": "paper",
            "name": "Paper",
            "values": {
                "scheme": "light",
                "corners": 24,
                "spread": 22,
                "glow": false,
                "material": "glass"
            },
            "palette": {
                "dark": false,
                "surface_dim": "#e3e6f0",
                "surface_container_low": "#e9ebf4",
                "background": "#eef0f7",
                "surface": "#eef0f7",
                "surface_container_lowest": "#f9fafc",
                "surface_container": "#e4e6ed",
                "surface_container_high": "#dddfe7",
                "surface_container_highest": "#d7d9e1",
                "surface_variant": "#d1d3db",
                "on_surface": "#1d202d",
                "on_surface_variant": "#444d71",
                "primary": "#4b3988",
                "on_primary": "#e3e6f0",
                "secondary": "#3d4c84",
                "tertiary": "#72506e",
                "source_color": "#3d4c84",
                "brand_stop_0": "#3d4c84",
                "brand_stop_1": "#4b3988",
                "brand_stop_2": "#72506e",
                "brand_stop_3": "#7b4c47"
            }
        },
        {
            "id": "ember",
            "name": "Ember",
            "values": {
                "scheme": "dark",
                "corners": 8,
                "spread": 10,
                "density": "compact",
                "edge": "bottom",
                "media": false,
                "glow": false,
                "material": "solid"
            },
            "palette": {
                "dark": true,
                "background": "#1c1e1b",
                "surface_container_low": "#22221e",
                "surface_container": "#272620",
                "surface_container_high": "#403c32",
                "surface_container_highest": "#4c483e",
                "surface_variant": "#58544a",
                "on_surface": "#eee9dc",
                "on_surface_variant": "#b6b1a4",
                "primary": "#d4b08a",
                "on_primary": "#1c1e1b",
                "secondary": "#e8c988",
                "tertiary": "#d3906c",
                "source_color": "#e8c988",
                "brand_stop_0": "#e8c988",
                "brand_stop_1": "#d4b08a",
                "brand_stop_2": "#d3906c",
                "brand_stop_3": "#d27b83"
            }
        }
    ]
    readonly property var wallpapers: [
        {
            "name": "Soft orbit",
            "source": Qt.resolvedUrl("../../../../assets/cover-awake.jpg"),
            "colors": ["#22D3EE", "#3B82F6", "#7C3AED", "#A855F7"]
        },
        {
            "name": "After hours",
            "source": Qt.resolvedUrl("../../../../assets/cover-a-walk.jpg"),
            "colors": ["#F43F5E", "#A855F7", "#3B82F6", "#0E7490"]
        },
        {
            "name": "Plain",
            "source": "",
            "colors": []
        }
    ]

    readonly property var _defaults: ({
            "preset": "phosphor",
            "scheme": "dark",
            "accent": "blue",
            "corners": 16,
            "spread": 10,
            "density": "comfortable",
            "glow": true,
            "material": "glass",
            "wallpaper": "Soft orbit",
            "fit": "fill",
            "follow": false,
            "edge": "top",
            "fused": true,
            "media": true,
            "stats": "numbers",
            "visualizer": "bars"
        })

    // The style values start from the toolbar of the storybook. They are read one time: a binding
    // to them would put back the saved values after each change.
    Component.onCompleted: {
        const first = Object.assign({}, _defaults);
        for (const key of _shared)
            first[key] = Session.globals[key];
        saved = first;
        draft = first;
        for (const key in start)
            set(key, start[key]);
    }

    // Changes one value of the draft and shows it in the interface.
    function set(key: string, value: var) {
        const next = Object.assign({}, draft);
        next[key] = value;
        const changed = [key];
        // A preset also sets the values that are a part of it.
        if (key === "preset") {
            const values = presets.find(entry => entry.id === value).values;
            Object.assign(next, values);
            changed.push(...Object.keys(values));
        }
        draft = next;
        _show(draft, changed);
    }

    // The value that a control of the window shows.
    function _value(key: string): var {
        return live && _shared.includes(key) ? Session.globals[key] : draft[key];
    }

    // Shows the values in the interface, and makes this window the owner of the palette. Only the
    // keys that changed go to the session.
    function _show(values: var, keys: list<string>) {
        if (!live)
            return;
        PaletteOwner.window = root;
        _writing = true;
        for (const key of _shared) {
            if (keys.includes(key))
                Session.setGlobal(key, values[key]);
        }
        _writing = false;
        Metrics.spread = values.spread;
    }

    // The palette of the draft is the palette of the interface. Only the window that owns the
    // palette writes it, so that the window that the user changed last gives the palette. The
    // scheme comes from the session, so that the toolbar of the storybook also changes it. The
    // binding then makes the grounds again when the scheme or the system scheme changes, also when
    // the shell follows the wallpaper.
    Binding {
        target: Theme
        property: "palette"
        when: root.live && PaletteOwner.window === root
        restoreMode: Binding.RestoreNone
        value: root.shownPalette
    }

    // The toolbar of the storybook and the other windows change the session. A live window puts
    // each such change into the saved values and the draft. Discard and Apply then keep the new
    // value, and the bar shows only the changes of this window.
    Connections {
        target: Session
        enabled: root.live

        function onGlobalsChanged() {
            if (root._writing)
                return;
            const keys = root._shared.filter(key => JSON.stringify(Session.globals[key]) !== JSON.stringify(root.draft[key]));
            if (keys.length === 0)
                return;
            const nextSaved = Object.assign({}, root.saved);
            const nextDraft = Object.assign({}, root.draft);
            for (const key of keys) {
                nextSaved[key] = Session.globals[key];
                nextDraft[key] = Session.globals[key];
            }
            root.saved = nextSaved;
            root.draft = nextDraft;
        }
    }

    // The palette of the preset. When the shell follows the wallpaper, the colors of the wallpaper
    // replace the accent, the focus and the spectrum. Each ground also gets a small part of the
    // first color. A ground takes the role that Theme reads for it in the mode: each ground in
    // front is lighter. The "dark" key of a preset gives the mode, as the scheme of the user does
    // not change the grounds of a preset. Without the key, the scheme gives the mode. The palette
    // then has no "dark" key, so that the toolbar of the storybook keeps its scheme choice. Theme
    // reads the mode from the background, which has the grounds of the mode of the scheme.
    function _palette(values: var): var {
        const palette = Object.assign({}, presets.find(entry => entry.id === values.preset).palette);
        const colors = wallpapers.find(entry => entry.name === values.wallpaper).colors;
        if (!values.follow || colors.length < 4)
            return palette;
        // Theme.dark cannot give the mode here. It follows palette.background, which this function
        // sets, so it keeps the mode of the last palette when the scheme changes. The system scheme
        // follows the rule of Theme.dark: the scheme of Qt, else the luminance of the window color.
        // A luminance of 0.5 or more is a contrast of 11 to 1 or more with black.
        const systemLight = Qt.styleHints.colorScheme === Qt.ColorScheme.Unknown ? Theme.contrast(_system.window, Qt.rgba(0, 0, 0, 1)) >= 11 : Qt.styleHints.colorScheme === Qt.ColorScheme.Light;
        const schemeLight = values.scheme === "light" || values.scheme === "system" && systemLight;
        const light = palette.dark !== undefined ? !palette.dark : schemeLight;
        const grounds = Theme.palettes[light ? "light" : "dark"];
        const roles = light ? {
            "surface_dim": "desktop",
            "surface_container_low": "sidebar",
            "surface": "surface",
            "surface_container_lowest": "card",
            "surface_container": "field",
            "surface_variant": "track"
        } : {
            "background": "desktop",
            "surface_container_low": "sidebar",
            "surface_container": "surface",
            "surface_container_high": "card",
            "surface_container_highest": "field",
            "surface_variant": "track"
        };
        for (const role in roles)
            palette[role] = Qt.tint(palette[role] ?? grounds[roles[role]], Theme.tint(colors[0], 0.07));
        palette.background = palette[light ? "surface_dim" : "background"];
        // The light scheme needs darker colors, so that the ink on them stays readable.
        palette.primary = light ? Qt.darker(colors[1], 1.5) : colors[1];
        palette.secondary = light ? Qt.darker(colors[0], 1.6) : colors[0];
        palette.tertiary = light ? Qt.darker(colors[2], 1.5) : colors[2];
        // Theme uses a stop as it is. The logo shows the first stop on the sidebar, and the edge
        // of the shell body shows the stops on the surface. In the light scheme a stop gets darker
        // until it has 3 to 1 on the two grounds.
        colors.forEach((color, index) => {
            let stop = color;
            for (let step = 0; light && step < 40 && Math.min(Theme.contrast(stop, palette.surface_container_low), Theme.contrast(stop, palette.surface)) < 3; ++step)
                stop = Qt.darker(stop, 1.05);
            palette["brand_stop_" + index] = stop;
        });
        return palette;
    }

    function discard() {
        const changed = Object.keys(saved).filter(key => JSON.stringify(saved[key]) !== JSON.stringify(draft[key]));
        draft = saved;
        _show(saved, changed);
    }

    function apply() {
        saved = draft;
    }

    implicitWidth: 940
    implicitHeight: 600
    icon: "facet"
    title: "Settings"
    focused: true

    // The palette and the spread are values of Theme and Metrics, which live longer than this
    // window. Only the owner puts them back, so that the palette of another window stays.
    Component.onDestruction: {
        if (PaletteOwner.window !== root)
            return;
        PaletteOwner.window = null;
        Theme.palette = ({});
        Metrics.spread = _defaults.spread;
    }

    component Page: Column {
        width: Math.min(pageArea.width - 2 * Metrics.pageMargin, Metrics.pageWidth)
        spacing: Metrics.gapLoose
    }

    component Choice: Segmented {
        required property string key

        value: root._value(key)
        onPicked: value => root.set(key, value)
    }

    component Toggle: Switch {
        required property string key

        checked: root.draft[key]
        onToggled: root.set(key, checked)
    }

    Rectangle {
        id: side

        width: Metrics.sidebarWidth
        height: parent.height
        color: Theme.sidebar

        TextField {
            id: search

            x: Metrics.pad
            y: Metrics.space4
            width: parent.width - 2 * Metrics.pad
            leftPadding: Metrics.space12 + Metrics.iconSize + Metrics.iconGap
            placeholderText: "Search"

            Icon {
                x: Metrics.space12
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                color: search.activeFocus ? Theme.text : Theme.muted
            }
        }

        NavList {
            x: Metrics.space8
            y: search.y + search.height + Metrics.gap
            width: parent.width - 2 * Metrics.space8
            filter: search.text
            current: root.page
            onPicked: id => root.page = id
            model: [
                {
                    "text": "Appearance",
                    "children": [
                        {
                            "id": "style",
                            "text": "Style",
                            "icon": "drop"
                        },
                        {
                            "id": "wallpaper",
                            "text": "Wallpaper",
                            "icon": "image"
                        },
                        {
                            "id": "bar",
                            "text": "Bar",
                            "icon": "bar"
                        },
                        {
                            "id": "presets",
                            "text": "Presets",
                            "icon": "folder"
                        }
                    ]
                },
                {
                    "text": "Placement",
                    "children": [
                        {
                            "id": "snapping",
                            "text": "Snapping",
                            "icon": "zones"
                        },
                        {
                            "id": "tiling",
                            "text": "Tiling",
                            "icon": "tiling"
                        },
                        {
                            "id": "scrolling",
                            "text": "Scrolling",
                            "icon": "scrolling"
                        }
                    ]
                }
            ]
        }
    }

    Item {
        id: pageArea

        anchors.left: side.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: applyBar.top
        clip: true

        Text {
            id: heading

            x: Metrics.pageMargin
            y: Metrics.space8
            text: ({
                    "style": "Style",
                    "wallpaper": "Wallpaper",
                    "bar": "Bar",
                    "presets": "Presets",
                    "snapping": "Snapping",
                    "tiling": "Tiling",
                    "scrolling": "Scrolling"
                })[root.page]
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textTitle
            font.weight: Metrics.weightStrong
        }

        Loader {
            x: Metrics.pageMargin
            y: heading.y + heading.height + Metrics.gapSection
            sourceComponent: ({
                    "style": stylePage,
                    "wallpaper": wallpaperPage,
                    "bar": barPage,
                    "presets": presetsPage
                })[root.page] ?? placementPage
        }
    }

    // The bar for a change that the user did not apply. It has no sentence: the two buttons tell
    // what the user can do.
    Rectangle {
        id: applyBar

        anchors.left: side.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.dirty ? Metrics.barHeight + Metrics.space12 : 0
        color: Theme.card
        clip: true

        Behavior on height {
            enabled: !Session.capture

            FlowSpring {}
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.pageMargin
            y: (Metrics.barHeight + Metrics.space12 - height) / 2
            spacing: Metrics.gap

            Button {
                flat: true
                text: "Discard"
                onClicked: root.discard()
            }
            Button {
                highlighted: true
                text: "Apply"
                onClicked: root.apply()
            }
        }
    }

    Component {
        id: stylePage

        Page {
            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Scheme"
                    visible: !root.presetGivesMode

                    Choice {
                        key: "scheme"
                        label: "Scheme"
                        options: [
                            {
                                "value": "dark",
                                "text": "Dark"
                            },
                            {
                                "value": "light",
                                "text": "Light"
                            }
                        ]
                    }
                }
                // A palette with a primary role gives the accent, so the choice shows only
                // without one.
                SettingRow {
                    text: "Accent"
                    visible: root.shownPalette.primary === undefined

                    SwatchPicker {
                        value: root._value("accent")
                        onPicked: value => root.set("accent", value)
                    }
                }
                SettingRow {
                    text: "Material"

                    Choice {
                        key: "material"
                        label: "Material"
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
                    }
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Corners"

                    Slider {
                        width: 220
                        from: 0
                        to: 24
                        stepSize: 2
                        suffix: "px"
                        value: root._value("corners")
                        onMoved: root.set("corners", value)
                    }
                }
                SettingRow {
                    text: "Gap between windows"

                    Slider {
                        width: 220
                        from: 0
                        to: 24
                        stepSize: 2
                        suffix: "px"
                        value: root.draft.spread
                        onMoved: root.set("spread", value)
                    }
                }
                SettingRow {
                    text: "Density"

                    Choice {
                        key: "density"
                        label: "Density"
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
                    }
                }
            }
        }
    }

    Component {
        id: wallpaperPage

        Page {
            Row {
                spacing: Metrics.gapLoose

                Repeater {
                    model: root.wallpapers

                    T.AbstractButton {
                        id: tile

                        required property var modelData
                        readonly property bool chosen: modelData.name === root.draft.wallpaper

                        width: 176
                        height: 110 + Metrics.space8 + Metrics.lineLabel
                        scale: down ? Metrics.pressScale : 1
                        onClicked: root.set("wallpaper", modelData.name)

                        Accessible.name: modelData.name

                        Behavior on scale {
                            SnapSpring {
                                epsilon: 0.002
                            }
                        }

                        contentItem: Item {
                            Artwork {
                                id: picture

                                width: parent.width
                                height: 110
                                radius: Metrics.radiusCard
                                source: tile.modelData.source
                                icon: "image"
                                tone: Theme.muted
                                asynchronous: !Session.capture
                            }
                            // The chosen wallpaper has the accent edge.
                            Rectangle {
                                anchors.fill: picture
                                radius: Metrics.radiusCard
                                color: "transparent"
                                border.width: Metrics.focusWidth
                                border.color: Theme.accent
                                opacity: tile.chosen ? 1 : 0

                                Behavior on opacity {
                                    Fade {}
                                }
                            }
                            Text {
                                anchors.top: picture.bottom
                                anchors.topMargin: Metrics.space8
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: tile.modelData.name
                                color: tile.chosen ? Theme.text : Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: tile.chosen ? Metrics.weightStrong : Metrics.weightBody
                            }
                        }

                        background: Item {
                            FocusRing {
                                target: tile
                                around: Metrics.radiusCard
                            }
                        }
                    }
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Fit"

                    Choice {
                        key: "fit"
                        label: "Fit"
                        options: [
                            {
                                "value": "fill",
                                "text": "Fill"
                            },
                            {
                                "value": "fit",
                                "text": "Fit"
                            },
                            {
                                "value": "center",
                                "text": "Center"
                            }
                        ]
                    }
                }
                SettingRow {
                    text: "Colors from the wallpaper"

                    Row {
                        spacing: Metrics.gapLoose

                        // The colors that the shell gets from the chosen wallpaper.
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space4

                            Repeater {
                                model: root.wallpapers.find(entry => entry.name === root.draft.wallpaper).colors

                                Rectangle {
                                    required property string modelData

                                    width: 16
                                    height: 16
                                    radius: root.draft.follow ? 8 : Metrics.radiusInner
                                    color: modelData
                                    opacity: root.draft.follow ? 1 : 0.4

                                    Behavior on radius {
                                        FlowSpring {}
                                    }
                                }
                            }
                        }

                        Toggle {
                            key: "follow"
                        }
                    }
                }
            }
        }
    }

    Component {
        id: barPage

        Page {
            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Position"

                    Choice {
                        key: "edge"
                        label: "Position"
                        options: [
                            {
                                "value": "top",
                                "text": "Top"
                            },
                            {
                                "value": "bottom",
                                "text": "Bottom"
                            }
                        ]
                    }
                }
                SettingRow {
                    text: "Panels join the bar"

                    Toggle {
                        key: "fused"
                    }
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Media"

                    Toggle {
                        key: "media"
                    }
                }
                SettingRow {
                    text: "Visualizer"

                    Choice {
                        key: "visualizer"
                        label: "Visualizer"
                        enabled: root.draft.media
                        opacity: enabled ? 1 : Theme.disabled
                        options: [
                            {
                                "value": "bars",
                                "text": "Bars"
                            },
                            {
                                "value": "ribbon",
                                "text": "Ribbon"
                            },
                            {
                                "value": "halo",
                                "text": "Halo"
                            },
                            {
                                "value": "off",
                                "text": "Off"
                            }
                        ]
                    }
                }
                SettingRow {
                    text: "System load"

                    Choice {
                        key: "stats"
                        label: "System load"
                        options: [
                            {
                                "value": "numbers",
                                "text": "Numbers"
                            },
                            {
                                "value": "meters",
                                "text": "Meters"
                            },
                            {
                                "value": "traces",
                                "text": "Traces"
                            },
                            {
                                "value": "off",
                                "text": "Off"
                            }
                        ]
                    }
                }
            }
        }
    }

    Component {
        id: presetsPage

        Page {
            SettingGroup {
                width: parent.width

                Repeater {
                    model: root.presets

                    ListRow {
                        required property var modelData

                        width: parent.width
                        icon: "drop"
                        text: modelData.name
                        selected: modelData.id === root.draft.preset
                        onClicked: root.set("preset", modelData.id)
                    }
                }
            }

            Button {
                text: "Save the current style as a preset"
            }
        }
    }

    Component {
        id: placementPage

        Page {
            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Gap between windows"

                    Slider {
                        width: 220
                        from: 0
                        to: 24
                        stepSize: 2
                        suffix: "px"
                        value: 8
                    }
                }
                SettingRow {
                    text: "Gap at the screen edge"

                    Slider {
                        width: 220
                        from: 0
                        to: 24
                        stepSize: 2
                        suffix: "px"
                        value: 12
                    }
                }
                SettingRow {
                    text: "Smart gaps"

                    Switch {}
                }
            }
        }
    }
}
