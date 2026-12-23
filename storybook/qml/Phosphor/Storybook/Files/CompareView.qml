// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The comparison of the two folders. One row is one name, with the left file, the right file and,
// between them, what the synchronization does with the pair.
//
// The mark between the two files is the action, and it is a drawing. An arrow goes to the side
// that gets the file. Two lines are files that are the same. A warning is a pair that changed at
// the two sides. The user changes the action of a row with a press of its mark. A file that a side
// does not have is an empty place.
Item {
    id: root

    property var entries: FilesSamples.differences
    property string leftName: "Projects"
    property string rightName: "Backup"
    // "all", "different", "left" or "right"
    property string show: "all"

    readonly property var shown: entries.filter(entry => show === "all" || (show === "different" && entry.state !== "same") || (show === "left" && entry.state === "left") || (show === "right" && entry.state === "right"))
    readonly property int toRight: entries.filter(entry => entry.state === "newer" || entry.state === "left").length
    readonly property int toLeft: entries.filter(entry => entry.state === "older" || entry.state === "right").length
    readonly property int unsure: entries.filter(entry => entry.state === "differs").length
    readonly property real side: Math.floor((width - gutter) / 2)
    readonly property real gutter: 56

    function mark(state: string): string {
        return state === "newer" || state === "left" ? "arrowRight" : state === "older" || state === "right" ? "arrowLeft" : state === "differs" ? "warning" : "";
    }

    Item {
        id: head

        width: parent.width
        height: Metrics.controlHeight

        Segmented {
            anchors.verticalCenter: parent.verticalCenter
            label: "Rows of the comparison"
            options: [
                {
                    "value": "all",
                    "text": "All"
                },
                {
                    "value": "different",
                    "text": "Different"
                },
                {
                    "value": "left",
                    "text": "Only left"
                },
                {
                    "value": "right",
                    "text": "Only right"
                }
            ]
            value: root.show
            onPicked: value => root.show = value
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Compare the content"
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightBody
            }

            Switch {
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: "Compare the content of the files"
            }
        }
    }

    Rectangle {
        anchors.top: head.bottom
        anchors.topMargin: Metrics.space8
        anchors.bottom: foot.top
        anchors.bottomMargin: Metrics.space8
        width: parent.width
        radius: Metrics.radiusCard
        color: Theme.card
        border.width: Metrics.lineWidth
        border.color: Theme.line
        clip: true

        // The names of the two folders.
        Item {
            id: names

            width: parent.width
            height: Metrics.controlHeight

            Repeater {
                model: [root.leftName, root.rightName]

                Text {
                    required property int index
                    required property string modelData

                    x: index === 0 ? Metrics.space16 : root.side + root.gutter + Metrics.space16
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightStrong
                }
            }
        }

        Column {
            anchors.top: names.bottom
            width: parent.width

            Repeater {
                model: root.shown

                Item {
                    id: pair

                    required property var modelData
                    readonly property bool same: modelData.state === "same"

                    width: parent.width
                    height: Metrics.controlHeight - Metrics.space2

                    Repeater {
                        model: [pair.modelData.left, pair.modelData.right]

                        Item {
                            id: cell

                            required property int index
                            required property string modelData
                            readonly property bool here: modelData !== ""

                            x: index === 0 ? Metrics.space8 : root.side + root.gutter + Metrics.space8
                            width: root.side - 2 * Metrics.space8
                            height: parent.height
                            opacity: pair.same ? 0.5 : 1

                            // A side with no file has an empty place, so that the rows stay in
                            // line.
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: Metrics.space2
                                visible: !cell.here
                                radius: Metrics.radiusInner
                                color: Theme.field
                                opacity: 0.5
                            }

                            Icon {
                                id: kind

                                x: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                visible: cell.here
                                name: FilesSamples.icon(pair.modelData.kind)
                                size: Metrics.iconSmall
                                color: pair.modelData.kind === "folder" ? Theme.text : Theme.muted
                            }

                            Text {
                                anchors.left: kind.right
                                anchors.leftMargin: Metrics.space8
                                anchors.right: value.left
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                visible: cell.here
                                elide: Text.ElideMiddle
                                text: pair.modelData.name
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightBody
                            }

                            Text {
                                id: value

                                anchors.right: parent.right
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                text: cell.modelData
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }

                    // The action of the pair.
                    Item {
                        x: root.side
                        width: root.gutter
                        height: parent.height

                        Icon {
                            anchors.centerIn: parent
                            visible: !pair.same
                            name: root.mark(pair.modelData.state)
                            size: Metrics.iconSmall
                            color: pair.modelData.state === "differs" ? Theme.warning : Theme.accent
                        }

                        Column {
                            anchors.centerIn: parent
                            visible: pair.same
                            spacing: Metrics.space2 + 1

                            Repeater {
                                model: 2

                                Rectangle {
                                    width: Metrics.space10
                                    height: Metrics.lineWidth + 0.5
                                    radius: height / 2
                                    color: Theme.muted
                                }
                            }
                        }
                    }
                }
            }
        }

        Loader {
            anchors.fill: parent
            anchors.topMargin: names.height
            active: root.shown.length === 0

            sourceComponent: EmptyState {
                iconName: "check"
                text: "No differences"
            }
        }
    }

    // What the synchronization does, as numbers with the same marks, and the one button.
    Item {
        id: foot

        anchors.bottom: parent.bottom
        width: parent.width
        height: Metrics.controlHeight

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space16

            Repeater {
                model: [["arrowRight", root.toRight, Theme.accent], ["arrowLeft", root.toLeft, Theme.accent], ["warning", root.unsure, Theme.warning]]

                Row {
                    id: sum

                    required property var modelData

                    anchors.verticalCenter: parent.verticalCenter
                    visible: modelData[1] > 0
                    spacing: Metrics.space6

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: sum.modelData[0]
                        size: Metrics.iconSmall
                        color: sum.modelData[2]
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: sum.modelData[1]
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.gap

            Button {
                flat: true
                text: "Close"
            }

            // A pair that changed at the two sides has no action, so the button waits for the
            // user to give each such pair a direction.
            Button {
                highlighted: enabled
                enabled: root.unsure === 0 && root.toRight + root.toLeft > 0
                text: "Synchronize"
            }
        }
    }
}
