// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Modal and anchored overlays for Limn: Quick Open, Command Palette, Go to Symbol,
// Go to Line, unsaved-changes DialogCard and the encoding picker popover.
Item {
    id: root

    property string overlay: ""
    property string query: ""

    readonly property bool _modal: ["quickOpen", "commands", "symbols", "gotoLine", "unsavedPane", "unsavedTab"].includes(overlay)

    // Scrim below modal overlays.
    Rectangle {
        anchors.fill: parent
        visible: root._modal
        color: Theme.shade
    }

    // Quick Open, Command Palette and Go to Symbol surface.
    Surface {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * 0.08)
        visible: root.overlay === "quickOpen" || root.overlay === "commands" || root.overlay === "symbols"
        color: Theme.card
        width: Math.min(540, parent.width - 2 * Metrics.space16)
        height: paletteList.implicitHeight + 2 * padding

        Palette {
            id: paletteList

            width: parent.width
            height: implicitHeight
            rows: 7
            marker: true
            highlightQuery: true
            placeholderText: root.overlay === "quickOpen" ? "File name" : root.overlay === "symbols" ? "Symbol" : "Command"
            query: root.query
            current: root.overlay === "quickOpen" && paletteList.query !== "" ? 0 : root.overlay === "commands" ? 2 : 0
            footerHints: root.overlay === "quickOpen" ? [
                {
                    "keys": ["Enter"],
                    "label": "Open"
                },
                {
                    "keys": ["Ctrl", "Enter"],
                    "label": "Open to side"
                },
                {
                    "keys": ["Esc"],
                    "label": "Close"
                }
            ] : root.overlay === "symbols" ? [
                {
                    "keys": ["Enter"],
                    "label": "Jump to symbol"
                },
                {
                    "keys": ["Esc"],
                    "label": "Close"
                }
            ] : [
                {
                    "keys": ["Enter"],
                    "label": "Run"
                },
                {
                    "keys": ["Esc"],
                    "label": "Close"
                }
            ]
            model: {
                const needle = paletteList.query.replace(/^[@>:]/, "").trim().toLowerCase();
                const items = root.overlay === "quickOpen" ? LimnSamples.quickOpenFiles : root.overlay === "symbols" ? LimnSamples.symbolPaletteItems : LimnSamples.commandPaletteItems;
                if (needle === "")
                    return items;
                return items.filter(entry => entry.text.toLowerCase().includes(needle));
            }
        }
    }

    // Compact Go to Line overlay.
    Surface {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * 0.12)
        visible: root.overlay === "gotoLine"
        color: Theme.card
        width: Math.min(420, parent.width - 2 * Metrics.space16)
        height: gotoCol.implicitHeight + 2 * padding

        Column {
            id: gotoCol

            width: parent.width
            spacing: Metrics.space8

            InputField {
                width: parent.width
                text: root.query !== "" ? root.query : ":18:48"
                placeholderText: "Line and column"
                font.family: Metrics.fontMono
                Accessible.name: "Go to line"
            }

            Item {
                width: parent.width
                height: Metrics.space24

                Text {
                    anchors.left: parent.left
                    anchors.right: gotoKeycap.left
                    anchors.rightMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: "33 lines"
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightBody
                }

                Keycap {
                    id: gotoKeycap

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Enter"
                }
            }
        }
    }

    // Unsaved changes confirmation DialogCard distinguishing single-pane vs whole-tab close scope.
    DialogCard {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * 0.15)
        visible: root.overlay === "unsavedPane" || root.overlay === "unsavedTab"
        width: Math.min(480, parent.width - 2 * Metrics.space16)
        title: root.overlay === "unsavedTab" ? "Close tab (3 panes)?" : "Close this pane?"
        text: root.overlay === "unsavedTab" ? "Two panes in this tab contain unsaved edits. Closing the tab closes all 3 panes." : "renderer.cpp has unsaved edits. The other 2 panes in this tab stay open."
        acceptText: root.overlay === "unsavedTab" ? "Save all" : "Save pane"
        rejectText: "Cancel"
        extraText: root.overlay === "unsavedTab" ? "Discard tab" : "Discard pane"
        defaultAnswer: "accept"

        Rectangle {
            width: parent.width
            height: modifiedCol.implicitHeight + 2 * Metrics.space8
            radius: Metrics.radiusControl
            color: Theme.field

            Column {
                id: modifiedCol

                x: Metrics.space10
                y: Metrics.space8
                width: parent.width - 2 * Metrics.space10
                spacing: Metrics.space6

                Repeater {
                    model: root.overlay === "unsavedTab" ? [
                        {
                            "path": "src/renderer.cpp",
                            "detail": "14 lines changed",
                            "dirty": true
                        },
                        {
                            "path": "src/shaper.cpp",
                            "detail": "3 lines changed",
                            "dirty": true
                        },
                        {
                            "path": "include/glyph_atlas.h",
                            "detail": "Saved",
                            "dirty": false
                        }
                    ] : [
                        {
                            "path": "src/renderer.cpp",
                            "detail": "14 lines changed",
                            "dirty": true
                        }
                    ]

                    Item {
                        id: modRow

                        required property var modelData

                        width: parent.width
                        height: Metrics.space20

                        Row {
                            anchors.left: parent.left
                            anchors.right: modDetail.left
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space8
                            clip: true

                            Rectangle {
                                visible: modRow.modelData.dirty === true
                                anchors.verticalCenter: parent.verticalCenter
                                width: Metrics.space6
                                height: Metrics.space6
                                radius: width / 2
                                color: Theme.warning
                            }

                            Icon {
                                visible: modRow.modelData.dirty !== true
                                anchors.verticalCenter: parent.verticalCenter
                                name: "check"
                                size: Metrics.space12
                                color: Theme.success
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, Math.max(Metrics.space48, parent.width - Metrics.space12 - Metrics.space8))
                                elide: Text.ElideMiddle
                                text: modRow.modelData.path
                                textFormat: Text.PlainText
                                color: modRow.modelData.dirty === true ? Theme.text : Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: modRow.modelData.dirty === true ? Metrics.weightStrongMono : Metrics.weightBody
                            }
                        }

                        Text {
                            id: modDetail

                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: modRow.modelData.detail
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

    // Status bar encoding and line-ending picker popover.
    Surface {
        anchors.right: parent.right
        anchors.rightMargin: Metrics.space12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Metrics.controlHeight + Metrics.space8
        visible: root.overlay === "encodingPicker"
        color: Theme.surface
        width: 280
        height: pickerCol.implicitHeight + 2 * padding

        Column {
            id: pickerCol

            width: parent.width
            spacing: Metrics.space8

            Text {
                text: "Encoding"
                textFormat: Text.PlainText
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }

            Column {
                width: parent.width
                spacing: Metrics.space2

                Repeater {
                    model: LimnSamples.encodingOptions

                    Rectangle {
                        id: encRow

                        required property var modelData
                        readonly property bool checked: modelData.checked === true

                        width: parent.width
                        height: Metrics.navRowHeight
                        radius: Metrics.radiusInner
                        color: checked ? Theme.selected : "transparent"

                        Text {
                            x: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            text: encRow.modelData.name
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: encRow.checked ? Metrics.weightStrongMono : Metrics.weightBody
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: encRow.modelData.detail
                                textFormat: Text.PlainText
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }

                            Icon {
                                visible: encRow.checked
                                anchors.verticalCenter: parent.verticalCenter
                                name: "check"
                                size: Metrics.space12
                                color: Theme.accent
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: Metrics.lineWidth
                color: Theme.line
            }

            Text {
                text: "Line ending"
                textFormat: Text.PlainText
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }

            Column {
                width: parent.width
                spacing: Metrics.space2

                Repeater {
                    model: LimnSamples.eolOptions

                    Rectangle {
                        id: eolRow

                        required property var modelData
                        readonly property bool checked: modelData.checked === true

                        width: parent.width
                        height: Metrics.navRowHeight
                        radius: Metrics.radiusInner
                        color: checked ? Theme.selected : "transparent"

                        Text {
                            x: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            text: eolRow.modelData.name
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: eolRow.checked ? Metrics.weightStrongMono : Metrics.weightBody
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: eolRow.modelData.detail
                                textFormat: Text.PlainText
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }

                            Icon {
                                visible: eolRow.checked
                                anchors.verticalCenter: parent.verticalCenter
                                name: "check"
                                size: Metrics.space12
                                color: Theme.accent
                            }
                        }
                    }
                }
            }
        }
    }
}
