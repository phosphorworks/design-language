// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Complete Limn code editor window in the Phosphor design language.
// `mode` selects "editor", "previewSplit", "reader", "splitH", "splitGrid",
// "splitMaximized", "diffSide", "diffUnified" or "welcome".
WindowFrame {
    id: root

    property string mode: "editor"
    property bool sidebarVisible: true
    property string sidebarKind: "files"
    property bool showActivityRail: true
    property var tabs: LimnSamples.editorTabs
    property int currentTab: 0
    property bool tabBarVisible: true
    property bool statusBarVisible: true
    property bool zenMode: false
    property bool compactWindow: false
    property bool flushTabs: false
    property bool showPaneHeaders: false
    property bool promoteDrop: false
    property bool showMinimap: false
    property bool showBreadcrumb: true
    property bool showBottomDrawer: false
    property string bottomDrawerTab: "problems"
    property bool showFind: false
    property bool showReplace: false
    property string findQuery: "entry"
    property string replaceQuery: "glyphEntry"
    property bool findCase: true
    property bool findWord: false
    property bool findRegex: false
    property int findCount: 5
    property int findIndex: 2
    property bool showDiagnosticHover: false
    property bool readOnly: false
    property bool binaryNotice: false
    property string bannerKind: ""
    property string bannerText: ""
    property string bannerAction: ""
    property string dropZone: ""
    property int activePane: 0
    property string overlay: ""
    property string overlayQuery: ""
    property var lines: LimnSamples.cppLines
    property list<string> breadcrumbs: LimnSamples.cppBreadcrumbs
    property string filePath: "src/renderer.cpp"
    property string positionText: "Ln 18, Col 48"
    property string indentText: "Spaces: 4"
    property string language: "C++23"
    property string encoding: "UTF-8"
    property string eol: "LF"
    property string branch: "main"
    property int errorCount: 0
    property int warningCount: 0

    readonly property bool _showTabRow: tabBarVisible && !zenMode && !flushTabs && mode !== "welcome" && ((mode !== "splitH" && mode !== "splitGrid") || promoteDrop || showPaneHeaders)
    readonly property bool _showFlushTabs: flushTabs && !zenMode
    readonly property bool _showSidebar: sidebarVisible && !zenMode && !compactWindow && mode !== "welcome"
    readonly property bool _showStatusBar: statusBarVisible && !zenMode
    readonly property int _sidebarWidth: Metrics.sidebarWidth
    readonly property int _statusHeight: Metrics.controlHeight
    readonly property int _drawerHeight: showBottomDrawer ? 164 : 0
    readonly property real _promoteTabWidth: {
        const count = Math.max(1, root.tabs.length);
        const gap = Metrics.space2;
        return Math.max(110, Math.min(220, (tabRow.room - (count - 1) * gap) / count));
    }

    implicitWidth: 1200
    implicitHeight: 680
    icon: "limn"
    title: zenMode ? "Limn (Focus)" : "Limn"
    focused: true

    Component.onCompleted: {
        LimnSamples.ensureIcons();
        windowTabs.dropIndex = root.promoteDrop ? 2 : -1;
    }
    onPromoteDropChanged: windowTabs.dropIndex = promoteDrop ? 2 : -1

    // Window tab strip and quiet tool buttons below the title bar.
    WindowRow {
        id: tabRow

        visible: root._showTabRow
        width: parent.width
        addVisible: !root.compactWindow

        TabStrip {
            id: windowTabs

            addVisible: false
            model: root.tabs
            current: root.currentTab
        }

        tools: [
            IconButton {
                visible: !root.compactWindow
                iconName: "zones"
                text: "Toggle sidebar"
                color: root._showSidebar ? Theme.accent : hovered || down ? Theme.text : Theme.muted
            },
            IconButton {
                visible: !root.compactWindow
                iconName: root.mode === "previewSplit" || root.mode === "reader" ? "eye" : "splitRight"
                text: "Split or preview"
                color: root.mode === "previewSplit" || root.mode === "reader" ? Theme.accent : hovered || down ? Theme.text : Theme.muted
            },
            IconButton {
                iconName: "search"
                text: "Find"
                color: root.showFind ? Theme.accent : hovered || down ? Theme.text : Theme.muted
            },
            IconButton {
                iconName: "commands"
                text: "Commands"
                color: root.overlay === "commands" ? Theme.accent : hovered || down ? Theme.text : Theme.muted
            }
        ]
    }

    // Flush top-edge Fitts-friendly tab bar with zero top inset when window chrome is compact.
    Rectangle {
        id: flushTabBar

        visible: root._showFlushTabs
        width: parent.width
        height: visible ? Metrics.controlHeight + Metrics.space2 : 0
        color: Theme.sidebar

        Row {
            anchors.left: parent.left
            anchors.right: flushRightTools.left
            anchors.rightMargin: Metrics.space6
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            spacing: 0
            clip: true

            Repeater {
                model: root.tabs

                Item {
                    id: fTab

                    required property int index
                    required property var modelData
                    readonly property bool isCurrent: index === root.currentTab

                    width: Math.max(128, fTabRow.implicitWidth + 2 * Metrics.space12)
                    height: parent.height

                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.text ?? ""
                    Accessible.selected: isCurrent

                    Rectangle {
                        anchors.fill: parent
                        color: fTab.isCurrent ? Theme.card : "transparent"
                    }

                    // Active top-edge accent bar flush to y = 0 for Fitts targeting.
                    Rectangle {
                        visible: fTab.isCurrent
                        width: parent.width
                        height: Metrics.markerWidth
                        color: Theme.accent
                    }

                    Row {
                        id: fTabRow

                        anchors.centerIn: parent
                        spacing: Metrics.space6

                        Rectangle {
                            visible: (fTab.modelData.status ?? "") === "blocked"
                            anchors.verticalCenter: parent.verticalCenter
                            width: Metrics.space6
                            height: Metrics.space6
                            radius: width / 2
                            color: Theme.warning
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: fTab.modelData.text ?? ""
                            textFormat: Text.PlainText
                            color: fTab.isCurrent ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: fTab.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        width: Metrics.lineWidth
                        height: parent.height
                        color: Theme.line
                        opacity: 0.6
                    }
                }
            }
        }

        Row {
            id: flushRightTools

            anchors.right: parent.right
            anchors.rightMargin: Metrics.space6
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space2

            IconButton {
                iconName: "plus"
                text: "New tab"
            }

            IconButton {
                iconName: "detach"
                text: "Detach tab"
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.lineWidth
            color: Theme.line
        }
    }

    // Main workspace between tab bar and status bar.
    Item {
        id: workspaceArea

        anchors.left: parent.left
        anchors.right: parent.right
        y: tabRow.visible ? tabRow.height : flushTabBar.visible ? flushTabBar.height : 0
        height: Math.max(0, parent.height - y - (statusBar.visible ? statusBar.height : 0))

        Item {
            id: innerArea

            anchors.fill: parent
            anchors.margins: Metrics.space8

            // Sidebar on the left.
            LimnSidebar {
                id: sidebar

                visible: root._showSidebar
                width: visible ? root._sidebarWidth : 0
                height: parent.height
                kind: root.sidebarKind
                showRail: root.showActivityRail
            }

            // Right workspace area holding editor panes and optional bottom drawer.
            Item {
                id: stageArea

                x: sidebar.visible ? sidebar.width + Metrics.space8 : 0
                width: parent.width - x
                height: parent.height

                // Primary editor or preview content above the optional bottom drawer.
                Item {
                    id: editorStack

                    width: parent.width
                    height: Math.max(0, parent.height - (root.showBottomDrawer ? root._drawerHeight + Metrics.space8 : 0))

                    // Single code editor pane.
                    LimnCodePane {
                        anchors.fill: parent
                        visible: root.mode === "editor"
                        lines: root.lines
                        breadcrumbs: root.showBreadcrumb ? root.breadcrumbs : []
                        filePath: root.filePath
                        positionText: root.positionText
                        language: root.language
                        encoding: root.encoding
                        active: true
                        framed: false
                        compactText: root.compactWindow
                        showMinimap: root.showMinimap && !root.compactWindow
                        zenMode: root.zenMode
                        readOnly: root.readOnly
                        binaryNotice: root.binaryNotice
                        showFind: root.showFind
                        showReplace: root.showReplace
                        findQuery: root.findQuery
                        replaceQuery: root.replaceQuery
                        findCase: root.findCase
                        findWord: root.findWord
                        findRegex: root.findRegex
                        findCount: root.findCount
                        findIndex: root.findIndex
                        showDiagnosticHover: root.showDiagnosticHover
                        bannerKind: root.bannerKind
                        bannerText: root.bannerText
                        bannerAction: root.bannerAction
                        dropZone: root.dropZone
                    }

                    // Side-by-side Markdown source and live rendered preview.
                    Row {
                        anchors.fill: parent
                        visible: root.mode === "previewSplit"
                        spacing: Metrics.space8

                        LimnCodePane {
                            width: Math.floor((parent.width - Metrics.space8) / 2)
                            height: parent.height
                            lines: LimnSamples.markdownLines
                            breadcrumbs: LimnSamples.mdBreadcrumbs
                            filePath: "docs/architecture.md"
                            positionText: "Ln 15, Col 24"
                            language: "Markdown"
                            encoding: "UTF-8"
                            active: true
                            framed: true
                            compactText: true
                            showPaneFoot: true
                        }

                        LimnPreviewPane {
                            width: parent.width - Math.floor((parent.width - Metrics.space8) / 2) - Metrics.space8
                            height: parent.height
                            readerMode: false
                            previewMode: "split"
                            active: false
                            framed: true
                        }
                    }

                    // Full-width Markdown and Mermaid render view.
                    LimnPreviewPane {
                        anchors.fill: parent
                        visible: root.mode === "reader"
                        readerMode: true
                        previewMode: "render"
                        active: true
                        framed: false
                        compactLayout: root.compactWindow
                        showModeBar: !root.zenMode
                    }

                    // Two-pane horizontal split with pane headers or per-pane tab strips.
                    Row {
                        anchors.fill: parent
                        visible: root.mode === "splitH"
                        spacing: Metrics.space8

                        LimnCodePane {
                            width: Math.floor((parent.width - Metrics.space8) / 2)
                            height: parent.height
                            paneTabs: root.showPaneHeaders ? [] : LimnSamples.splitLeftTabs
                            paneCurrentTab: 0
                            showPaneHeader: root.showPaneHeaders
                            paneModified: true
                            draggingOut: root.promoteDrop
                            showDetachHint: root.promoteDrop
                            breadcrumbs: LimnSamples.cppBreadcrumbs
                            lines: LimnSamples.cppLines
                            filePath: "src/renderer.cpp"
                            positionText: "Ln 18, Col 48"
                            language: "C++23"
                            active: root.activePane === 0
                            framed: true
                            compactText: true
                            showPaneFoot: true
                            dropZone: root.dropZone
                        }

                        LimnCodePane {
                            width: parent.width - Math.floor((parent.width - Metrics.space8) / 2) - Metrics.space8
                            height: parent.height
                            paneTabs: root.showPaneHeaders ? [] : LimnSamples.splitRightTabs
                            paneCurrentTab: 0
                            showPaneHeader: root.showPaneHeaders
                            breadcrumbs: LimnSamples.headerBreadcrumbs
                            lines: LimnSamples.cppHeaderLines
                            filePath: "include/glyph_atlas.h"
                            positionText: "Ln 23, Col 1"
                            language: "C++23"
                            active: root.activePane === 1
                            framed: true
                            compactText: true
                            showPaneFoot: true
                        }
                    }

                    // Three-pane grid split (left editor + right top/bottom vertical split).
                    Item {
                        anchors.fill: parent
                        visible: root.mode === "splitGrid"

                        readonly property int leftWidth: Math.floor((width - Metrics.space8) * 0.54)
                        readonly property int topHeight: Math.floor((height - Metrics.space8) * 0.54)

                        LimnCodePane {
                            width: parent.leftWidth
                            height: parent.height
                            paneTabs: root.showPaneHeaders ? [] : LimnSamples.splitLeftTabs
                            paneCurrentTab: 0
                            showPaneHeader: root.showPaneHeaders
                            paneModified: true
                            breadcrumbs: LimnSamples.cppBreadcrumbs
                            lines: LimnSamples.cppLines
                            filePath: "src/renderer.cpp"
                            positionText: "Ln 18, Col 48"
                            language: "C++23"
                            active: root.activePane === 0
                            framed: true
                            compactText: true
                            showPaneFoot: true
                        }

                        LimnCodePane {
                            x: parent.leftWidth + Metrics.space8
                            width: parent.width - x
                            height: parent.topHeight
                            paneTabs: root.showPaneHeaders ? [] : LimnSamples.splitRightTabs
                            paneCurrentTab: 0
                            showPaneHeader: root.showPaneHeaders
                            breadcrumbs: LimnSamples.headerBreadcrumbs
                            lines: LimnSamples.cppHeaderLines
                            filePath: "include/glyph_atlas.h"
                            positionText: "Ln 23, Col 1"
                            language: "C++23"
                            active: root.activePane === 1
                            framed: true
                            compactText: true
                            showPaneFoot: true
                        }

                        LimnCodePane {
                            x: parent.leftWidth + Metrics.space8
                            y: parent.topHeight + Metrics.space8
                            width: parent.width - x
                            height: parent.height - y
                            paneTabs: root.showPaneHeaders ? [] : LimnSamples.splitBottomTabs
                            paneCurrentTab: 0
                            showPaneHeader: root.showPaneHeaders
                            paneModified: true
                            breadcrumbs: LimnSamples.qmlBreadcrumbs
                            lines: LimnSamples.qmlLines
                            filePath: "qml/Theme.qml"
                            positionText: "Ln 7, Col 22"
                            language: "QML"
                            active: root.activePane === 2
                            framed: true
                            compactText: true
                            showPaneFoot: true
                        }
                    }

                    // Single pane maximized in place while keeping its 3-pane split tree intact.
                    LimnCodePane {
                        anchors.fill: parent
                        visible: root.mode === "splitMaximized"
                        showPaneHeader: true
                        paneModified: true
                        paneMaximized: true
                        splitTotal: 3
                        lines: LimnSamples.cppLines
                        filePath: "src/renderer.cpp"
                        positionText: "Ln 18, Col 48"
                        language: "C++23"
                        active: true
                        framed: true
                        showMinimap: true
                    }

                    // Git diff pane (side-by-side or unified).
                    LimnDiffPane {
                        anchors.fill: parent
                        visible: root.mode === "diffSide" || root.mode === "diffUnified"
                        mode: root.mode === "diffUnified" ? "unified" : "sideBySide"
                        filePath: root.filePath
                    }

                    // Empty and welcome workspace with recent projects.
                    Rectangle {
                        anchors.fill: parent
                        visible: root.mode === "welcome"
                        radius: Metrics.radiusCard
                        color: Theme.card
                        border.width: Metrics.lineWidth
                        border.color: Theme.line

                        Column {
                            anchors.centerIn: parent
                            width: Math.min(parent.width - 2 * Metrics.space24, 520)
                            spacing: Metrics.space20

                            // Centered brand header and quick actions.
                            Column {
                                width: parent.width
                                spacing: Metrics.space10

                                Icon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    name: "limn"
                                    size: Metrics.space32 + Metrics.space8
                                    color: Theme.accent
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "Limn"
                                    textFormat: Text.PlainText
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textTitle
                                    font.weight: Metrics.weightStrong
                                }

                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    spacing: Metrics.gap

                                    PushButton {
                                        text: "Open folder"
                                        highlighted: true
                                    }

                                    PushButton {
                                        text: "New file"
                                    }

                                    PushButton {
                                        text: "Quick open"
                                        flat: true
                                    }
                                }
                            }

                            // Recent projects card.
                            Rectangle {
                                width: parent.width
                                height: recentCol.implicitHeight + 2 * Metrics.space12
                                radius: Metrics.radiusCard
                                color: Theme.surface
                                border.width: Metrics.lineWidth
                                border.color: Theme.line

                                Column {
                                    id: recentCol

                                    x: Metrics.space12
                                    y: Metrics.space12
                                    width: parent.width - 2 * Metrics.space12
                                    spacing: Metrics.space6

                                    Text {
                                        text: "Recent workspaces"
                                        textFormat: Text.PlainText
                                        color: Theme.muted
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightStrong
                                    }

                                    Repeater {
                                        model: LimnSamples.recentProjects

                                        Rectangle {
                                            id: projRow

                                            required property int index
                                            required property var modelData

                                            width: parent.width
                                            height: Metrics.listRowHeight
                                            radius: Metrics.radiusControl
                                            color: index === 0 ? Theme.selected : "transparent"

                                            Row {
                                                anchors.left: parent.left
                                                anchors.leftMargin: Metrics.space10
                                                anchors.right: projMeta.left
                                                anchors.rightMargin: Metrics.space8
                                                anchors.verticalCenter: parent.verticalCenter
                                                spacing: Metrics.space10

                                                Icon {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    name: "folder"
                                                    size: Metrics.iconSmall
                                                    color: projRow.index === 0 ? Theme.accent : Theme.muted
                                                }

                                                Column {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: Math.max(0, parent.width - Metrics.iconSmall - Metrics.space10)
                                                    spacing: Metrics.space2

                                                    Text {
                                                        width: parent.width
                                                        text: projRow.modelData.name
                                                        textFormat: Text.PlainText
                                                        elide: Text.ElideRight
                                                        color: Theme.text
                                                        font.family: Metrics.fontUi
                                                        font.pixelSize: Metrics.textBody
                                                        font.weight: Metrics.weightStrong
                                                    }

                                                    Text {
                                                        width: parent.width
                                                        text: projRow.modelData.path
                                                        textFormat: Text.PlainText
                                                        elide: Text.ElideMiddle
                                                        color: Theme.muted
                                                        font.family: Metrics.fontMono
                                                        font.pixelSize: Metrics.textCaption
                                                        font.weight: Metrics.weightBody
                                                    }
                                                }
                                            }

                                            Row {
                                                id: projMeta

                                                anchors.right: parent.right
                                                anchors.rightMargin: Metrics.space10
                                                anchors.verticalCenter: parent.verticalCenter
                                                spacing: Metrics.space8

                                                Chip {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: projRow.modelData.branch
                                                }

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: projRow.modelData.when
                                                    textFormat: Text.PlainText
                                                    color: Theme.muted
                                                    font.family: Metrics.fontUi
                                                    font.pixelSize: Metrics.textCaption
                                                    font.weight: Metrics.weightBody
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Shortcut hints row.
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                spacing: Metrics.space16

                                Repeater {
                                    model: [
                                        {
                                            "keys": ["Ctrl", "P"],
                                            "label": "Quick open"
                                        },
                                        {
                                            "keys": ["Ctrl", "Shift", "P"],
                                            "label": "Commands"
                                        },
                                        {
                                            "keys": ["Ctrl", "Shift", "F"],
                                            "label": "Search"
                                        }
                                    ]

                                    Row {
                                        required property var modelData

                                        spacing: Metrics.space4

                                        Repeater {
                                            model: parent.modelData.keys

                                            Keycap {
                                                required property string modelData

                                                anchors.verticalCenter: parent.verticalCenter
                                                text: modelData
                                            }
                                        }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            leftPadding: Metrics.space2
                                            text: parent.modelData.label
                                            textFormat: Text.PlainText
                                            color: Theme.muted
                                            font.family: Metrics.fontUi
                                            font.pixelSize: Metrics.textCaption
                                            font.weight: Metrics.weightBody
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Optional bottom Problems, Output or Terminal drawer.
                LimnBottomDrawer {
                    visible: root.showBottomDrawer
                    y: editorStack.height + Metrics.space8
                    width: parent.width
                    height: root._drawerHeight
                    activeTab: root.bottomDrawerTab
                }
            }
        }
    }

    // Window status bar at the bottom.
    Rectangle {
        id: statusBar

        visible: root._showStatusBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: visible ? root._statusHeight : 0
        color: Theme.sidebar

        Rectangle {
            width: parent.width
            height: Metrics.lineWidth
            color: Theme.line
        }

        // Left status: Git branch, diagnostics and read-only badge.
        Row {
            anchors.left: parent.left
            anchors.leftMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space12

            Row {
                visible: root.mode !== "welcome"
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space4

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "swap"
                    size: Metrics.space12
                    color: Theme.accent
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.branch
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightStrongMono
                }
            }

            Text {
                visible: root.mode === "welcome"
                anchors.verticalCenter: parent.verticalCenter
                text: "No folder open"
                textFormat: Text.PlainText
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }

            Row {
                visible: root.errorCount > 0 || root.warningCount > 0
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space8

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space4

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "error"
                        size: Metrics.space12
                        color: root.errorCount > 0 ? Theme.danger : Theme.muted
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(root.errorCount)
                        textFormat: Text.PlainText
                        color: root.errorCount > 0 ? Theme.danger : Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }
                }

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space4

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "warning"
                        size: Metrics.space12
                        color: root.warningCount > 0 ? Theme.warning : Theme.muted
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(root.warningCount)
                        textFormat: Text.PlainText
                        color: root.warningCount > 0 ? Theme.warning : Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }
                }
            }

            Row {
                visible: root.readOnly
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space4

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "lock"
                    size: Metrics.space12
                    color: Theme.warning
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Read only"
                    textFormat: Text.PlainText
                    color: Theme.warning
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightStrong
                }
            }
        }

        // Right status: cursor position, indent, encoding, line ending and language.
        Row {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space12

            Text {
                visible: root.mode !== "welcome"
                anchors.verticalCenter: parent.verticalCenter
                text: root.positionText
                textFormat: Text.PlainText
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }

            Text {
                visible: !root.compactWindow && root.mode !== "welcome"
                anchors.verticalCenter: parent.verticalCenter
                text: root.indentText
                textFormat: Text.PlainText
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }

            Rectangle {
                visible: !root.compactWindow && root.mode !== "welcome"
                anchors.verticalCenter: parent.verticalCenter
                width: encMetaRow.implicitWidth + Metrics.space10
                height: Metrics.space20
                radius: Metrics.radiusInner
                color: root.overlay === "encodingPicker" ? Theme.selected : "transparent"

                Row {
                    id: encMetaRow

                    anchors.centerIn: parent
                    spacing: Metrics.space8

                    Text {
                        text: root.encoding
                        textFormat: Text.PlainText
                        color: root.overlay === "encodingPicker" ? Theme.text : Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: root.overlay === "encodingPicker" ? Metrics.weightStrongMono : Metrics.weightBody
                    }

                    Text {
                        text: root.eol
                        textFormat: Text.PlainText
                        color: root.overlay === "encodingPicker" ? Theme.text : Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: root.overlay === "encodingPicker" ? Metrics.weightStrongMono : Metrics.weightBody
                    }
                }
            }

            Text {
                visible: root.mode !== "welcome"
                anchors.verticalCenter: parent.verticalCenter
                text: root.language
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }
        }
    }

    // Overlays above the entire window body.
    LimnOverlays {
        anchors.fill: parent
        overlay: root.overlay
        query: root.overlayQuery
    }

    // Floating promote-to-tab ghost pill aligned with the tab strip drop line.
    Rectangle {
        visible: root.promoteDrop && tabRow.visible
        x: Math.max(Metrics.space12, Math.min(Metrics.space8 + 2 * (root._promoteTabWidth + Metrics.space2) + Metrics.space4, root.width - width - Metrics.space12))
        y: tabRow.y + (tabRow.height - height) / 2
        width: ghostRow.implicitWidth + 2 * Metrics.space10
        height: Metrics.controlHeight
        radius: Metrics.radiusControl
        color: Theme.card
        border.width: Metrics.focusWidth
        border.color: Theme.target

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Theme.tint(Theme.target, 0.16)
        }

        Row {
            id: ghostRow

            anchors.centerIn: parent
            spacing: Metrics.space6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "tabs"
                size: Metrics.space12
                color: Theme.target
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Promote renderer.cpp"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }
        }
    }
}
