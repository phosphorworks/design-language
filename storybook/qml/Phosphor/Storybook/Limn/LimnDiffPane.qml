// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Git diff surface for Limn. `mode` selects "sideBySide" or "unified", with semantic
// added and removed tints and inline hunk actions.
Rectangle {
    id: root

    property string mode: "sideBySide"
    property string filePath: "src/renderer.cpp"

    readonly property int _rowHeight: Metrics.compact ? Metrics.lineLabel + Metrics.space2 : Metrics.lineBody + Metrics.space4
    readonly property int _fontSize: Metrics.compact ? Metrics.textCaption : Metrics.textLabel
    readonly property var _unifiedRows: {
        const out = [];
        for (let i = 0; i < LimnSamples.diffHunkRows.length; ++i) {
            const row = LimnSamples.diffHunkRows[i];
            if (row.kind === "changed") {
                out.push({
                    "kind": "removed",
                    "oldNum": row.oldNum,
                    "newNum": 0,
                    "text": row.oldText
                });
                out.push({
                    "kind": "added",
                    "oldNum": 0,
                    "newNum": row.newNum,
                    "text": row.newText
                });
            } else if (row.kind === "hunk") {
                out.push(row);
            } else {
                out.push({
                    "kind": row.kind,
                    "oldNum": row.oldNum,
                    "newNum": row.newNum,
                    "text": row.kind === "removed" ? row.oldText : row.newText
                });
            }
        }
        return out;
    }

    radius: Metrics.radiusCard
    color: Theme.card
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // Header bar with file name, diff stats and view mode toggle.
    Item {
        id: diffHeader

        width: parent.width
        height: Metrics.controlHeight + Metrics.space12

        Row {
            anchors.left: parent.left
            anchors.leftMargin: Metrics.space12
            anchors.right: diffHeaderRight.left
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8
            clip: true

            Icon {
                id: diffFileIcon

                anchors.verticalCenter: parent.verticalCenter
                name: "code"
                size: Metrics.iconSmall
                color: Theme.accent
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Math.max(Metrics.space48, parent.width - diffFileIcon.width - plusChip.width - minusChip.width - 3 * Metrics.space8))
                elide: Text.ElideMiddle
                text: root.filePath
                textFormat: Text.PlainText
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightStrong
            }

            Chip {
                id: plusChip

                anchors.verticalCenter: parent.verticalCenter
                text: "+5"
                tone: "success"
            }

            Chip {
                id: minusChip

                anchors.verticalCenter: parent.verticalCenter
                text: "-3"
                tone: "danger"
            }
        }

        Row {
            id: diffHeaderRight

            anchors.right: parent.right
            anchors.rightMargin: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8

            Segmented {
                anchors.verticalCenter: parent.verticalCenter
                label: "Diff layout"
                value: root.mode
                options: [
                    {
                        "value": "sideBySide",
                        "text": "Side by side"
                    },
                    {
                        "value": "unified",
                        "text": "Unified"
                    }
                ]
                onPicked: value => root.mode = value
            }

            PushButton {
                anchors.verticalCenter: parent.verticalCenter
                text: "Stage file"
                highlighted: true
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

    // Side-by-side column subheaders.
    Rectangle {
        id: sideColumns

        visible: root.mode === "sideBySide"
        y: diffHeader.height
        width: parent.width
        height: visible ? Metrics.space24 : 0
        color: Theme.sidebar

        Text {
            x: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            text: "HEAD (before)"
            textFormat: Text.PlainText
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightStrong
        }

        Rectangle {
            x: Math.floor(parent.width / 2)
            width: Metrics.lineWidth
            height: parent.height
            color: Theme.line
        }

        Text {
            x: Math.floor(parent.width / 2) + Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            text: "Working tree (after)"
            textFormat: Text.PlainText
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightStrong
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Metrics.lineWidth
            color: Theme.line
        }
    }

    // Side-by-side diff rows.
    Column {
        visible: root.mode === "sideBySide"
        y: diffHeader.height + sideColumns.height
        width: parent.width

        Repeater {
            model: LimnSamples.diffHunkRows

            Item {
                id: sideRow

                required property var modelData
                readonly property string kind: modelData.kind
                readonly property int halfWidth: Math.floor(width / 2)

                width: parent.width
                height: kind === "hunk" ? Metrics.controlHeight + Metrics.space4 : root._rowHeight

                // Hunk header bar with inline stage and revert buttons.
                Rectangle {
                    visible: sideRow.kind === "hunk"
                    anchors.fill: parent
                    color: Theme.tint(Theme.accent, 0.1)

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space12
                        anchors.right: hunkActions.left
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        text: sideRow.modelData.header ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }

                    Row {
                        id: hunkActions

                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "undo"
                            text: "Revert hunk"
                        }

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "check"
                            text: "Stage hunk"
                            tone: "accent"
                        }
                    }
                }

                // Left (old) half.
                Rectangle {
                    visible: sideRow.kind !== "hunk"
                    width: sideRow.halfWidth
                    height: parent.height
                    color: sideRow.kind === "removed" || sideRow.kind === "changed" ? Theme.tint(Theme.danger, 0.15) : sideRow.kind === "added" ? Theme.sidebar : "transparent"
                    clip: true

                    Rectangle {
                        visible: sideRow.kind === "removed" || sideRow.kind === "changed"
                        width: Metrics.markerWidth
                        height: parent.height
                        color: Theme.danger
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space8
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Text {
                            width: Metrics.space24
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            text: (sideRow.modelData.oldNum ?? 0) > 0 ? sideRow.modelData.oldNum : ""
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        Text {
                            width: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: sideRow.kind === "removed" || sideRow.kind === "changed" ? "-" : ""
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontMono
                            font.pixelSize: root._fontSize
                            font.weight: Metrics.weightStrongMono
                        }

                        Text {
                            width: Math.max(0, parent.width - Metrics.space24 - Metrics.space10 - 2 * Metrics.space6)
                            anchors.verticalCenter: parent.verticalCenter
                            text: sideRow.modelData.oldText ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: sideRow.kind === "removed" || sideRow.kind === "changed" ? Theme.text : Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: root._fontSize
                            font.weight: Metrics.weightBody
                        }
                    }
                }

                // Center divider.
                Rectangle {
                    visible: sideRow.kind !== "hunk"
                    x: sideRow.halfWidth
                    width: Metrics.lineWidth
                    height: parent.height
                    color: Theme.line
                }

                // Right (new) half.
                Rectangle {
                    visible: sideRow.kind !== "hunk"
                    x: sideRow.halfWidth + Metrics.lineWidth
                    width: parent.width - x
                    height: parent.height
                    color: sideRow.kind === "added" || sideRow.kind === "changed" ? Theme.tint(Theme.success, 0.15) : sideRow.kind === "removed" ? Theme.sidebar : "transparent"
                    clip: true

                    Rectangle {
                        visible: sideRow.kind === "added" || sideRow.kind === "changed"
                        width: Metrics.markerWidth
                        height: parent.height
                        color: Theme.success
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space8
                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Text {
                            width: Metrics.space24
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            text: (sideRow.modelData.newNum ?? 0) > 0 ? sideRow.modelData.newNum : ""
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        Text {
                            width: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: sideRow.kind === "added" || sideRow.kind === "changed" ? "+" : ""
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontMono
                            font.pixelSize: root._fontSize
                            font.weight: Metrics.weightStrongMono
                        }

                        Text {
                            width: Math.max(0, parent.width - Metrics.space24 - Metrics.space10 - 2 * Metrics.space6)
                            anchors.verticalCenter: parent.verticalCenter
                            text: sideRow.modelData.newText ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: sideRow.kind === "added" || sideRow.kind === "changed" ? Theme.text : Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: root._fontSize
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }
    }

    // Unified diff rows.
    Column {
        visible: root.mode === "unified"
        y: diffHeader.height
        width: parent.width

        Repeater {
            model: root._unifiedRows

            Item {
                id: uniRow

                required property var modelData
                readonly property string kind: modelData.kind

                width: parent.width
                height: kind === "hunk" ? Metrics.controlHeight + Metrics.space4 : root._rowHeight

                Rectangle {
                    anchors.fill: parent
                    color: uniRow.kind === "hunk" ? Theme.tint(Theme.accent, 0.1) : uniRow.kind === "added" ? Theme.tint(Theme.success, 0.15) : uniRow.kind === "removed" ? Theme.tint(Theme.danger, 0.15) : "transparent"
                }

                Rectangle {
                    visible: uniRow.kind === "added" || uniRow.kind === "removed"
                    width: Metrics.markerWidth
                    height: parent.height
                    color: uniRow.kind === "added" ? Theme.success : Theme.danger
                }

                // Hunk header.
                Item {
                    visible: uniRow.kind === "hunk"
                    anchors.fill: parent

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space12
                        anchors.right: uniActions.left
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        text: uniRow.modelData.header ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }

                    Row {
                        id: uniActions

                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "undo"
                            text: "Revert hunk"
                        }

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "check"
                            text: "Stage hunk"
                            tone: "accent"
                        }
                    }
                }

                // Diff line content.
                Row {
                    visible: uniRow.kind !== "hunk"
                    anchors.left: parent.left
                    anchors.leftMargin: Metrics.space10
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space6

                    Text {
                        width: Metrics.space24
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: (uniRow.modelData.oldNum ?? 0) > 0 ? uniRow.modelData.oldNum : ""
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: Metrics.space24
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: (uniRow.modelData.newNum ?? 0) > 0 ? uniRow.modelData.newNum : ""
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: Metrics.space12
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: uniRow.kind === "added" ? "+" : uniRow.kind === "removed" ? "-" : " "
                        textFormat: Text.PlainText
                        color: uniRow.kind === "context" ? Theme.muted : Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: root._fontSize
                        font.weight: Metrics.weightStrongMono
                    }

                    Text {
                        width: Math.max(0, parent.width - 2 * Metrics.space24 - Metrics.space12 - 3 * Metrics.space6)
                        anchors.verticalCenter: parent.verticalCenter
                        text: uniRow.modelData.text ?? ""
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: uniRow.kind === "context" ? Theme.muted : Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: root._fontSize
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }
    }
}
