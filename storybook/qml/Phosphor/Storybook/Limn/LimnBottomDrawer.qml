// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Bottom tool drawer of the Limn editor. `activeTab` selects "problems", "output" or "terminal".
Rectangle {
    id: root

    property string activeTab: "problems"

    readonly property int _headerHeight: Metrics.controlHeight + Metrics.space6

    radius: Metrics.radiusCard
    color: Theme.sidebar
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // Tab strip header.
    Item {
        id: drawerHeader

        width: parent.width
        height: root._headerHeight

        Row {
            anchors.left: parent.left
            anchors.leftMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space4

            Repeater {
                model: [
                    {
                        "id": "problems",
                        "label": "Problems",
                        "count": 3
                    },
                    {
                        "id": "output",
                        "label": "Output",
                        "count": 0
                    },
                    {
                        "id": "terminal",
                        "label": "Terminal",
                        "count": 0
                    }
                ]

                Rectangle {
                    id: tabChip

                    required property var modelData
                    readonly property bool selected: root.activeTab === modelData.id

                    width: tabRow.implicitWidth + 2 * Metrics.space10
                    height: Metrics.controlHeight - Metrics.space4
                    radius: Metrics.radiusInner
                    color: selected ? Theme.selected : "transparent"

                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.label
                    Accessible.selected: selected

                    Row {
                        id: tabRow

                        anchors.centerIn: parent
                        spacing: Metrics.space6

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: tabChip.modelData.label
                            textFormat: Text.PlainText
                            color: tabChip.selected ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: tabChip.selected ? Metrics.weightStrong : Metrics.weightBody
                        }

                        Badge {
                            visible: tabChip.modelData.count > 0
                            anchors.verticalCenter: parent.verticalCenter
                            count: tabChip.modelData.count
                        }
                    }
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space6
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space2

            IconButton {
                iconName: "chevronUp"
                text: "Maximize drawer"
            }

            IconButton {
                iconName: "close"
                text: "Close drawer"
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

    // Problems list.
    Column {
        visible: root.activeTab === "problems"
        x: Metrics.space8
        y: drawerHeader.height + Metrics.space6
        width: parent.width - 2 * Metrics.space8
        spacing: Metrics.space2

        Repeater {
            model: LimnSamples.problemsList

            Rectangle {
                id: probRow

                required property var modelData
                readonly property string severity: modelData.severity
                readonly property bool isActive: modelData.active === true

                width: parent.width
                height: Metrics.navRowHeight
                radius: Metrics.radiusInner
                color: isActive ? Theme.selected : "transparent"

                Icon {
                    id: sevIcon

                    x: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    name: probRow.severity === "error" ? "error" : probRow.severity === "warning" ? "warning" : "info"
                    size: Metrics.iconSmall
                    color: probRow.severity === "error" ? Theme.danger : probRow.severity === "warning" ? Theme.warning : Theme.accent
                }

                Text {
                    anchors.left: sevIcon.right
                    anchors.leftMargin: Metrics.space8
                    anchors.right: probMeta.left
                    anchors.rightMargin: Metrics.space12
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: probRow.modelData.message
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: probRow.isActive ? Metrics.weightStrong : Metrics.weightBody
                }

                Row {
                    id: probMeta

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: probRow.modelData.code
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: probRow.modelData.file + ":" + probRow.modelData.location
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrongMono
                    }
                }
            }
        }
    }

    // Build output log.
    Column {
        visible: root.activeTab === "output"
        x: Metrics.space12
        y: drawerHeader.height + Metrics.space8
        width: parent.width - 2 * Metrics.space12
        spacing: Metrics.space4

        Repeater {
            model: LimnSamples.outputLines

            Text {
                required property var modelData

                width: parent.width
                elide: Text.ElideRight
                text: modelData.text
                textFormat: Text.PlainText
                color: modelData.role === "error" ? Theme.danger : modelData.role === "warning" ? Theme.warning : Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: modelData.role === "error" ? Metrics.weightStrongMono : Metrics.weightBody
            }
        }
    }

    // Integrated terminal panel.
    Column {
        visible: root.activeTab === "terminal"
        x: Metrics.space12
        y: drawerHeader.height + Metrics.space8
        width: parent.width - 2 * Metrics.space12
        spacing: Metrics.space4

        Repeater {
            model: LimnSamples.terminalLines

            Row {
                id: termRow

                required property var modelData

                spacing: 0

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: termRow.modelData.prefix
                    textFormat: Text.PlainText
                    color: termRow.modelData.prefixRole === "success" ? Theme.success : Theme.accent
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightStrongMono
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: termRow.modelData.text
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightBody
                }

                Rectangle {
                    visible: termRow.modelData.caret === true
                    anchors.verticalCenter: parent.verticalCenter
                    width: Metrics.space6
                    height: Metrics.lineCaption
                    radius: 1
                    color: Theme.focus
                }
            }
        }
    }
}
