// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// Shell appearance workspace covering style polarity, material, density, motion, palette library
// and saved look presets. Wallpaper browsing lives in its own story.
Rectangle {
    id: root

    property string page: "style" // style, palettes, presets
    property string colorMode: "dark" // dark, light, system
    property string paletteSource: "library" // library, wallpaper, custom
    property string accent: "blue"
    property string material: "glass" // glass, solid, light
    property string density: "comfortable" // comfortable, compact
    property string motionMode: "fluid" // fluid, reduced
    property string visualizer: "ribbon"
    property bool notificationPreviews: true
    property bool dirty: false

    property string paletteFilter: "all" // all, included, saved
    property string paletteQuery
    property string selectedPalette: "Midnight"
    property string selectedPreset: "Default Glass"

    readonly property bool compact: width < 760
    readonly property real _sidebarWidth: compact ? 64 : 188
    readonly property var _pages: [
        {
            "id": "style",
            "title": "Style",
            "description": "Color mode, surface material, density and motion.",
            "icon": "tune"
        },
        {
            "id": "palettes",
            "title": "Palettes",
            "description": "Browse included and saved color palettes.",
            "icon": "palette"
        },
        {
            "id": "presets",
            "title": "Presets",
            "description": "Apply or save complete shell look presets.",
            "icon": "layers"
        }
    ]
    readonly property var _currentPage: _pages.find(item => item.id === page) ?? _pages[0]

    readonly property var _palettes: [
        {
            "name": "Midnight",
            "included": true,
            "surface": "#141821",
            "card": "#1d2330",
            "stops": ["#22D3EE", "#3B82F6", "#A855F7", "#F43F5E"]
        },
        {
            "name": "Ember",
            "included": true,
            "surface": "#1c1514",
            "card": "#281e1c",
            "stops": ["#F59E0B", "#F97316", "#EF4444", "#F43F5E"]
        },
        {
            "name": "Paper",
            "included": true,
            "surface": "#f3f5f8",
            "card": "#ffffff",
            "stops": ["#0EA5E9", "#2563EB", "#7C3AED", "#E11D48"]
        },
        {
            "name": "Fjord",
            "included": true,
            "surface": "#121a1e",
            "card": "#1a252b",
            "stops": ["#14B8A6", "#0EA5E9", "#6366F1", "#8B5CF6"]
        },
        {
            "name": "Forest",
            "included": false,
            "surface": "#131b17",
            "card": "#1c2822",
            "stops": ["#22C55E", "#10B981", "#06B6D4", "#3B82F6"]
        },
        {
            "name": "Dusk Rose",
            "included": false,
            "surface": "#1b141c",
            "card": "#271d29",
            "stops": ["#EC4899", "#F43F5E", "#A855F7", "#6366F1"]
        }
    ]

    readonly property string _normalizedQuery: paletteQuery.trim().toLowerCase()
    readonly property var _filteredPalettes: _palettes.filter(item => {
        if (paletteFilter === "included" && !item.included)
            return false;
        if (paletteFilter === "saved" && item.included)
            return false;
        if (_normalizedQuery !== "" && !item.name.toLowerCase().includes(_normalizedQuery))
            return false;
        return true;
    })

    readonly property var _presets: [
        {
            "name": "Default Glass",
            "edge": "top",
            "material": "Glass",
            "density": "Comfortable",
            "surface": "#141821",
            "stops": ["#22D3EE", "#3B82F6", "#A855F7", "#F43F5E"]
        },
        {
            "name": "Compact Solid",
            "edge": "bottom",
            "material": "Solid",
            "density": "Compact",
            "surface": "#121a1e",
            "stops": ["#14B8A6", "#0EA5E9", "#6366F1", "#8B5CF6"]
        },
        {
            "name": "Daylight Paper",
            "edge": "top",
            "material": "Paper",
            "density": "Comfortable",
            "surface": "#eef2f6",
            "stops": ["#0EA5E9", "#2563EB", "#7C3AED", "#E11D48"]
        },
        {
            "name": "Warm Ember",
            "edge": "bottom",
            "material": "Glass",
            "density": "Comfortable",
            "surface": "#1c1514",
            "stops": ["#F59E0B", "#F97316", "#EF4444", "#F43F5E"]
        }
    ]

    width: 920
    implicitWidth: 920
    implicitHeight: Math.max(540, mainArea.implicitHeight + (root.dirty ? footerBar.height : 0))
    height: implicitHeight
    radius: Metrics.radiusSurface
    color: Theme.shellSurface
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // Left navigation rail.
    Rectangle {
        id: sidebar

        x: Metrics.lineWidth
        y: Metrics.lineWidth
        width: root._sidebarWidth
        height: parent.height - 2 * Metrics.lineWidth
        color: Theme.sidebar

        Rectangle {
            anchors.right: parent.right
            width: Metrics.lineWidth
            height: parent.height
            color: Theme.line
        }

        Column {
            x: Metrics.space10
            y: Metrics.pad
            width: parent.width - 2 * Metrics.space10
            spacing: Metrics.space6

            Text {
                visible: !root.compact
                x: Metrics.space8
                text: "Appearance"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            Item {
                visible: !root.compact
                width: 1
                height: Metrics.space6
            }

            Repeater {
                model: root._pages

                T.AbstractButton {
                    id: navBtn

                    required property var modelData
                    readonly property bool active: root.page === modelData.id

                    width: parent.width
                    height: Metrics.navRowHeight + Metrics.space6
                    hoverEnabled: true
                    onClicked: root.page = modelData.id

                    Accessible.name: modelData.title

                    background: Rectangle {
                        radius: Metrics.radiusControl
                        color: navBtn.active ? Theme.selected : navBtn.hovered ? Theme.hover : "transparent"

                        Behavior on color {
                            Tint {}
                        }

                        Rectangle {
                            visible: navBtn.active
                            x: 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: Metrics.markerWidth
                            height: parent.height - 2 * Metrics.space6
                            radius: width / 2
                            color: Theme.accent
                        }

                        FocusRing {
                            target: navBtn
                            around: parent.radius
                        }
                    }

                    contentItem: Item {
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            x: root.compact ? (parent.width - width) / 2 : Metrics.space12
                            spacing: Metrics.space10

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: navBtn.modelData.icon
                                size: Metrics.iconSize
                                color: navBtn.active ? Theme.accent : Theme.muted
                            }

                            Text {
                                visible: !root.compact
                                anchors.verticalCenter: parent.verticalCenter
                                text: navBtn.modelData.title
                                textFormat: Text.PlainText
                                color: navBtn.active ? Theme.text : Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: navBtn.active ? Metrics.weightStrong : Metrics.weightBody
                            }
                        }
                    }
                }
            }
        }
    }

    // Main content column.
    Column {
        id: mainArea

        x: sidebar.x + sidebar.width
        y: 0
        width: root.width - x
        padding: Metrics.pageMargin
        spacing: Metrics.gapLoose

        // Page header.
        Item {
            width: mainArea.width - 2 * mainArea.padding
            height: Math.max(headerCol.implicitHeight, headerActions.implicitHeight)

            Column {
                id: headerCol

                anchors.left: parent.left
                anchors.right: headerActions.left
                anchors.rightMargin: Metrics.gap
                spacing: Metrics.space4

                Text {
                    width: parent.width
                    text: root._currentPage.title
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textTitle
                    font.weight: Metrics.weightStrong
                }

                Text {
                    width: parent.width
                    text: root._currentPage.description
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                }
            }

            Row {
                id: headerActions

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space8

                Button {
                    visible: root.page === "presets"
                    icon.name: "download"
                    text: "Import preset"
                }

                Button {
                    visible: root.page === "presets"
                    highlighted: true
                    icon.name: "save"
                    text: "Save current look"
                }
            }
        }

        // ── Style page ───────────────────────────────────────────────────
        Column {
            visible: root.page === "style"
            width: mainArea.width - 2 * mainArea.padding
            spacing: Metrics.gapLoose

            // Color mode and accent palette card.
            Rectangle {
                width: parent.width
                height: colorCard.implicitHeight + 2 * Metrics.padCard
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Column {
                    id: colorCard

                    x: Metrics.padCard
                    y: Metrics.padCard
                    width: parent.width - 2 * Metrics.padCard
                    spacing: Metrics.gap

                    Text {
                        text: "Color and accent"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textHeading
                        font.weight: Metrics.weightStrong
                    }

                    SettingRow {
                        width: parent.width
                        text: "Color mode"

                        Segmented {
                            label: "Color mode"
                            options: [
                                {
                                    "value": "dark",
                                    "text": "Dark"
                                },
                                {
                                    "value": "light",
                                    "text": "Light"
                                },
                                {
                                    "value": "system",
                                    "text": "Follow system"
                                }
                            ]
                            value: root.colorMode
                            onPicked: value => {
                                root.colorMode = value;
                                root.dirty = true;
                            }
                        }
                    }

                    SettingRow {
                        width: parent.width
                        text: "Palette source"

                        Segmented {
                            label: "Palette source"
                            options: [
                                {
                                    "value": "library",
                                    "text": "Library"
                                },
                                {
                                    "value": "wallpaper",
                                    "text": "Wallpaper"
                                },
                                {
                                    "value": "custom",
                                    "text": "Custom"
                                }
                            ]
                            value: root.paletteSource
                            onPicked: value => {
                                root.paletteSource = value;
                                root.dirty = true;
                            }
                        }
                    }

                    SettingRow {
                        width: parent.width
                        text: "Accent color"

                        SwatchPicker {
                            value: root.accent
                            onPicked: value => {
                                root.accent = value;
                                root.dirty = true;
                            }
                        }
                    }
                }
            }

            // Surface material, density and motion card.
            Rectangle {
                width: parent.width
                height: materialCard.implicitHeight + 2 * Metrics.padCard
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Column {
                    id: materialCard

                    x: Metrics.padCard
                    y: Metrics.padCard
                    width: parent.width - 2 * Metrics.padCard
                    spacing: Metrics.gap

                    Text {
                        text: "Surface, density and motion"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textHeading
                        font.weight: Metrics.weightStrong
                    }

                    Row {
                        width: parent.width
                        spacing: Metrics.gap

                        Repeater {
                            model: [
                                {
                                    "id": "glass",
                                    "name": "Glass",
                                    "desc": "Translucent shell surfaces"
                                },
                                {
                                    "id": "solid",
                                    "name": "Solid",
                                    "desc": "Opaque dark panels"
                                },
                                {
                                    "id": "light",
                                    "name": "Paper",
                                    "desc": "Bright opaque surfaces"
                                }
                            ]

                            T.AbstractButton {
                                id: matBtn

                                required property var modelData
                                readonly property bool chosen: root.material === modelData.id

                                width: (parent.width - 2 * Metrics.gap) / 3
                                height: 68
                                hoverEnabled: true
                                onClicked: {
                                    root.material = modelData.id;
                                    root.dirty = true;
                                }

                                Accessible.name: modelData.name

                                background: Rectangle {
                                    radius: Metrics.radiusControl
                                    color: matBtn.chosen ? Theme.selected : matBtn.hovered ? Theme.hover : Theme.field
                                    border.width: matBtn.chosen ? Metrics.focusWidth : Metrics.lineWidth
                                    border.color: matBtn.chosen ? Theme.accent : Theme.line

                                    Behavior on color {
                                        Tint {}
                                    }

                                    FocusRing {
                                        target: matBtn
                                        around: parent.radius
                                    }
                                }

                                contentItem: Item {
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: Metrics.space12
                                        width: parent.width - 2 * Metrics.space12
                                        spacing: Metrics.space2

                                        Text {
                                            width: parent.width
                                            text: matBtn.modelData.name
                                            textFormat: Text.PlainText
                                            color: Theme.text
                                            font.family: Metrics.fontUi
                                            font.pixelSize: Metrics.textBody
                                            font.weight: Metrics.weightStrong
                                        }

                                        Text {
                                            width: parent.width
                                            text: matBtn.modelData.desc
                                            textFormat: Text.PlainText
                                            elide: Text.ElideRight
                                            color: Theme.muted
                                            font.family: Metrics.fontUi
                                            font.pixelSize: Metrics.textCaption
                                        }
                                    }
                                }
                            }
                        }
                    }

                    SettingRow {
                        width: parent.width
                        text: "Density"

                        Segmented {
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
                            value: root.density
                            onPicked: value => {
                                root.density = value;
                                root.dirty = true;
                            }
                        }
                    }

                    SettingRow {
                        width: parent.width
                        text: "Motion"

                        Segmented {
                            label: "Motion"
                            options: [
                                {
                                    "value": "fluid",
                                    "text": "Fluid"
                                },
                                {
                                    "value": "reduced",
                                    "text": "Reduced"
                                }
                            ]
                            value: root.motionMode
                            onPicked: value => {
                                root.motionMode = value;
                                root.dirty = true;
                            }
                        }
                    }

                    SettingRow {
                        width: parent.width
                        text: "Media visualizer"

                        Segmented {
                            label: "Media visualizer"
                            options: [
                                {
                                    "value": "ribbon",
                                    "text": "Ribbon"
                                },
                                {
                                    "value": "bars",
                                    "text": "Bars"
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
                            value: root.visualizer
                            onPicked: value => {
                                root.visualizer = value;
                                root.dirty = true;
                            }
                        }
                    }

                    SettingRow {
                        width: parent.width
                        text: "Notification previews"

                        Switch {
                            checked: root.notificationPreviews
                            onToggled: {
                                root.notificationPreviews = checked;
                                root.dirty = true;
                            }

                            Accessible.name: "Notification previews"
                        }
                    }
                }
            }
        }

        // ── Palettes page ────────────────────────────────────────────────
        Column {
            visible: root.page === "palettes"
            width: mainArea.width - 2 * mainArea.padding
            spacing: Metrics.gapLoose

            Row {
                width: parent.width
                spacing: Metrics.gap

                Segmented {
                    id: filterSeg

                    anchors.verticalCenter: parent.verticalCenter
                    label: "Palette filter"
                    options: [
                        {
                            "value": "all",
                            "text": "All"
                        },
                        {
                            "value": "included",
                            "text": "Included"
                        },
                        {
                            "value": "saved",
                            "text": "Saved"
                        }
                    ]
                    value: root.paletteFilter
                    onPicked: value => root.paletteFilter = value
                }

                SearchField {
                    id: paletteSearch

                    width: Math.max(180, parent.width - filterSeg.width - parent.spacing)
                    placeholderText: "Search palettes"
                    onTextChanged: if (root.paletteQuery !== text)
                        root.paletteQuery = text

                    Binding {
                        target: paletteSearch
                        property: "text"
                        value: root.paletteQuery
                    }
                }
            }

            Grid {
                id: paletteGrid

                visible: root._filteredPalettes.length > 0
                width: parent.width
                columns: root.compact ? 2 : 3
                spacing: Metrics.gap

                Repeater {
                    model: root._filteredPalettes

                    T.AbstractButton {
                        id: palTile

                        required property var modelData
                        readonly property bool chosen: root.selectedPalette === modelData.name

                        width: (paletteGrid.width - (paletteGrid.columns - 1) * paletteGrid.spacing) / paletteGrid.columns
                        height: 112
                        hoverEnabled: true
                        onClicked: {
                            root.selectedPalette = modelData.name;
                            root.dirty = true;
                        }

                        Accessible.name: modelData.name

                        background: Rectangle {
                            radius: Metrics.radiusCard
                            color: palTile.chosen ? Theme.selected : palTile.hovered ? Theme.hover : Theme.card
                            border.width: palTile.chosen ? Metrics.focusWidth : Metrics.lineWidth
                            border.color: palTile.chosen ? Theme.accent : Theme.line

                            Behavior on color {
                                Tint {}
                            }

                            FocusRing {
                                target: palTile
                                around: parent.radius
                            }
                        }

                        contentItem: Item {
                            Column {
                                x: Metrics.space12
                                y: Metrics.space12
                                width: parent.width - 2 * Metrics.space12
                                spacing: Metrics.space8

                                // Mini surface swatch with 4 brand colors.
                                Rectangle {
                                    width: parent.width
                                    height: 52
                                    radius: Metrics.radiusControl
                                    color: palTile.modelData.surface
                                    border.width: Metrics.lineWidth
                                    border.color: Theme.line

                                    Rectangle {
                                        x: Metrics.space8
                                        y: Metrics.space8
                                        width: parent.width - 2 * Metrics.space8
                                        height: 14
                                        radius: Metrics.radiusInner
                                        color: palTile.modelData.card
                                    }

                                    Row {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        anchors.margins: Metrics.space8
                                        spacing: Metrics.space4

                                        Repeater {
                                            model: palTile.modelData.stops

                                            Rectangle {
                                                required property color modelData

                                                width: (parent.width - 3 * Metrics.space4) / 4
                                                height: Metrics.space10
                                                radius: Metrics.markerWidth
                                                color: modelData
                                            }
                                        }
                                    }
                                }

                                Item {
                                    width: parent.width
                                    height: Metrics.lineBody

                                    Text {
                                        anchors.left: parent.left
                                        anchors.right: palChip.left
                                        anchors.rightMargin: Metrics.space8
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: palTile.modelData.name
                                        textFormat: Text.PlainText
                                        elide: Text.ElideRight
                                        color: Theme.text
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textBody
                                        font.weight: Metrics.weightStrong
                                    }

                                    Chip {
                                        id: palChip

                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: palTile.chosen ? "Active" : palTile.modelData.included ? "Included" : "Saved"
                                        tone: palTile.chosen ? "accent" : "neutral"
                                    }
                                }
                            }
                        }
                    }
                }
            }

            EmptyState {
                visible: root._filteredPalettes.length === 0
                width: parent.width
                iconName: "palette"
                text: "No matching palettes."

                Button {
                    text: "Clear search"
                    onClicked: {
                        root.paletteQuery = "";
                        root.paletteFilter = "all";
                    }
                }
            }
        }

        // ── Presets page ─────────────────────────────────────────────────
        Grid {
            id: presetGrid

            visible: root.page === "presets"
            width: mainArea.width - 2 * mainArea.padding
            columns: 2
            spacing: Metrics.gapLoose

            Repeater {
                model: root._presets

                Rectangle {
                    id: presetCard

                    required property var modelData
                    readonly property bool chosen: root.selectedPreset === modelData.name

                    width: (presetGrid.width - presetGrid.spacing) / 2
                    height: presetCol.implicitHeight + 2 * Metrics.padCard
                    radius: Metrics.radiusCard
                    color: Theme.card
                    border.width: chosen ? Metrics.focusWidth : Metrics.lineWidth
                    border.color: chosen ? Theme.accent : Theme.line

                    Column {
                        id: presetCol

                        x: Metrics.padCard
                        y: Metrics.padCard
                        width: parent.width - 2 * Metrics.padCard
                        spacing: Metrics.space10

                        // Miniature shell desktop preview.
                        Rectangle {
                            width: parent.width
                            height: 112
                            radius: Metrics.radiusControl
                            color: presetCard.modelData.surface
                            border.width: Metrics.lineWidth
                            border.color: Theme.line
                            clip: true

                            // Mini bar strip at top or bottom edge.
                            Rectangle {
                                x: Metrics.space8
                                y: presetCard.modelData.edge === "bottom" ? parent.height - height - Metrics.space8 : Metrics.space8
                                width: parent.width - 2 * Metrics.space8
                                height: 14
                                radius: Metrics.radiusInner
                                color: Theme.tint(presetCard.modelData.stops[1], 0.28)
                            }

                            // Mini spectrum ribbon across bottom of desktop preview.
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Metrics.space6

                                Repeater {
                                    model: presetCard.modelData.stops

                                    Rectangle {
                                        required property color modelData

                                        width: 28
                                        height: 28
                                        radius: Metrics.radiusInner
                                        color: modelData
                                    }
                                }
                            }
                        }

                        Item {
                            width: parent.width
                            height: Metrics.lineRow

                            Text {
                                anchors.left: parent.left
                                anchors.right: presetChips.left
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                text: presetCard.modelData.name
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightStrong
                            }

                            Row {
                                id: presetChips

                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Metrics.space6

                                Chip {
                                    text: presetCard.modelData.material
                                }

                                Chip {
                                    text: presetCard.modelData.density
                                }
                            }
                        }

                        Row {
                            spacing: Metrics.space8

                            Button {
                                highlighted: presetCard.chosen
                                text: presetCard.chosen ? "Active" : "Apply"
                                onClicked: root.selectedPreset = presetCard.modelData.name
                            }

                            Button {
                                flat: true
                                text: "Export"
                            }
                        }
                    }
                }
            }
        }
    }

    // Unsaved draft bar anchored at the bottom when pending changes exist.
    Rectangle {
        id: footerBar

        visible: root.dirty
        x: sidebar.x + sidebar.width
        anchors.bottom: parent.bottom
        width: root.width - x
        height: Metrics.controlHeight + 2 * Metrics.space12
        color: Theme.surface

        Rectangle {
            width: parent.width
            height: Metrics.lineWidth
            color: Theme.line
        }

        Text {
            x: Metrics.pageMargin
            anchors.verticalCenter: parent.verticalCenter
            text: "Previewing unsaved changes"
            textFormat: Text.PlainText
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textBody
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.pageMargin
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8

            Button {
                flat: true
                text: "Revert"
                onClicked: root.dirty = false
            }

            Button {
                highlighted: true
                text: "Apply"
                onClicked: root.dirty = false
            }
        }
    }
}
