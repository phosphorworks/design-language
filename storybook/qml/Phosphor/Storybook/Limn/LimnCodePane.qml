// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import Phosphor.Design

// Monospace code pane for Limn. It draws optional pane tabs, breadcrumbs, inline notices,
// Git and diagnostic gutters, squiggle underlines and hover quick fixes. It also holds
// find and replace, a right minimap and a drop target preview.
Rectangle {
    id: root

    property var lines: LimnSamples.cppLines
    property list<string> breadcrumbs: []
    property var paneTabs: []
    property int paneCurrentTab: 0
    property bool showPaneHeader: false
    property bool paneModified: false
    property bool paneMaximized: false
    property int splitTotal: 1
    property bool draggingOut: false
    property bool showDetachHint: false
    property string filePath: "src/renderer.cpp"
    property string positionText: "Ln 18, Col 48"
    property string language: "C++23"
    property string encoding: "UTF-8"
    property bool active: true
    property bool framed: false
    property bool compactText: false
    property bool showPaneFoot: false
    property bool showMinimap: false
    property bool zenMode: false
    property bool readOnly: false
    property bool binaryNotice: false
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
    property string bannerKind: ""
    property string bannerText: ""
    property string bannerAction: ""
    property string dropZone: ""

    readonly property int _rowHeight: Metrics.compact || compactText ? Metrics.lineLabel + Metrics.space2 : Metrics.lineBody + Metrics.space2
    readonly property int _fontSize: Metrics.compact || compactText ? Metrics.textLabel : Metrics.textBody
    readonly property bool _hasDiagColumn: lines.some(line => (line.diag ?? "") !== "")
    readonly property int _gutterWidth: _hasDiagColumn ? 62 : 48
    readonly property int _minimapWidth: showMinimap && width >= 460 ? 74 : 0
    readonly property int _footHeight: Metrics.controlHeight
    readonly property int _topInset: zenMode ? Metrics.space24 : Metrics.space10

    radius: Metrics.radiusCard
    color: Theme.card
    border.width: framed && active ? Metrics.focusWidth : Metrics.lineWidth
    border.color: framed && active ? Theme.accent : Theme.line
    clip: true

    // Optional per-pane tab strip for multi-pane split layouts.
    Rectangle {
        id: paneTabRow

        visible: root.paneTabs.length > 0
        width: parent.width
        height: visible ? Math.max(Metrics.targetMin, Metrics.controlHeight) + Metrics.space6 : 0
        color: Theme.sidebar

        TabStrip {
            x: Metrics.space6
            width: parent.width - 2 * Metrics.space6
            anchors.verticalCenter: parent.verticalCenter
            active: root.active
            addVisible: false
            model: root.paneTabs
            current: root.paneCurrentTab
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.lineWidth
            color: Theme.line
        }
    }

    // Optional compact pane header bar with split, maximize, promote, detach and close actions.
    Rectangle {
        id: paneHeaderRow

        visible: root.showPaneHeader && !root.zenMode
        y: paneTabRow.height
        width: parent.width
        height: visible ? Metrics.controlHeight + Metrics.space4 : 0
        color: root.active ? Theme.surface : Theme.sidebar

        Rectangle {
            visible: root.active
            width: Metrics.markerWidth
            height: parent.height - Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            radius: width / 2
            color: Theme.accent
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: Metrics.space10
            anchors.right: paneHeaderActions.left
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space6

            Icon {
                id: paneFileIcon

                anchors.verticalCenter: parent.verticalCenter
                name: "code"
                size: Metrics.space12
                color: root.active ? Theme.accent : Theme.muted
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Math.max(Metrics.space48, parent.width - paneFileIcon.width - (paneModDot.visible ? paneModDot.width + Metrics.space6 : 0) - (paneMaxChip.visible ? paneMaxChip.width + Metrics.space6 : 0) - Metrics.space6))
                text: root.filePath
                textFormat: Text.PlainText
                elide: Text.ElideMiddle
                color: root.active ? Theme.text : Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: root.active ? Metrics.weightStrong : Metrics.weightBody
            }

            Rectangle {
                id: paneModDot

                visible: root.paneModified
                anchors.verticalCenter: parent.verticalCenter
                width: Metrics.space6
                height: Metrics.space6
                radius: width / 2
                color: Theme.warning
            }

            Chip {
                id: paneMaxChip

                visible: root.paneMaximized && root.splitTotal > 1
                anchors.verticalCenter: parent.verticalCenter
                text: "Maximized · " + root.splitTotal + " panes"
                tone: "accent"
            }
        }

        Row {
            id: paneHeaderActions

            anchors.right: parent.right
            anchors.rightMargin: Metrics.space6
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space2

            IconButton {
                iconName: "tiling"
                iconSize: Metrics.space12
                text: "Split auto"
            }

            IconButton {
                iconName: "zoomPane"
                iconSize: Metrics.space12
                text: root.paneMaximized ? "Restore split" : "Maximize pane"
                color: root.paneMaximized ? Theme.accent : hovered || down ? Theme.text : Theme.muted
            }

            IconButton {
                iconName: "tabs"
                iconSize: Metrics.space12
                text: "Promote to tab"
            }

            IconButton {
                iconName: "detach"
                iconSize: Metrics.space12
                text: "Detach to window"
            }

            IconButton {
                iconName: "close"
                iconSize: Metrics.space12
                text: "Close pane"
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

    // Optional file and symbol breadcrumb strip below tabs.
    Item {
        id: breadcrumbRow

        visible: root.breadcrumbs.length > 0 && !root.zenMode && !root.showPaneHeader
        y: paneTabRow.height + paneHeaderRow.height
        width: parent.width
        height: visible ? Metrics.controlHeight : 0

        Row {
            anchors.left: parent.left
            anchors.leftMargin: Metrics.space12
            anchors.right: readOnlyBadge.visible ? readOnlyBadge.left : parent.right
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space4

            Repeater {
                model: root.breadcrumbs

                Row {
                    id: crumbItem

                    required property int index
                    required property string modelData
                    readonly property bool isLast: index === root.breadcrumbs.length - 1

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space4

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: crumbItem.index > 0
                        name: "chevronRight"
                        size: Metrics.space12
                        color: Theme.muted
                    }

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: crumbItem.index === 0 || crumbItem.isLast
                        name: crumbItem.index === 0 ? "folder" : "code"
                        size: Metrics.space12
                        color: crumbItem.isLast ? Theme.accent : Theme.muted
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: crumbItem.modelData
                        textFormat: Text.PlainText
                        color: crumbItem.isLast ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: crumbItem.isLast ? Metrics.weightStrong : Metrics.weightBody
                    }
                }
            }
        }

        Chip {
            id: readOnlyBadge

            visible: root.readOnly
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            iconName: "lock"
            text: "Read only"
            tone: "warning"
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.lineWidth
            color: Theme.line
            opacity: 0.6
        }
    }

    // Optional inline notice banner for reload prompts or read-only warnings.
    Item {
        id: bannerArea

        visible: root.bannerText !== ""
        y: paneTabRow.height + paneHeaderRow.height + breadcrumbRow.height
        width: parent.width
        height: visible ? bannerMsg.implicitHeight + 2 * Metrics.space8 : 0

        InlineMessage {
            id: bannerMsg

            x: Metrics.space10
            y: Metrics.space8
            width: parent.width - 2 * Metrics.space10
            kind: root.bannerKind !== "" ? root.bannerKind : "info"
            text: root.bannerText
            dismissable: true

            PushButton {
                visible: root.bannerAction !== ""
                highlighted: true
                text: root.bannerAction
            }
        }
    }

    // Main code or binary notice canvas.
    Item {
        id: codeArea

        anchors.left: parent.left
        anchors.right: parent.right
        y: paneTabRow.height + paneHeaderRow.height + breadcrumbRow.height + bannerArea.height
        height: Math.max(0, parent.height - y - (foot.visible ? foot.height : 0))
        clip: true

        // Binary file empty-state notice.
        EmptyState {
            visible: root.binaryNotice
            anchors.centerIn: parent
            width: Math.min(parent.width - 2 * Metrics.space24, 380)
            iconName: "package"
            text: "Binary file"

            PushButton {
                text: "Open as hex"
                highlighted: true
            }
        }

        // Line numbers, Git gutter bars, diagnostic marks and syntax-colored tokens.
        Item {
            id: editorBody

            visible: !root.binaryNotice
            x: root.zenMode ? Math.round((parent.width - width) / 2) : 0
            y: 0
            width: root.zenMode ? Math.min(parent.width - 2 * Metrics.space24, Metrics.readingWidth + 120) : parent.width - root._minimapWidth
            height: parent.height
            clip: true

            Column {
                id: codeColumn

                x: 0
                y: root._topInset
                width: parent.width

                Repeater {
                    model: root.lines

                    Item {
                        id: lineItem

                        required property var modelData
                        required property int index

                        readonly property bool isActive: modelData.active === true
                        readonly property string gitMark: modelData.git ?? ""
                        readonly property string diagKind: modelData.diag ?? ""

                        width: codeColumn.width
                        height: root._rowHeight

                        // Active line band or subtle error band.
                        Rectangle {
                            anchors.fill: parent
                            visible: lineItem.isActive || lineItem.diagKind === "error"
                            color: lineItem.diagKind === "error" ? Theme.tint(Theme.danger, 0.1) : Theme.tint(Theme.accent, 0.08)
                        }

                        // Diagnostic gutter icon.
                        Icon {
                            visible: lineItem.diagKind !== ""
                            x: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            name: lineItem.diagKind === "error" ? "error" : lineItem.diagKind === "warning" ? "warning" : "info"
                            size: Metrics.space12
                            color: lineItem.diagKind === "error" ? Theme.danger : lineItem.diagKind === "warning" ? Theme.warning : Theme.accent
                        }

                        // Line number.
                        Text {
                            x: root._hasDiagColumn ? Metrics.space20 : Metrics.space8
                            width: root._gutterWidth - x - Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            text: lineItem.modelData.number ?? (lineItem.index + 1)
                            textFormat: Text.PlainText
                            color: lineItem.diagKind === "error" ? Theme.danger : lineItem.isActive ? Theme.text : Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: lineItem.isActive ? Metrics.weightStrongMono : Metrics.weightBody
                        }

                        // Git gutter marker bar between line numbers and code.
                        Rectangle {
                            visible: lineItem.gitMark !== "" && lineItem.gitMark !== "deleted"
                            x: root._gutterWidth - Metrics.space4
                            anchors.verticalCenter: parent.verticalCenter
                            width: Metrics.markerWidth
                            height: parent.height - Metrics.space2
                            radius: width / 2
                            color: lineItem.gitMark === "added" ? Theme.success : Theme.accent
                        }

                        // Git deleted-lines triangle tick.
                        Rectangle {
                            visible: lineItem.gitMark === "deleted"
                            x: root._gutterWidth - Metrics.space4
                            anchors.bottom: parent.bottom
                            width: Metrics.space6
                            height: Metrics.space2
                            radius: 1
                            color: Theme.danger
                        }

                        // Syntax-colored token row.
                        Row {
                            x: root._gutterWidth + Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 0

                            Repeater {
                                model: lineItem.modelData.tokens ?? []

                                Item {
                                    id: tokenItem

                                    required property var modelData

                                    readonly property string role: modelData[0] ?? "text"
                                    readonly property string textValue: modelData[1] ?? ""
                                    readonly property string mark: modelData[2] ?? ""
                                    readonly property bool strong: (modelData[3] ?? "") === "strong"
                                    readonly property bool isSquiggle: mark === "errorSquiggle" || mark === "warningSquiggle" || mark === "infoSquiggle"

                                    anchors.verticalCenter: parent.verticalCenter
                                    width: tokenItem.mark === "caret" && tokenItem.textValue === "" ? Metrics.focusWidth : tokenText.implicitWidth
                                    height: lineItem.height

                                    // Selection or Find match backdrop.
                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        height: tokenText.implicitHeight + Metrics.space2
                                        visible: tokenItem.mark === "selected" || tokenItem.mark === "match" || tokenItem.mark === "currentMatch"
                                        radius: tokenItem.mark === "selected" ? Metrics.space2 : Metrics.radiusInner * 0.5
                                        color: tokenItem.mark === "currentMatch" ? Theme.tint(Theme.accent, 0.34) : tokenItem.mark === "match" ? Theme.tint(Theme.warning, 0.24) : Theme.selected
                                        border.width: tokenItem.mark === "currentMatch" || tokenItem.mark === "match" ? Metrics.lineWidth : 0
                                        border.color: tokenItem.mark === "currentMatch" ? Theme.focus : Theme.tint(Theme.warning, 0.6)
                                    }

                                    Text {
                                        id: tokenText

                                        anchors.verticalCenter: parent.verticalCenter
                                        text: tokenItem.textValue
                                        textFormat: Text.PlainText
                                        color: LimnSamples.tokenColor(tokenItem.role)
                                        font.family: Metrics.fontMono
                                        font.pixelSize: root._fontSize
                                        font.weight: tokenItem.strong ? Metrics.weightStrongMono : Metrics.weightBody
                                    }

                                    // Zig-zag diagnostic squiggle underline.
                                    Shape {
                                        visible: tokenItem.isSquiggle && parent.width >= Metrics.space6
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 1
                                        height: Metrics.space4
                                        preferredRendererType: Shape.CurveRenderer

                                        ShapePath {
                                            strokeColor: tokenItem.mark === "errorSquiggle" ? Theme.danger : tokenItem.mark === "warningSquiggle" ? Theme.warning : Theme.accent
                                            strokeWidth: 1.4
                                            fillColor: "transparent"

                                            PathSvg {
                                                path: {
                                                    const w = Math.max(6, Math.round(tokenItem.width));
                                                    let d = "M0 3";
                                                    for (let x = 0; x < w; x += 4)
                                                        d += " L" + Math.min(w, x + 2) + " 1 L" + Math.min(w, x + 4) + " 3";
                                                    return d;
                                                }
                                            }
                                        }
                                    }

                                    // Focus caret at the right edge of the marked token.
                                    Rectangle {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: tokenItem.mark === "caret" && root.active
                                        width: Metrics.focusWidth
                                        height: lineItem.height - Metrics.space4
                                        radius: width / 2
                                        color: Theme.focus
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Inline diagnostic hover card anchored below line 16.
            Surface {
                readonly property real _hoverW: Math.min(430, Math.max(240, parent.width - 2 * Metrics.space12))

                visible: root.showDiagnosticHover && !root.binaryNotice
                x: Math.max(Metrics.space12, Math.min(root._gutterWidth + 132, parent.width - _hoverW - Metrics.space12))
                y: root._topInset + 8 * root._rowHeight + Metrics.space4
                width: _hoverW
                height: diagCardCol.implicitHeight + 2 * Metrics.space10
                color: Theme.surface
                radius: Metrics.radiusCard
                padding: Metrics.space10

                Column {
                    id: diagCardCol

                    width: parent.width
                    spacing: Metrics.space8

                    Row {
                        width: parent.width
                        spacing: Metrics.space8

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "error"
                            size: Metrics.iconSmall
                            color: Theme.danger
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - Metrics.iconSmall - diagCodeChip.width - 2 * Metrics.space8
                            text: "No matching member function for call to lookup"
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightStrong
                        }

                        Chip {
                            id: diagCodeChip

                            anchors.verticalCenter: parent.verticalCenter
                            text: "clang"
                            tone: "danger"
                        }
                    }

                    Text {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: "Candidate function expects QChar codepoint, not char32_t."
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                        lineHeight: Metrics.lineCaption
                        lineHeightMode: Text.FixedHeight
                    }

                    Row {
                        spacing: Metrics.gap

                        PushButton {
                            text: "Cast to QChar"
                            highlighted: true
                        }

                        PushButton {
                            text: "View problem"
                            flat: true
                        }
                    }
                }
            }
        }

        // Subtle right-hand code minimap strip.
        Rectangle {
            visible: root._minimapWidth > 0 && !root.binaryNotice
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: root._minimapWidth
            color: Theme.sidebar

            Rectangle {
                width: Metrics.lineWidth
                height: parent.height
                color: Theme.line
                opacity: 0.6
            }

            // Visible viewport indicator band.
            Rectangle {
                x: Metrics.lineWidth
                y: Metrics.space8
                width: parent.width - Metrics.lineWidth
                height: Math.min(parent.height - Metrics.space16, 130)
                color: Theme.tint(Theme.accent, 0.08)
            }

            Column {
                x: Metrics.space8
                y: Metrics.space12
                width: parent.width - 2 * Metrics.space8
                spacing: Metrics.space2

                Repeater {
                    model: root.lines

                    Row {
                        id: miniLine

                        required property var modelData

                        height: Metrics.space2
                        spacing: Metrics.space2

                        Repeater {
                            model: miniLine.modelData.tokens ?? []

                            Rectangle {
                                required property var modelData

                                width: Math.min(26, Math.max(Metrics.space2, Math.round((modelData[1] ?? "").length * 1.1)))
                                height: Metrics.space2
                                radius: height / 2
                                color: LimnSamples.tokenColor(modelData[0] ?? "text")
                                opacity: (modelData[0] ?? "text") === "comment" ? 0.35 : 0.6
                            }
                        }
                    }
                }
            }
        }

        // Inline Find and optional Replace floating card at the top right.
        Rectangle {
            id: findCard

            visible: root.showFind && !root.binaryNotice
            anchors.right: parent.right
            anchors.rightMargin: root._minimapWidth + Metrics.space12
            y: Metrics.space12
            width: Math.min(488, parent.width - root._minimapWidth - 2 * Metrics.space12)
            height: findCol.implicitHeight + 2 * Metrics.space6
            radius: Metrics.radiusCard
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Column {
                id: findCol

                x: Metrics.space6
                y: Metrics.space6
                width: parent.width - 2 * Metrics.space6
                spacing: Metrics.space6

                // Find row with case, whole-word and regex toggles.
                Item {
                    width: parent.width
                    height: Metrics.fieldHeight

                    SearchField {
                        id: findInput

                        anchors.left: parent.left
                        anchors.right: findTools.left
                        anchors.rightMargin: Metrics.space6
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.findQuery
                        placeholderText: "Find"
                    }

                    Row {
                        id: findTools

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space2

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            rightPadding: Metrics.space4
                            text: root.findCount > 0 ? root.findIndex + " of " + root.findCount : "0"
                            textFormat: Text.PlainText
                            color: root.findCount > 0 ? Theme.muted : Theme.danger
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        // Match case, whole word and regex toggle pills.
                        Repeater {
                            model: [
                                {
                                    "label": "Aa",
                                    "name": "Match case",
                                    "on": root.findCase
                                },
                                {
                                    "label": "ab",
                                    "name": "Match whole word",
                                    "on": root.findWord
                                },
                                {
                                    "label": ".*",
                                    "name": "Regular expression",
                                    "on": root.findRegex
                                }
                            ]

                            Rectangle {
                                required property var modelData

                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(Metrics.targetMin, Metrics.controlHeight)
                                height: Math.max(Metrics.targetMin, Metrics.controlHeight)
                                radius: Metrics.radiusInner
                                color: modelData.on ? Theme.selected : "transparent"

                                Accessible.role: Accessible.CheckBox
                                Accessible.name: modelData.name
                                Accessible.checkable: true
                                Accessible.checked: modelData.on

                                Text {
                                    anchors.centerIn: parent
                                    text: parent.modelData.label
                                    textFormat: Text.PlainText
                                    color: parent.modelData.on ? Theme.text : Theme.muted
                                    font.family: Metrics.fontMono
                                    font.pixelSize: Metrics.textCaption
                                    font.weight: Metrics.weightStrongMono
                                }
                            }
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "chevronLeft"
                            text: "Previous match"
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "chevronRight"
                            text: "Next match"
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Close"
                        }
                    }
                }

                // Replace row.
                Item {
                    visible: root.showReplace
                    width: parent.width
                    height: Metrics.fieldHeight

                    InputField {
                        anchors.left: parent.left
                        anchors.right: replaceActions.left
                        anchors.rightMargin: Metrics.space6
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.replaceQuery
                        placeholderText: "Replace"
                        Accessible.name: "Replace text"
                    }

                    Row {
                        id: replaceActions

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space4

                        PushButton {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Replace"
                        }

                        PushButton {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "All"
                            highlighted: true
                        }
                    }
                }
            }
        }

        // Split drop target preview overlay in Theme.target.
        Rectangle {
            visible: root.dropZone !== ""
            x: root.dropZone === "right" ? Math.round(parent.width * 0.5) : Metrics.space8
            y: root.dropZone === "bottom" ? Math.round(parent.height * 0.5) : Metrics.space8
            width: root.dropZone === "right" || root.dropZone === "left" ? Math.round(parent.width * 0.5) - Metrics.space8 : parent.width - 2 * Metrics.space8
            height: root.dropZone === "bottom" || root.dropZone === "top" ? Math.round(parent.height * 0.5) - Metrics.space8 : parent.height - 2 * Metrics.space8
            radius: Metrics.radiusControl
            color: Theme.tint(Theme.target, 0.16)
            border.width: Metrics.focusWidth
            border.color: Theme.target

            Chip {
                anchors.centerIn: parent
                iconName: root.dropZone === "right" ? "paneRight" : root.dropZone === "left" ? "paneLeft" : root.dropZone === "top" ? "paneUp" : "paneDown"
                text: root.dropZone === "right" ? "Split right" : root.dropZone === "left" ? "Split left" : root.dropZone === "top" ? "Split up" : "Split down"
                tone: "accent"
            }
        }

        // Source pane outline and detach affordance while dragging a pane to the tab strip.
        Rectangle {
            visible: root.draggingOut
            anchors.fill: parent
            anchors.margins: Metrics.space8
            radius: Metrics.radiusControl
            color: Theme.tint(Theme.target, 0.08)
            border.width: Metrics.focusWidth
            border.color: Theme.target

            Surface {
                visible: root.showDetachHint
                anchors.centerIn: parent
                color: Theme.surface
                radius: Metrics.radiusCard
                padding: Metrics.space10
                width: Math.min(detachRow.implicitWidth + 2 * Metrics.space10, parent.width - 2 * Metrics.space16)
                height: detachRow.implicitHeight + 2 * Metrics.space10
                clip: true

                Row {
                    id: detachRow

                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, parent.width)
                    spacing: Metrics.space8
                    clip: true

                    Icon {
                        id: detachIcon

                        anchors.verticalCenter: parent.verticalCenter
                        name: "detach"
                        size: Metrics.iconSmall
                        color: Theme.target
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, Math.max(Metrics.space48, parent.width - detachIcon.width - Metrics.space8))
                        elide: Text.ElideRight
                        text: "Drop on tabs to promote, or outside to detach"
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightStrong
                    }
                }
            }
        }
    }

    // Optional per-pane foot strip.
    Item {
        id: foot

        visible: root.showPaneFoot
        anchors.bottom: parent.bottom
        x: Metrics.space12
        width: parent.width - 2 * x
        height: visible ? root._footHeight : 0

        Rectangle {
            x: -Metrics.space6
            width: parent.width + 2 * Metrics.space6
            height: Metrics.lineWidth
            color: Theme.line
            opacity: 0.6
        }

        Text {
            anchors.left: parent.left
            anchors.right: metaText.left
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideMiddle
            text: root.filePath
            textFormat: Text.PlainText
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }

        Text {
            id: metaText

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.positionText + "  ·  " + root.language + "  ·  " + root.encoding
            textFormat: Text.PlainText
            color: Theme.muted
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }
    }

    // Dim inactive split panes so the active editor stands out.
    Rectangle {
        anchors.fill: parent
        visible: root.framed && !root.active
        radius: root.radius
        color: Theme.tint(Theme.desktop, 0.2)
    }
}
