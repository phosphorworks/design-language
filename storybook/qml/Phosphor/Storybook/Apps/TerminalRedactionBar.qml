// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The slim in-window Redaction bar of Afterglow. It provides temporary screen-sharing controls
// without duplicating persistent Facet Privacy settings (style, presets or the 256-pattern list).
//
// `active` is the live redaction state of this window, distinct from the persistent Privacy.enabled
// startup default. `presetCount` and `savedCount` report active Facet rules, and `temporaryPatterns`
// lists one-off PCRE2 regular expressions for the current session. `draft` and `errorText` show the
// quick pattern input and inline validation feedback.
Rectangle {
    id: root

    property bool active: true
    property int presetCount: 5
    property int savedCount: 3
    property list<string> temporaryPatterns: []
    property string draft: ""
    property string errorText: ""
    property bool docked: false

    signal toggled(bool on)
    signal patternAdded(string pattern)
    signal patternRemoved(int index)
    signal temporaryCleared
    signal settingsRequested
    signal closed

    readonly property bool _hasError: errorText !== ""
    readonly property bool _hasTemporary: temporaryPatterns.length > 0
    readonly property int _totalRules: presetCount + savedCount + temporaryPatterns.length
    readonly property bool _compact: width < 680
    readonly property string _summaryText: {
        if (_compact)
            return _totalRules + (_totalRules === 1 ? " rule" : " rules");
        const parts = [];
        if (presetCount > 0)
            parts.push(presetCount + (presetCount === 1 ? " preset" : " presets"));
        if (savedCount > 0)
            parts.push(savedCount + " saved");
        if (temporaryPatterns.length > 0)
            parts.push(temporaryPatterns.length + " temporary");
        return parts.length > 0 ? parts.join(" · ") : "No rules";
    }

    function _submitPattern() {
        const pattern = quickField.text.trim();
        if (!_hasError && pattern !== "")
            patternAdded(pattern);
    }

    implicitWidth: 760
    implicitHeight: contentCol.implicitHeight + 2 * Metrics.space6
    radius: docked ? 0 : Metrics.radiusCard
    // The bar sits inside the terminal window, where no compositor blur exists behind it.
    color: Theme.card
    border.width: docked ? 0 : Metrics.lineWidth
    border.color: Theme.line

    Accessible.role: Accessible.ToolBar
    Accessible.name: "Redaction"

    // Active edge marker so live redaction is unmistakable during screen sharing.
    Rectangle {
        visible: root.active
        x: root.docked ? 0 : Metrics.space4
        y: root.docked ? 0 : Metrics.space8
        width: Metrics.markerWidth
        height: root.docked ? parent.height : Math.max(Metrics.space12, parent.height - 2 * Metrics.space8)
        radius: root.docked ? 0 : width / 2
        color: Theme.accent
    }

    Column {
        id: contentCol

        x: Metrics.space12
        y: Metrics.space6
        width: parent.width - 2 * Metrics.space12
        spacing: Metrics.space6

        // Primary slim row: live toggle, active rule summary, quick temporary regex input, Facet
        // settings shortcut and close button.
        Item {
            id: primaryRow

            width: parent.width
            implicitHeight: Metrics.controlHeight

            Row {
                id: leftGroup

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space8

                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: root.active
                    Accessible.name: "Redaction"
                    onToggled: root.toggled(checked)
                }

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "eyeOff"
                    size: Metrics.iconSmall
                    color: root.active ? Theme.accent : Theme.muted
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Redaction"
                    textFormat: Text.PlainText
                    color: root.active ? Theme.text : Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightStrong
                }

                Chip {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root._summaryText
                    tone: root.active ? "accent" : "neutral"
                }
            }

            Row {
                id: rightGroup

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space4

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    flat: true
                    text: "Settings"
                    Accessible.name: "Privacy settings in Facet"
                    onClicked: root.settingsRequested()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "close"
                    text: "Hide redaction bar"
                    onClicked: root.closed()
                }
            }

            Item {
                anchors.left: leftGroup.right
                anchors.leftMargin: Metrics.space10
                anchors.right: rightGroup.left
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                height: Metrics.controlHeight

                TextField {
                    id: quickField

                    anchors.left: parent.left
                    anchors.right: addButton.left
                    anchors.rightMargin: Metrics.space4
                    anchors.verticalCenter: parent.verticalCenter
                    height: Metrics.controlHeight
                    font.family: Metrics.fontMono
                    text: root.draft
                    placeholderText: "Temporary pattern"
                    Accessible.name: "Temporary regular expression"
                    Accessible.description: root._hasError ? root.errorText : ""
                    onAccepted: root._submitPattern()
                    Keys.onEscapePressed: root.closed()

                    Rectangle {
                        anchors.fill: parent
                        visible: root._hasError
                        radius: parent.background ? parent.background.radius : Metrics.radiusControl + 2
                        color: "transparent"
                        border.width: Metrics.focusWidth
                        border.color: Theme.danger
                    }
                }

                IconButton {
                    id: addButton

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    enabled: !root._hasError && quickField.text.trim() !== ""
                    iconName: "plus"
                    text: "Add temporary pattern"
                    onClicked: root._submitPattern()
                }
            }
        }

        // Inline validation message for an invalid temporary regular expression.
        Rectangle {
            visible: root._hasError
            width: parent.width
            implicitHeight: Math.max(Metrics.space24, errorTextItem.implicitHeight + 2 * Metrics.space4)
            radius: Metrics.radiusControl
            color: Theme.tint(Theme.danger, 0.14)

            Accessible.role: Accessible.AlertMessage
            Accessible.name: root.errorText

            Icon {
                id: errorIcon

                x: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                name: "warning"
                size: Metrics.iconSmall
                color: Theme.danger
            }

            Text {
                id: errorTextItem

                anchors.left: errorIcon.right
                anchors.leftMargin: Metrics.space6
                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                text: root.errorText
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }
        }

        // Active temporary pattern chips for this window session, removable individually or together.
        Item {
            visible: root._hasTemporary
            width: parent.width
            implicitHeight: Math.max(chipsFlow.implicitHeight, clearButton.implicitHeight)

            Flow {
                id: chipsFlow

                anchors.left: parent.left
                anchors.right: clearButton.left
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space6

                Repeater {
                    model: root.temporaryPatterns

                    Rectangle {
                        id: chipPill

                        required property int index
                        required property string modelData

                        implicitWidth: chipRow.implicitWidth + Metrics.space10 + Metrics.space2
                        implicitHeight: Math.max(Metrics.targetMin, chipRow.implicitHeight) + 2 * Metrics.lineWidth
                        radius: height / 2
                        color: Theme.track
                        border.width: Metrics.lineWidth
                        border.color: Theme.line

                        Row {
                            id: chipRow

                            x: Metrics.space10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space2

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: chipPill.modelData
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }

                            IconButton {
                                id: chipRemove

                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "close"
                                iconSize: Metrics.space12
                                text: "Remove temporary pattern " + chipPill.modelData
                                onClicked: root.patternRemoved(chipPill.index)
                            }
                        }
                    }
                }
            }

            Button {
                id: clearButton

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                flat: true
                text: "Clear all"
                Accessible.name: "Clear all temporary patterns"
                onClicked: root.temporaryCleared()
            }
        }
    }

    // Bottom hairline when docked between the tab bar and the terminal panes.
    Rectangle {
        visible: root.docked
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Metrics.lineWidth
        color: Theme.line
    }
}
