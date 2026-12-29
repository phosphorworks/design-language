// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The Privacy page of Afterglow in Facet. It configures all persistent Privacy settings: startup
// state, redaction style, mask character, built-in presets, titles, script docks and up to 256
// custom PCRE2 regular expressions.
//
// `variant` selects a state: default uses Block style with Mask character disabled. Use "mask" for
// Mask style, "blur" for Blur style or "invalid" for inline pattern validation.
Column {
    id: root

    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones", "afterglow"]
    property var modes: ["snapping", "tiling", "scrolling"]

    readonly property bool _mask: variant === "mask"
    readonly property bool _blur: variant === "blur"
    readonly property bool _invalid: variant === "invalid"
    readonly property string _maskChar: _mask ? "*" : "•"
    readonly property list<string> _patterns: ["ACME-[0-9]{6}", "bearer\\s+[A-Za-z0-9._-]+", "internal\\.corp\\.example"]

    spacing: Metrics.gapSection

    // Live style preview above the settings. It shows how Block, Blur and Mask hide matches on a
    // terminal line.
    Rectangle {
        width: Math.min(parent.width, Metrics.pageWidth)
        implicitHeight: previewCol.implicitHeight + 2 * Metrics.space12
        radius: Metrics.radiusCard
        color: Theme.surface
        border.width: Metrics.lineWidth
        border.color: Theme.line

        Column {
            id: previewCol

            x: Metrics.padCard
            y: Metrics.space12
            width: parent.width - 2 * Metrics.padCard
            spacing: Metrics.space4

            Row {
                spacing: 0

                Text {
                    text: "❯ "
                    color: Theme.accent
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Text {
                    text: "ssh "
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                RedactedSample {
                    sample: "alex"
                    style: root._mask ? "mask" : root._blur ? "blur" : "block"
                    maskChar: root._maskChar
                }

                Text {
                    text: "@"
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                RedactedSample {
                    sample: "10.0.4.12"
                    style: root._mask ? "mask" : root._blur ? "blur" : "block"
                    maskChar: root._maskChar
                }
            }

            Row {
                spacing: 0

                Text {
                    text: "API_TOKEN="
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                RedactedSample {
                    sample: "sk-demo-9482a7c1"
                    style: root._mask ? "mask" : root._blur ? "blur" : "block"
                    maskChar: root._maskChar
                }

                Text {
                    text: "  ticket="
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                RedactedSample {
                    sample: "ACME-482190"
                    style: root._mask ? "mask" : root._blur ? "blur" : "block"
                    maskChar: root._maskChar
                }
            }
        }
    }

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "terminal-privacy"
        variant: root.variant
        modules: root.modules
        modes: root.modes
        values: root._blur ? ({
                "Style": {
                    "value": "Blur"
                }
            }) : ({})
    }

    // Persistent PCRE2 regular expressions (`Privacy.patterns`, up to 256). Users edit or remove
    // saved patterns inline and add new ones with immediate validation feedback.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Custom patterns"

        trailing: Chip {
            text: root._patterns.length + " of 256"
        }

        SettingGroup {
            width: parent.width

            Repeater {
                model: root._patterns

                Item {
                    id: patternRow

                    required property int index
                    required property string modelData

                    width: parent.width
                    implicitHeight: Math.max(Metrics.rowHeight, Metrics.controlHeight + 2 * Metrics.space8)

                    Rectangle {
                        width: parent.width
                        height: Metrics.lineWidth
                        color: Theme.line
                        visible: patternRow.index > 0
                    }

                    TextField {
                        anchors.left: parent.left
                        anchors.right: removePattern.left
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        height: Metrics.controlHeight
                        font.family: Metrics.fontMono
                        text: patternRow.modelData
                        Accessible.name: "Custom pattern " + (patternRow.index + 1)
                    }

                    IconButton {
                        id: removePattern

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "close"
                        text: "Remove pattern " + (patternRow.index + 1)
                    }
                }
            }

            Item {
                width: parent.width
                implicitHeight: Math.max(Metrics.rowHeight, Metrics.controlHeight + 2 * Metrics.space8)

                Rectangle {
                    width: parent.width
                    height: Metrics.lineWidth
                    color: Theme.line
                    visible: root._patterns.length > 0
                }

                TextField {
                    id: newPattern

                    anchors.left: parent.left
                    anchors.right: addPattern.left
                    anchors.rightMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    height: Metrics.controlHeight
                    font.family: Metrics.fontMono
                    text: root._invalid ? "(?P<token>[a-z" : ""
                    placeholderText: "Regular expression"
                    Accessible.name: "New custom pattern"
                    Accessible.description: root._invalid ? patternError.text : ""

                    Rectangle {
                        anchors.fill: parent
                        visible: root._invalid
                        radius: parent.background ? parent.background.radius : Metrics.radiusControl + 2
                        color: "transparent"
                        border.width: Metrics.focusWidth
                        border.color: Theme.danger
                    }
                }

                Button {
                    id: addPattern

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: !root._invalid
                    text: "Add"
                    Accessible.name: "Add custom pattern"
                }
            }
        }

        InlineMessage {
            id: patternError

            width: parent.width
            visible: root._invalid
            kind: "error"
            text: "Invalid regular expression at character 14: missing closing bracket. Fix the pattern to add it."
        }
    }

    // One redacted span in the live preview card. It preserves the exact character width of the
    // hidden text in Block, Blur and Mask styles.
    component RedactedSample: Item {
        id: span

        required property string sample
        required property string style
        property string maskChar: "•"

        readonly property int _cells: Math.max(2, Math.ceil(span.sample.length / 2))

        implicitWidth: measure.implicitWidth
        implicitHeight: measure.implicitHeight

        Text {
            id: measure

            text: span.style === "mask" ? span.maskChar.repeat(span.sample.length) : span.sample
            textFormat: Text.PlainText
            color: span.style === "mask" ? Theme.accent : "transparent"
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textLabel
            font.weight: span.style === "mask" ? Metrics.weightStrongMono : Metrics.weightBody
        }

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: Metrics.space2
            anchors.bottomMargin: Metrics.space2
            visible: span.style === "block"
            radius: Metrics.space2
            color: Theme.muted
        }

        Row {
            id: blurRow

            anchors.fill: parent
            anchors.topMargin: Metrics.space2
            anchors.bottomMargin: Metrics.space2
            visible: span.style === "blur"
            spacing: Metrics.lineWidth
            clip: true

            Repeater {
                model: span._cells

                Rectangle {
                    required property int index

                    width: Math.max(Metrics.space6, (blurRow.width - (span._cells - 1) * blurRow.spacing) / span._cells)
                    height: blurRow.height
                    radius: Metrics.space2
                    color: index % 2 === 0 ? Theme.tint(Theme.muted, 0.55) : Theme.tint(Theme.muted, 0.32)
                }
            }
        }
    }
}
