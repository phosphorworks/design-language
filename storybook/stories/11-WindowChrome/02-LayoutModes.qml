// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Chrome as Chrome

// Interactive comparison of Floating, Tiled (Master-Stack), Scrolling Tabbed Column
// and Maximized Phosphor window chrome modes.
Item {
    id: root

    property string materialOverride: "auto"
    property string densityOverride: "auto"
    property bool showTiledTitleBars: true
    property bool showDropPreview: true
    property int floatingFocus: 1
    property int tiledFocus: 0
    property int currentColumnTab: 0
    property bool pinnedTile: true

    readonly property bool useGlass: materialOverride === "auto" ? Theme.material === "glass" : materialOverride === "glass"
    readonly property bool useCompact: densityOverride === "auto" ? Metrics.compact : densityOverride === "compact"

    readonly property var columnTabs: [
        {
            "title": "Style.h",
            "icon": "code",
            "urgent": false,
            "summary": "struct DecorationStyle { titleBarHeight = 36; borderWidth = 1; };"
        },
        {
            "title": "Theme.qml",
            "icon": "palette",
            "urgent": false,
            "summary": "readonly property color shellSurface: tint(surface, glassOpacity)"
        },
        {
            "title": "Alert",
            "icon": "bell",
            "urgent": true,
            "summary": "Warning on check-prose: verify titlebar documentation."
        }
    ]
    readonly property var _activeTab: (currentColumnTab >= 0 && currentColumnTab < columnTabs.length) ? columnTabs[currentColumnTab] : columnTabs[0]

    implicitHeight: content.height + 2 * Metrics.pageMargin

    // Reusable viewport container with subtle Phosphor wallpaper glow.
    component ViewportCard: Column {
        id: card

        property string heading
        property string caption
        default property alias scene: stage.data

        spacing: Metrics.space8

        Row {
            width: parent.width
            spacing: Metrics.space8

            Text {
                id: headingText

                text: card.heading
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }

            Text {
                anchors.baseline: headingText.baseline
                width: Math.max(0, parent.width - headingText.implicitWidth - Metrics.space8)
                elide: Text.ElideRight
                text: card.caption
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }
        }

        Rectangle {
            id: stage

            width: parent.width
            height: 288
            radius: Metrics.radiusCard
            color: Theme.desktop
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true

            Rectangle {
                x: parent.width * 0.52
                y: -parent.height * 0.35
                width: parent.width * 0.65
                height: width
                radius: width / 2
                color: Theme.tint(Theme.accent, Theme.dark ? 0.14 : 0.11)
            }
        }
    }

    Column {
        id: content

        readonly property bool _narrow: width < 820

        x: Metrics.pageMargin
        y: Metrics.space16
        width: Math.max(240, Math.min(root.width - 2 * Metrics.pageMargin, 1060))
        spacing: Metrics.space16

        // Controls for material, density, tiled titlebars and drag-to-tab drop preview.
        Flow {
            width: parent.width
            spacing: Metrics.space16

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Material"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Material"
                    options: [
                        {
                            "value": "auto",
                            "text": "Auto"
                        },
                        {
                            "value": "glass",
                            "text": "Glass"
                        },
                        {
                            "value": "solid",
                            "text": "Solid"
                        }
                    ]
                    value: root.materialOverride
                    onPicked: value => root.materialOverride = value
                }
            }

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Density"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Density"
                    options: [
                        {
                            "value": "auto",
                            "text": "Auto"
                        },
                        {
                            "value": "comfortable",
                            "text": "Comfortable"
                        },
                        {
                            "value": "compact",
                            "text": "Compact"
                        }
                    ]
                    value: root.densityOverride
                    onPicked: value => root.densityOverride = value
                }
            }

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Tiled chrome"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Tiled titlebars"
                    options: [
                        {
                            "value": true,
                            "text": "Titlebar"
                        },
                        {
                            "value": false,
                            "text": "Border only"
                        }
                    ]
                    value: root.showTiledTitleBars
                    onPicked: value => root.showTiledTitleBars = value
                }
            }

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Tab drop"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Drag to tab preview"
                    options: [
                        {
                            "value": true,
                            "text": "Show"
                        },
                        {
                            "value": false,
                            "text": "Hide"
                        }
                    ]
                    value: root.showDropPreview
                    onPicked: value => root.showDropPreview = value
                }
            }
        }

        // 2x2 architectural layout mode comparison.
        Grid {
            width: parent.width
            columns: content._narrow ? 1 : 2
            columnSpacing: Metrics.space16
            rowSpacing: Metrics.space16

            readonly property real _cardW: content._narrow ? width : Math.max(0, (width - Metrics.space16) / 2)

            // Mode 1: Floating.
            ViewportCard {
                width: parent._cardW
                heading: "Floating"
                caption: "Click either window to swap elevation and focus rim"

                Chrome.WindowFrame {
                    x: 20
                    y: 22
                    z: root.floatingFocus === 0 ? 2 : 1
                    width: Math.max(160, parent.width - 116)
                    height: 186
                    mode: "floating"
                    focused: root.floatingFocus === 0
                    compact: root.useCompact
                    glass: root.useGlass
                    icon: "file"
                    title: "Release notes"
                    subtitle: "docs/chrome.md"
                    onActivated: root.floatingFocus = 0

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space12
                        spacing: Metrics.space6

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Unfocused floating windows drop into soft elevation."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }

                        Rectangle {
                            width: parent.width * 0.72
                            height: 8
                            radius: 4
                            color: Theme.field
                        }
                        Rectangle {
                            width: parent.width * 0.58
                            height: 8
                            radius: 4
                            color: Theme.field
                        }
                    }
                }

                Chrome.WindowFrame {
                    x: Math.min(94, Math.max(20, parent.width - width - 20))
                    y: 78
                    z: root.floatingFocus === 1 ? 2 : 1
                    width: Math.max(160, parent.width - 114)
                    height: 188
                    mode: "floating"
                    focused: root.floatingFocus === 1
                    compact: root.useCompact
                    glass: root.useGlass
                    icon: "terminal"
                    title: "Afterglow"
                    subtitle: "phosphor-works"
                    onActivated: root.floatingFocus = 1

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space12
                        spacing: Metrics.space6

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "$ ctest --preset standalone"
                            color: Theme.accent
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textSize("textLabel", 1)
                            font.weight: Metrics.weightBody
                        }
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "4/4 tests passed (0 warnings)"
                            color: Theme.success
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textSize("textLabel", 1)
                            font.weight: Metrics.weightBody
                        }
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Layered shadow and accent rim lift the active window."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }

            // Mode 2: Tiled (BSP / Master-Stack).
            ViewportCard {
                width: parent._cardW
                heading: "Tiled (Master-Stack)"
                caption: "Click any pane for a zero-shadow focus ring"

                Item {
                    anchors.fill: parent
                    anchors.margins: Metrics.space12

                    readonly property real gap: Chrome.ChromeSpec.windowGap
                    readonly property real leftW: Math.max(0, (width - gap) * 0.56)
                    readonly property real rightW: Math.max(0, width - gap - leftW)
                    readonly property real topH: Math.max(0, (height - gap) * 0.52)

                    Chrome.WindowFrame {
                        x: 0
                        y: 0
                        width: parent.leftW
                        height: parent.height
                        mode: "tiled"
                        focused: root.tiledFocus === 0
                        showTitleBar: root.showTiledTitleBars
                        compact: root.useCompact
                        glass: root.useGlass
                        showPinButton: true
                        showFloatButton: true
                        pinned: root.pinnedTile
                        icon: "code"
                        title: "compositor.cpp"
                        onActivated: root.tiledFocus = 0
                        onPinToggled: root.pinnedTile = !root.pinnedTile

                        Column {
                            anchors.fill: parent
                            anchors.margins: Metrics.space10
                            spacing: Metrics.space6

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: "Master pane"
                                color: root.tiledFocus === 0 ? Theme.text : Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightStrong
                            }
                            Rectangle {
                                width: parent.width * 0.85
                                height: 8
                                radius: 4
                                color: Theme.tint(Theme.accent, 0.25)
                            }
                            Rectangle {
                                width: parent.width * 0.65
                                height: 8
                                radius: 4
                                color: Theme.field
                            }
                            Rectangle {
                                width: parent.width * 0.74
                                height: 8
                                radius: 4
                                color: Theme.field
                            }
                        }
                    }

                    Chrome.WindowFrame {
                        x: parent.leftW + parent.gap
                        y: 0
                        width: parent.rightW
                        height: parent.topH
                        mode: "tiled"
                        focused: root.tiledFocus === 1
                        showTitleBar: root.showTiledTitleBars
                        compact: root.useCompact
                        glass: root.useGlass
                        showFloatButton: true
                        icon: "terminal"
                        title: "Build log"
                        onActivated: root.tiledFocus = 1

                        Column {
                            anchors.fill: parent
                            anchors.margins: Metrics.space10
                            spacing: Metrics.space4

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: "ninja: 0 warnings"
                                color: Theme.success
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textSize("textCaption", 1)
                                font.weight: Metrics.weightBody
                            }
                            Rectangle {
                                width: parent.width * 0.7
                                height: 7
                                radius: 3
                                color: Theme.field
                            }
                        }
                    }

                    Chrome.WindowFrame {
                        x: parent.leftW + parent.gap
                        y: parent.topH + parent.gap
                        width: parent.rightW
                        height: Math.max(0, parent.height - parent.topH - parent.gap)
                        mode: "tiled"
                        focused: root.tiledFocus === 2
                        showTitleBar: root.showTiledTitleBars
                        compact: root.useCompact
                        glass: root.useGlass
                        icon: "tune"
                        title: "Inspector"
                        onActivated: root.tiledFocus = 2

                        Column {
                            anchors.fill: parent
                            anchors.margins: Metrics.space10
                            spacing: Metrics.space4

                            Text {
                                width: parent.width
                                elide: Text.ElideRight
                                text: "radius " + Math.round(Chrome.ChromeSpec.tiledRadius) + " px, gap " + Chrome.ChromeSpec.windowGap + " px"
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                            Rectangle {
                                width: parent.width * 0.62
                                height: 7
                                radius: 3
                                color: Theme.field
                            }
                        }
                    }
                }
            }

            // Mode 3: Scrolling + Tabbed Column.
            ViewportCard {
                width: parent._cardW
                heading: "Scrolling + Tabbed column"
                caption: "Click tabs in the strip while the next column peeks"

                Item {
                    anchors.fill: parent
                    anchors.margins: Metrics.space12

                    readonly property real mainW: Math.max(0, width * 0.85)

                    Chrome.WindowFrame {
                        x: 0
                        y: 0
                        width: parent.mainW
                        height: parent.height
                        mode: "scrolling"
                        focused: true
                        compact: root.useCompact
                        glass: root.useGlass
                        tabs: root.columnTabs
                        currentTab: root.currentColumnTab
                        overflowCount: 2
                        dropHighlightIndex: root.showDropPreview ? 1 : -1
                        onTabSelected: index => root.currentColumnTab = index

                        Column {
                            anchors.fill: parent
                            anchors.margins: Metrics.space16
                            spacing: Metrics.space10

                            Row {
                                width: parent.width
                                spacing: Metrics.space8

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: root._activeTab.icon
                                    size: Metrics.iconSmall
                                    color: root._activeTab.urgent ? Theme.danger : Theme.accent
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.max(0, parent.width - Metrics.iconSmall - Metrics.space8)
                                    elide: Text.ElideRight
                                    text: root._activeTab.title
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textHeading
                                    font.weight: Metrics.weightStrong
                                }
                            }

                            Rectangle {
                                width: parent.width
                                height: 48
                                radius: Metrics.radiusInner
                                color: Theme.field
                                border.width: Metrics.lineWidth
                                border.color: Theme.line

                                Text {
                                    anchors.fill: parent
                                    anchors.margins: Metrics.space10
                                    verticalAlignment: Text.AlignVCenter
                                    elide: Text.ElideRight
                                    text: root._activeTab.summary
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Metrics.fontMono
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightBody
                                }
                            }

                            Text {
                                width: parent.width
                                wrapMode: Text.Wrap
                                text: "Integrated tabs keep the " + Chrome.ChromeSpec.titleBarHeight(root.useCompact) + " px header height with an active accent bar, urgent dot, overflow chip and drop rail."
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }

                    // Peeking next column in the horizontal scrolling viewport.
                    Chrome.WindowFrame {
                        x: parent.mainW + Chrome.ChromeSpec.windowGap
                        y: 0
                        width: parent.mainW
                        height: parent.height
                        mode: "scrolling"
                        focused: false
                        compact: root.useCompact
                        glass: root.useGlass
                        showButtons: false
                        icon: "globe"
                        title: "Docs"

                        Column {
                            anchors.fill: parent
                            anchors.margins: Metrics.space10
                            spacing: Metrics.space6

                            Rectangle {
                                width: 64
                                height: 8
                                radius: 4
                                color: Theme.field
                            }
                            Rectangle {
                                width: 48
                                height: 8
                                radius: 4
                                color: Theme.field
                            }
                        }
                    }
                }
            }

            // Mode 4: Maximized / Snapped.
            ViewportCard {
                width: parent._cardW
                heading: "Maximized / Snapped"
                caption: "Square outer corners meet the Lambent bar cleanly"

                // Miniature Lambent top bar strip meeting the maximized window cleanly.
                Rectangle {
                    id: miniBar

                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 30
                    color: Theme.shellSurface

                    // Subtle Phosphor spectrum hairline at the bottom of the shell bar.
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: Metrics.lineWidth
                        gradient: Gradient {
                            orientation: Gradient.Horizontal

                            GradientStop {
                                position: 0.0
                                color: Theme.tint(Theme.spectrum[0], 0.55)
                            }
                            GradientStop {
                                position: 0.35
                                color: Theme.tint(Theme.spectrum[1], 0.55)
                            }
                            GradientStop {
                                position: 0.7
                                color: Theme.tint(Theme.spectrum[2], 0.55)
                            }
                            GradientStop {
                                position: 1.0
                                color: Theme.tint(Theme.spectrum[3], 0.55)
                            }
                        }
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space8

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "phosphor"
                            size: 14
                            color: Theme.logo
                        }
                        WorkspaceStrip {
                            anchors.verticalCenter: parent.verticalCenter
                            scale: 0.7
                            transformOrigin: Item.Left
                            count: 3
                            occupied: [0, 1]
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "14:20"
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Icon {
                            name: "wifi"
                            size: 13
                            color: Theme.muted
                        }
                        Icon {
                            name: "volume"
                            size: 13
                            color: Theme.muted
                        }
                        Icon {
                            name: "battery"
                            size: 13
                            color: Theme.muted
                        }
                    }
                }

                Chrome.WindowFrame {
                    anchors.top: miniBar.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    mode: "maximized"
                    focused: true
                    compact: root.useCompact
                    glass: root.useGlass
                    icon: "globe"
                    title: "Phosphor Design Guide"
                    subtitle: "Maximized"

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space16
                        spacing: Metrics.space8

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Flush " + Metrics.lineWidth + " px hairline seam below the Lambent bar."
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightStrong
                        }
                        Text {
                            width: parent.width
                            wrapMode: Text.Wrap
                            text: "Outer corners flatten to " + Chrome.ChromeSpec.maximizedRadius + " px, floating shadows turn off and the maximize button switches to restore."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }
    }
}
