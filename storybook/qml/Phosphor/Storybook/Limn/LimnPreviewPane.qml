// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import Phosphor.Design

// Rendered Markdown and Mermaid preview surface for Limn using Theme and Metrics tokens.
// It pairs with LimnCodePane in split mode or fills the workspace in render view mode.
Rectangle {
    id: root

    property bool readerMode: false
    property bool active: false
    property bool framed: false
    property bool compactLayout: false
    property bool showModeBar: true
    property string previewMode: readerMode ? "render" : "split"
    property string filePath: "docs/architecture.md"
    property string readingTime: "4 min read"

    readonly property int _sidePad: compactLayout ? Metrics.space16 : readerMode ? Metrics.space32 : Metrics.space20
    readonly property real _contentWidth: readerMode ? Math.min(width - 2 * _sidePad, Metrics.readingWidth) : Math.max(120, width - 2 * _sidePad)
    readonly property int _footHeight: Metrics.controlHeight
    readonly property int _topPad: readerMode ? Metrics.space16 : Metrics.space10

    radius: Metrics.radiusCard
    color: Theme.card
    border.width: framed && active ? Metrics.focusWidth : Metrics.lineWidth
    border.color: framed && active ? Theme.accent : Theme.line
    clip: true

    // Preview header strip with Source, Split and Render view switcher.
    Item {
        id: headerBar

        visible: root.showModeBar
        width: parent.width
        height: visible ? Metrics.controlHeight + Metrics.space10 : 0

        Row {
            anchors.left: parent.left
            anchors.leftMargin: Metrics.space12
            anchors.right: modeSwitch.visible ? modeSwitch.left : parent.right
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "eye"
                size: Metrics.iconSmall
                color: Theme.accent
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Math.max(40, parent.width - Metrics.iconSmall - Metrics.space6))
                elide: Text.ElideRight
                text: root.readerMode ? "Render view" : "Live preview"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightStrong
            }
        }

        Segmented {
            id: modeSwitch

            visible: parent.width >= 380
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            label: "Preview mode"
            value: root.previewMode
            options: [
                {
                    "value": "source",
                    "text": "Source"
                },
                {
                    "value": "split",
                    "text": "Split"
                },
                {
                    "value": "render",
                    "text": "Render"
                }
            ]
            onPicked: value => root.previewMode = value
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

    // Scrollable rendered Markdown and Mermaid body.
    Flickable {
        anchors.left: parent.left
        anchors.right: parent.right
        y: headerBar.height
        height: Math.max(0, parent.height - headerBar.height - foot.height)
        contentWidth: width
        contentHeight: docBody.implicitHeight + 2 * root._topPad
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        Column {
            id: docBody

            anchors.horizontalCenter: parent.horizontalCenter
            y: root._topPad
            width: root._contentWidth
            spacing: Metrics.compact ? Metrics.space6 : Metrics.space8

            // Title row with optional category chips.
            Item {
                width: parent.width
                height: Math.max(titleText.implicitHeight, tagRow.visible ? tagRow.height : 0)

                Text {
                    id: titleText

                    anchors.left: parent.left
                    anchors.right: tagRow.visible ? tagRow.left : parent.right
                    anchors.rightMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Text pipeline"
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: root.compactLayout ? Metrics.textHeading : Metrics.textTitle
                    font.weight: Metrics.weightStrong
                    lineHeight: root.compactLayout ? Metrics.lineHeading : Metrics.lineTitle
                    lineHeightMode: Text.FixedHeight
                }

                Row {
                    id: tagRow

                    visible: root._contentWidth >= 340
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space6

                    Chip {
                        text: "Markdown"
                        tone: "accent"
                    }

                    Chip {
                        text: "Mermaid"
                    }
                }
            }

            // Intro paragraph.
            Text {
                width: parent.width
                wrapMode: Text.Wrap
                text: "The text engine shapes runs through GlyphAtlas and caches rasterized rows in one GPU texture."
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
                lineHeight: Metrics.lineBody
                lineHeightMode: Text.FixedHeight
            }

            // Accent-striped callout note.
            Rectangle {
                width: parent.width
                height: noteColumn.implicitHeight + 2 * Metrics.space8
                radius: Metrics.radiusControl
                color: Theme.tint(Theme.accent, 0.1)
                border.width: Metrics.lineWidth
                border.color: Theme.tint(Theme.accent, 0.24)
                clip: true

                Rectangle {
                    width: Metrics.markerWidth
                    height: parent.height
                    color: Theme.accent
                }

                Column {
                    id: noteColumn

                    x: Metrics.space12
                    y: Metrics.space8
                    width: parent.width - 2 * Metrics.space12
                    spacing: Metrics.space2

                    Row {
                        spacing: Metrics.space6

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "info"
                            size: Metrics.space12
                            color: Theme.accent
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Note"
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrong
                        }
                    }

                    Text {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: "Every surface reads colors from Theme and spacing from Metrics. No renderer stores raw color values."
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                        lineHeight: Metrics.lineLabel
                        lineHeightMode: Text.FixedHeight
                    }
                }
            }

            // Section heading for the rendered Mermaid flowchart.
            Text {
                width: parent.width
                topPadding: Metrics.space2
                text: "Pipeline diagram"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
                lineHeight: Metrics.lineHeading
                lineHeightMode: Text.FixedHeight
            }

            // Rendered Mermaid flowchart card drawn with Theme tokens and CurveRenderer connectors.
            Rectangle {
                id: mermaidCard

                width: parent.width
                height: mermaidHeader.height + mermaidCanvas.height + 2 * Metrics.space10
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line
                clip: true

                Rectangle {
                    id: mermaidHeader

                    width: parent.width
                    height: Metrics.space24 + Metrics.space4
                    color: Theme.sidebar

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "layers"
                            size: Metrics.space12
                            color: Theme.accent
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "mermaid · flowchart LR"
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space8

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Rendered"
                            tone: "accent"
                        }

                        Row {
                            visible: mermaidCard.width >= 380
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space4

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "copy"
                                size: Metrics.space12
                                color: Theme.muted
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Copy"
                                textFormat: Text.PlainText
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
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

                // Flowchart canvas with subgraph, four pipeline nodes and a ShelfCache branch.
                Item {
                    id: mermaidCanvas

                    readonly property real padX: Metrics.space12
                    readonly property real innerW: Math.max(240, width - 2 * padX)
                    readonly property real arrowGap: Math.max(Metrics.space16, Math.round(innerW * 0.055))
                    readonly property real nodeW: Math.floor((innerW - 3 * arrowGap) / 4)
                    readonly property real nodeH: Metrics.controlHeight + Metrics.space4
                    readonly property real topY: Metrics.space20 + Metrics.space6
                    readonly property real cacheY: topY + nodeH + Metrics.space24 + Metrics.space4

                    x: 0
                    y: mermaidHeader.height + Metrics.space10
                    width: parent.width
                    height: cacheY + nodeH + Metrics.space10

                    // Subgraph container wrapping Parser -> GlyphAtlas -> RenderPass.
                    Rectangle {
                        x: mermaidCanvas.padX + mermaidCanvas.nodeW + mermaidCanvas.arrowGap - Metrics.space6
                        y: Metrics.space4
                        width: 3 * mermaidCanvas.nodeW + 2 * mermaidCanvas.arrowGap + 2 * Metrics.space6
                        height: mermaidCanvas.topY + mermaidCanvas.nodeH + Metrics.space6 - y
                        radius: Metrics.radiusInner
                        color: Theme.sidebar
                        border.width: Metrics.lineWidth
                        border.color: Theme.line

                        Text {
                            x: Metrics.space8
                            y: Metrics.space4
                            text: "GPU pipeline"
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrong
                        }
                    }

                    // Solid horizontal flow arrows and dashed ShelfCache branch arrow.
                    Shape {
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer

                        // Connectors between the four main pipeline nodes.
                        ShapePath {
                            strokeColor: Theme.muted
                            strokeWidth: 1.5
                            fillColor: "transparent"

                            PathSvg {
                                path: {
                                    const y = mermaidCanvas.topY + mermaidCanvas.nodeH / 2;
                                    const step = mermaidCanvas.nodeW + mermaidCanvas.arrowGap;
                                    let d = "";
                                    for (let i = 0; i < 3; ++i) {
                                        const x1 = mermaidCanvas.padX + i * step + mermaidCanvas.nodeW;
                                        const x2 = x1 + mermaidCanvas.arrowGap - 2;
                                        d += `M${x1} ${y} L${x2} ${y} M${x2 - 5} ${y - 4} L${x2} ${y} L${x2 - 5} ${y + 4} `;
                                    }
                                    return d;
                                }
                            }
                        }

                        // Dashed vertical branch from GlyphAtlas down to ShelfCache.
                        ShapePath {
                            strokeColor: Theme.target
                            strokeWidth: 1.5
                            strokeStyle: ShapePath.DashLine
                            dashPattern: [4, 3]
                            fillColor: "transparent"

                            PathSvg {
                                path: {
                                    const cx = mermaidCanvas.padX + 2 * (mermaidCanvas.nodeW + mermaidCanvas.arrowGap) + mermaidCanvas.nodeW / 2;
                                    const y1 = mermaidCanvas.topY + mermaidCanvas.nodeH;
                                    const y2 = mermaidCanvas.cacheY - 2;
                                    return `M${cx} ${y1} L${cx} ${y2}`;
                                }
                            }
                        }

                        // Arrowhead on the ShelfCache branch.
                        ShapePath {
                            strokeColor: Theme.target
                            strokeWidth: 1.5
                            fillColor: "transparent"

                            PathSvg {
                                path: {
                                    const cx = mermaidCanvas.padX + 2 * (mermaidCanvas.nodeW + mermaidCanvas.arrowGap) + mermaidCanvas.nodeW / 2;
                                    const y2 = mermaidCanvas.cacheY - 2;
                                    return `M${cx - 4} ${y2 - 5} L${cx} ${y2} L${cx + 4} ${y2 - 5}`;
                                }
                            }
                        }
                    }

                    // Four primary flowchart nodes.
                    Repeater {
                        model: [
                            {
                                "label": "Source",
                                "role": "plain"
                            },
                            {
                                "label": "Parser",
                                "role": "focus"
                            },
                            {
                                "label": "GlyphAtlas",
                                "role": "accent"
                            },
                            {
                                "label": "RenderPass",
                                "role": "success"
                            }
                        ]

                        Rectangle {
                            id: flowNode

                            required property int index
                            required property var modelData

                            readonly property color edgeColor: modelData.role === "accent" ? Theme.accent : modelData.role === "focus" ? Theme.focus : modelData.role === "success" ? Theme.success : Theme.line
                            readonly property color fillColor: modelData.role === "accent" ? Theme.tint(Theme.accent, 0.14) : modelData.role === "success" ? Theme.tint(Theme.success, 0.14) : Theme.card

                            x: mermaidCanvas.padX + index * (mermaidCanvas.nodeW + mermaidCanvas.arrowGap)
                            y: mermaidCanvas.topY
                            width: mermaidCanvas.nodeW
                            height: mermaidCanvas.nodeH
                            radius: Metrics.radiusInner
                            color: fillColor
                            border.width: modelData.role === "plain" ? Metrics.lineWidth : Metrics.markEdge
                            border.color: edgeColor

                            Text {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.margins: Metrics.space6
                                anchors.verticalCenter: parent.verticalCenter
                                horizontalAlignment: Text.AlignHCenter
                                elide: Text.ElideRight
                                text: flowNode.modelData.label
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightStrongMono
                            }
                        }
                    }

                    // Dashed edge label beside the vertical cache connector.
                    Text {
                        x: mermaidCanvas.padX + 2 * (mermaidCanvas.nodeW + mermaidCanvas.arrowGap) + mermaidCanvas.nodeW / 2 + Metrics.space8
                        y: mermaidCanvas.topY + mermaidCanvas.nodeH + Metrics.space6
                        text: "dirty rows"
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }

                    // ShelfCache branch node below GlyphAtlas.
                    Rectangle {
                        x: mermaidCanvas.padX + 2 * (mermaidCanvas.nodeW + mermaidCanvas.arrowGap) - Metrics.space4
                        y: mermaidCanvas.cacheY
                        width: mermaidCanvas.nodeW + Metrics.space8
                        height: mermaidCanvas.nodeH
                        radius: Metrics.radiusInner
                        color: Theme.tint(Theme.target, 0.12)
                        border.width: Metrics.markEdge
                        border.color: Theme.target

                        Text {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: "ShelfCache"
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }
                }
            }

            // Section heading for code snippet.
            Text {
                width: parent.width
                topPadding: Metrics.space2
                text: "Shaping API"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
                lineHeight: Metrics.lineHeading
                lineHeightMode: Text.FixedHeight
            }

            // Syntax-highlighted fenced code block.
            Rectangle {
                width: parent.width
                height: codeHeader.height + snippetCol.implicitHeight + 2 * Metrics.space8
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line
                clip: true

                Rectangle {
                    id: codeHeader

                    width: parent.width
                    height: Metrics.space24
                    color: Theme.sidebar

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "C++23"
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space4

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "copy"
                            size: Metrics.space12
                            color: Theme.muted
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Copy"
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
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

                Column {
                    id: snippetCol

                    x: Metrics.space12
                    y: codeHeader.height + Metrics.space8
                    width: parent.width - 2 * Metrics.space12
                    spacing: Metrics.space2

                    Repeater {
                        model: LimnSamples.docSnippet

                        Row {
                            id: snippetRow

                            required property var modelData

                            height: Metrics.lineLabel

                            Repeater {
                                model: snippetRow.modelData

                                Text {
                                    required property var modelData

                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData[1]
                                    textFormat: Text.PlainText
                                    color: LimnSamples.tokenColor(modelData[0])
                                    font.family: Metrics.fontMono
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightBody
                                }
                            }
                        }
                    }
                }
            }

            // Section heading for budget table.
            Text {
                width: parent.width
                topPadding: Metrics.space2
                text: "Frame budget"
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
                lineHeight: Metrics.lineHeading
                lineHeightMode: Text.FixedHeight
            }

            // Compact Markdown table with elided cells.
            Rectangle {
                width: parent.width
                height: tableCol.implicitHeight
                radius: Metrics.radiusControl
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line
                clip: true

                Column {
                    id: tableCol

                    width: parent.width

                    Rectangle {
                        width: parent.width
                        height: Metrics.space24
                        color: Theme.sidebar

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: Metrics.space12
                            anchors.rightMargin: Metrics.space12

                            Repeater {
                                model: [
                                    {
                                        "title": "Stage",
                                        "ratio": 0.28
                                    },
                                    {
                                        "title": "Budget",
                                        "ratio": 0.24
                                    },
                                    {
                                        "title": "Target",
                                        "ratio": 0.30
                                    },
                                    {
                                        "title": "Status",
                                        "ratio": 0.18
                                    }
                                ]

                                Text {
                                    required property var modelData

                                    width: Math.floor(parent.width * modelData.ratio)
                                    anchors.verticalCenter: parent.verticalCenter
                                    elide: Text.ElideRight
                                    text: modelData.title
                                    textFormat: Text.PlainText
                                    color: Theme.muted
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textCaption
                                    font.weight: Metrics.weightStrong
                                }
                            }
                        }
                    }

                    Repeater {
                        model: LimnSamples.docBudgetRows

                        Column {
                            id: dataRow

                            required property var modelData

                            width: tableCol.width

                            Rectangle {
                                width: parent.width
                                height: Metrics.lineWidth
                                color: Theme.line
                            }

                            Item {
                                width: parent.width
                                height: Metrics.space24

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: Metrics.space12
                                    anchors.rightMargin: Metrics.space12

                                    Text {
                                        width: Math.floor(parent.width * 0.28)
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        text: dataRow.modelData[0]
                                        textFormat: Text.PlainText
                                        color: Theme.text
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textLabel
                                        font.weight: Metrics.weightStrong
                                    }

                                    Text {
                                        width: Math.floor(parent.width * 0.24)
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        text: dataRow.modelData[1]
                                        textFormat: Text.PlainText
                                        color: Theme.text
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightBody
                                    }

                                    Text {
                                        width: Math.floor(parent.width * 0.30)
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        text: dataRow.modelData[2]
                                        textFormat: Text.PlainText
                                        color: Theme.muted
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textLabel
                                        font.weight: Metrics.weightBody
                                    }

                                    Text {
                                        width: Math.floor(parent.width * 0.18)
                                        anchors.verticalCenter: parent.verticalCenter
                                        elide: Text.ElideRight
                                        text: dataRow.modelData[3]
                                        textFormat: Text.PlainText
                                        color: Theme.success
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightStrong
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Quiet bottom strip.
    Item {
        id: foot

        anchors.bottom: parent.bottom
        x: Metrics.space12
        width: parent.width - 2 * x
        height: root._footHeight

        Rectangle {
            x: -Metrics.space6
            width: parent.width + 2 * Metrics.space6
            height: Metrics.lineWidth
            color: Theme.line
            opacity: 0.6
        }

        Text {
            anchors.left: parent.left
            anchors.right: previewMeta.left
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
            id: previewMeta

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: (root.readerMode ? "Render" : "Preview") + "  ·  " + root.readingTime
            textFormat: Text.PlainText
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }
    }
}
