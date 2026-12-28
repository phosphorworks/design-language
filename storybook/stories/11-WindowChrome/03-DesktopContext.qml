// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Shell
import Phosphor.Storybook.Chrome as Chrome

// Full desktop scene with the Lambent top bar, bottom dock, SSD windows and a CSD window.
// Every surface shares the same design language.
Item {
    id: scene

    property bool fill: true
    // Active window index: 0 = Terminal SSD, 1 = Tabbed SSD column, 2 = CSD coexistence window.
    property int activeWindow: 0
    property int docTabIndex: 0

    readonly property var docTabs: [
        {
            "title": "DecorationStyle.h",
            "icon": "code",
            "urgent": false,
            "lines": ["struct DecorationStyle {", "    std::int32_t titleBarHeight = 36;", "    std::int32_t borderWidth = 1;", "    std::array<std::uint16_t, 4> cornerRadii{14, 14, 14, 14};", "};"]
        },
        {
            "title": "Theme.qml",
            "icon": "palette",
            "urgent": false,
            "lines": ["property real glassOpacity: dark ? 0.93 : 0.99", "readonly property color shellSurface: tint(surface, glassOpacity)", "readonly property color card: _role(\"surface\", _now.card)", "readonly property color accent: _role(\"primary\", blue)"]
        },
        {
            "title": "SPEC.md",
            "icon": "bell",
            "urgent": true,
            "lines": ["# Phosphor Window Chrome", "Close stays quiet at rest and tints only on hover.", "Floating windows use layered contact and ambient shadows.", "Tiled panes use 2 px accent borders with clean gutters."]
        }
    ]
    readonly property var _activeDocTab: (docTabIndex >= 0 && docTabIndex < docTabs.length) ? docTabs[docTabIndex] : docTabs[0]

    readonly property string activeAppName: activeWindow === 0 ? "Afterglow" : (activeWindow === 1 ? _activeDocTab.title : "Browser")
    readonly property string activeAppIcon: activeWindow === 0 ? "terminal" : (activeWindow === 1 ? "code" : "globe")

    // Persistent QtObject entries update focus reactively without rebuilding dock delegates.
    readonly property list<QtObject> dockApps: [
        QtObject {
            readonly property string sample: "terminal"
            readonly property string iconName: ""
            readonly property string name: "Afterglow"
            readonly property bool running: true
            readonly property bool focused: scene.activeWindow === 0
            readonly property int windows: 1
            readonly property bool attention: false
            readonly property bool separator: false
        },
        QtObject {
            readonly property string sample: "editor"
            readonly property string iconName: ""
            readonly property string name: "Code"
            readonly property bool running: true
            readonly property bool focused: scene.activeWindow === 1
            readonly property int windows: 3
            readonly property bool attention: false
            readonly property bool separator: false
        },
        QtObject {
            readonly property string sample: "browser"
            readonly property string iconName: ""
            readonly property string name: "Browser"
            readonly property bool running: true
            readonly property bool focused: scene.activeWindow === 2
            readonly property int windows: 1
            readonly property bool attention: false
            readonly property bool separator: false
        },
        QtObject {
            readonly property string sample: "files"
            readonly property string iconName: ""
            readonly property string name: "Files"
            readonly property bool running: false
            readonly property bool focused: false
            readonly property int windows: 0
            readonly property bool attention: false
            readonly property bool separator: false
        },
        QtObject {
            readonly property string sample: "chat"
            readonly property string iconName: ""
            readonly property string name: "Messages"
            readonly property bool running: true
            readonly property bool focused: false
            readonly property int windows: 1
            readonly property bool attention: true
            readonly property bool separator: false
        },
        QtObject {
            readonly property string sample: ""
            readonly property string iconName: ""
            readonly property string name: ""
            readonly property bool running: false
            readonly property bool focused: false
            readonly property int windows: 0
            readonly property bool attention: false
            readonly property bool separator: true
        },
        QtObject {
            readonly property string sample: ""
            readonly property string iconName: "tune"
            readonly property string name: "Settings"
            readonly property bool running: false
            readonly property bool focused: false
            readonly property int windows: 0
            readonly property bool attention: false
            readonly property bool separator: false
        }
    ]

    Component {
        id: dockArt

        Item {
            id: artRoot

            readonly property var _app: parent ? parent.app ?? null : null
            readonly property bool _hasSample: _app !== null && (_app.sample ?? "") !== ""

            AppIconSample {
                anchors.fill: parent
                visible: artRoot._hasSample
                kind: artRoot._hasSample ? artRoot._app.sample : "browser"
                size: parent.width
            }

            Icon {
                anchors.centerIn: parent
                visible: !artRoot._hasSample && artRoot._app !== null
                name: artRoot._app ? artRoot._app.iconName ?? "" : ""
                size: parent.width * 0.68
                color: Theme.muted
            }
        }
    }

    // Atmospheric Phosphor desktop wallpaper derived purely from Theme tokens.
    Rectangle {
        anchors.fill: parent
        color: Theme.desktop
        clip: true

        Rectangle {
            x: parent.width * 0.48
            y: -parent.height * 0.25
            width: parent.width * 0.72
            height: width
            radius: width / 2
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Theme.tint(Theme.accent, Theme.dark ? 0.22 : 0.16)
                }
                GradientStop {
                    position: 1.0
                    color: "transparent"
                }
            }
        }

        Rectangle {
            x: -parent.width * 0.14
            y: parent.height * 0.34
            width: parent.width * 0.56
            height: width
            radius: width / 2
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Theme.tint(Theme.accent, Theme.dark ? 0.16 : 0.12)
                }
                GradientStop {
                    position: 1.0
                    color: "transparent"
                }
            }
        }

        Rectangle {
            x: parent.width * 0.62
            y: parent.height * 0.45
            width: parent.width * 0.48
            height: width
            radius: width / 2
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Theme.tint(Theme.accent, Theme.dark ? 0.14 : 0.1)
                }
                GradientStop {
                    position: 1.0
                    color: "transparent"
                }
            }
        }
    }

    // Real Lambent top bar anchored cleanly at the top edge.
    BarStrip {
        id: topBar

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        edge: "top"
        app: scene.activeAppName
        appIcon: scene.activeAppIcon
        layoutMode: "scrolling"
        tags: ["dev", "chrome"]
        tabGroups: 1
    }

    // Desktop workspace area between the Lambent bar and bottom dock.
    Item {
        id: workspaceArea

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: bottomDock.top
        anchors.leftMargin: Metrics.screenInset + Metrics.space6
        anchors.rightMargin: Metrics.screenInset + Metrics.space6
        anchors.topMargin: Metrics.surfaceGap + Metrics.barHeight + Chrome.ChromeSpec.windowGap
        anchors.bottomMargin: Metrics.space16

        readonly property real gap: Chrome.ChromeSpec.windowGap
        readonly property real leftW: Math.max(0, Math.round((width - gap) * 0.54))
        readonly property real rightW: Math.max(0, width - gap - leftW)
        readonly property real rightTopH: Math.max(0, Math.round((height - gap) * 0.56))

        // 1. Focused SSD floating terminal window (Afterglow).
        Chrome.WindowFrame {
            x: 0
            y: 0
            width: parent.leftW
            height: parent.height
            mode: "floating"
            focused: scene.activeWindow === 0
            icon: "terminal"
            title: "Afterglow"
            subtitle: "~/phosphor-works/design-language"
            onActivated: scene.activeWindow = 0

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space16
                spacing: Metrics.space10

                // Realistic terminal session header chips.
                Row {
                    spacing: Metrics.space8

                    Rectangle {
                        height: 22
                        width: branchText.implicitWidth + Metrics.space12
                        radius: Metrics.radiusInner
                        color: Theme.tint(Theme.accent, Theme.dark ? 0.18 : 0.14)
                        border.width: Metrics.lineWidth
                        border.color: Theme.tint(Theme.accent, 0.36)

                        Text {
                            id: branchText

                            anchors.centerIn: parent
                            text: "phosphor-window-chrome"
                            textFormat: Text.PlainText
                            color: Theme.accent
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }

                    Rectangle {
                        height: 22
                        width: statusText.implicitWidth + Metrics.space12
                        radius: Metrics.radiusInner
                        color: Theme.tint(Theme.success, Theme.dark ? 0.18 : 0.14)

                        Text {
                            id: statusText

                            anchors.centerIn: parent
                            text: "4/4 green"
                            textFormat: Text.PlainText
                            color: Theme.success
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }
                }

                // Terminal transcript lines.
                Column {
                    width: parent.width
                    spacing: Metrics.space6

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "$ cmake --workflow --preset standalone"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightStrongMono
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "[1/4] Building phosphor-storybook (0 warnings)"
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "  PASS  prose"
                        textFormat: Text.PlainText
                        color: Theme.success
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "  PASS  stories-render-dark"
                        textFormat: Text.PlainText
                        color: Theme.success
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "  PASS  stories-render-light"
                        textFormat: Text.PlainText
                        color: Theme.success
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        elide: Text.ElideRight
                        text: "  PASS  stories-render-system"
                        textFormat: Text.PlainText
                        color: Theme.success
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }
                }

                // Separator and live command prompt with Phosphor focus cursor block.
                Rectangle {
                    width: parent.width
                    height: Metrics.lineWidth
                    color: Theme.line
                }

                Row {
                    width: parent.width
                    spacing: Metrics.space6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, Math.max(0, parent.width - 14))
                        elide: Text.ElideRight
                        text: "$ phosphor-storybook --story window-chrome-desktop-context"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 7
                        height: 15
                        radius: 2
                        color: Theme.focus
                        opacity: scene.activeWindow === 0 ? 1 : 0.35
                    }
                }
            }
        }

        // 2. Unfocused / Tabbed SSD document column window.
        Chrome.WindowFrame {
            x: parent.leftW + parent.gap
            y: 0
            width: parent.rightW
            height: parent.rightTopH
            mode: "floating"
            focused: scene.activeWindow === 1
            tabs: scene.docTabs
            currentTab: scene.docTabIndex
            overflowCount: 1
            onActivated: scene.activeWindow = 1
            onTabSelected: index => {
                scene.docTabIndex = index;
                scene.activeWindow = 1;
            }

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space16
                spacing: Metrics.space8

                Repeater {
                    model: scene._activeDocTab.lines

                    Row {
                        required property int index
                        required property string modelData

                        width: parent.width
                        spacing: Metrics.space12

                        Text {
                            width: 18
                            horizontalAlignment: Text.AlignRight
                            text: String(index + 1)
                            textFormat: Text.PlainText
                            color: Theme.tint(Theme.muted, 0.55)
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        Text {
                            width: Math.max(0, parent.width - 30)
                            elide: Text.ElideRight
                            text: modelData
                            textFormat: Text.PlainText
                            color: index === 0 ? Theme.accent : (scene.activeWindow === 1 ? Theme.text : Theme.muted)
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }

        // 3. CSD coexistence window matching corner radius, border and shadow language.
        Chrome.WindowFrame {
            x: parent.leftW + parent.gap
            y: parent.rightTopH + parent.gap
            width: parent.rightW
            height: Math.max(0, parent.height - parent.rightTopH - parent.gap)
            mode: "csd"
            focused: scene.activeWindow === 2
            onActivated: scene.activeWindow = 2

            Column {
                anchors.fill: parent

                // Client-drawn headerbar harmonized with Phosphor SSD proportions.
                Rectangle {
                    width: parent.width
                    height: Chrome.ChromeSpec.titleBarHeight(Metrics.compact) + Metrics.space4
                    topLeftRadius: Math.max(0, Chrome.ChromeSpec.floatingRadius - Metrics.lineWidth)
                    topRightRadius: topLeftRadius
                    color: Chrome.ChromeSpec.headerFill(scene.activeWindow === 2, Theme.material === "glass", false)

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: Metrics.lineWidth
                        color: Theme.line
                    }

                    Row {
                        id: csdButtons

                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Chrome.ChromeSpec.buttonGap

                        Chrome.WindowButton {
                            kind: "minimize"
                            focused: scene.activeWindow === 2
                        }
                        Chrome.WindowButton {
                            kind: "maximize"
                            focused: scene.activeWindow === 2
                        }
                        Chrome.WindowButton {
                            kind: "close"
                            focused: scene.activeWindow === 2
                        }
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space12
                        anchors.right: csdButtons.left
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space8
                        clip: true

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "globe"
                            size: Metrics.iconSmall
                            color: scene.activeWindow === 2 ? Theme.accent : Theme.muted
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(80, Math.min(220, parent.width - Metrics.iconSmall - Metrics.space8))
                            height: 24
                            radius: Metrics.radiusInner
                            color: Theme.field
                            border.width: Metrics.lineWidth
                            border.color: Theme.line

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: Metrics.space8
                                anchors.right: parent.right
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                elide: Text.ElideRight
                                text: "phosphor.works/chrome"
                                textFormat: Text.PlainText
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                        }
                    }
                }

                Column {
                    width: parent.width
                    padding: Metrics.space12
                    spacing: Metrics.space6

                    Text {
                        width: Math.max(0, parent.width - 2 * Metrics.space12)
                        elide: Text.ElideRight
                        text: "Client-side window shares corner radius, rim weight and button metrics."
                        color: scene.activeWindow === 2 ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightStrong
                    }

                    Text {
                        width: Math.max(0, parent.width - 2 * Metrics.space12)
                        elide: Text.ElideRight
                        text: "Click any window or tab to inspect focus hierarchy below the Lambent bar."
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }
    }

    // Bottom Lambent dock completing the unified shell frame.
    Dock {
        id: bottomDock

        anchors.bottom: parent.bottom
        anchors.bottomMargin: Metrics.space10
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(0, Math.min(parent.width - 2 * Metrics.screenInset, 520))
        model: scene.dockApps
        art: dockArt
        onActivated: index => {
            if (index >= 0 && index <= 2)
                scene.activeWindow = index;
        }
    }
}
