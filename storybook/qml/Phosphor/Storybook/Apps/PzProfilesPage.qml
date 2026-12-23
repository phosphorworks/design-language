// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A set of saved items, and how the selected item differs from the active one. The content is
// Profiles. The differences are values, in the mono font: the old value, an arrow, the new value.
Item {
    id: root

    property string variant
    property string selected: "Gaming"

    readonly property var profiles: [
        {
            "name": "Work",
            "active": true
        },
        {
            "name": "Gaming",
            "active": false
        },
        {
            "name": "Laptop only",
            "active": false
        }
    ]
    readonly property var changes: [["Screens", "Layout of DP-1", "Wide left", "Focus"], ["Windows", "Gap between windows", "8 px", "0 px"], ["Animations", "Duration", "320 ms", "200 ms"], ["Rules", "Steam friends", "Float the window", "Open on a screen"]]

    Rectangle {
        id: list

        width: 232
        height: column.height + 2 * Metrics.space6
        radius: Metrics.radiusCard
        color: Theme.card

        Column {
            id: column

            x: Metrics.space6
            y: Metrics.space6
            width: parent.width - 2 * Metrics.space6

            Repeater {
                model: root.profiles

                ListRow {
                    required property var modelData

                    width: parent.width
                    icon: "user"
                    text: modelData.name
                    value: modelData.active ? "Active" : ""
                    selected: modelData.name === root.selected
                    onClicked: root.selected = modelData.name
                }
            }
        }
    }

    Button {
        anchors.top: list.bottom
        anchors.topMargin: Metrics.space12
        text: "Save the settings of now"
        icon.name: "plus"
    }

    Button {
        anchors.top: list.bottom
        anchors.topMargin: Metrics.space12 + Metrics.controlHeight + Metrics.space8
        flat: true
        text: "Import a profile"
    }

    Column {
        anchors.left: list.right
        anchors.leftMargin: Metrics.space20
        anchors.right: parent.right
        spacing: Metrics.space12

        SettingSection {
            text: "Changes from \"Work\""

            trailing: Text {
                text: root.changes.length
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            SettingGroup {
                width: parent.width

                Repeater {
                    model: root.changes

                    SettingRow {
                        id: change

                        required property var modelData

                        text: modelData[0] + " / " + modelData[1]

                        Row {
                            spacing: Metrics.space8

                            Text {
                                text: change.modelData[2]
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "send"
                                size: 12
                                color: Theme.muted
                            }

                            Text {
                                text: change.modelData[3]
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: Metrics.controlHeight

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space4

                Repeater {
                    model: [["sync", "Update from the settings of now"], ["edit", "Rename"], ["copy", "Duplicate"], ["layers", "Change the parent"], ["send", "Export"], ["trash", "Delete"]]

                    IconButton {
                        required property var modelData

                        iconName: modelData[0]
                        text: modelData[1]
                    }
                }
            }

            Button {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Use"
                highlighted: true
            }
        }
    }
}
