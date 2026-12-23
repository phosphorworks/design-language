// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A list at the left and the editor of the selected item at the right. The content is Rules.
Item {
    id: root

    property string variant

    implicitHeight: rules.length > 0 ? editor.y + editor.height : 0

    readonly property var rules: variant === "empty" ? [] : [
        {
            "name": "Steam friends",
            "action": "Float window"
        },
        {
            "name": "Terminals",
            "action": "Snap to zone"
        },
        {
            "name": "Video calls",
            "action": "Open on monitor"
        },
        {
            "name": "Picture in picture",
            "action": "Exclude"
        }
    ]

    InlineMessage {
        id: changed

        width: parent.width
        visible: root.variant === "disk"
        kind: "warning"
        text: "The rules changed on disk while you were editing. Saving now will overwrite those changes. Review your edits before saving, or discard them to reload."

        Button {
            text: "Discard and reload"
        }
    }

    Rectangle {
        id: list

        y: changed.visible ? changed.height + Metrics.space20 : 0
        width: 250
        height: parent.height - y - Metrics.pageMargin
        radius: Metrics.radiusCard
        color: Theme.card
        visible: root.rules.length > 0

        SearchField {
            id: search

            x: Metrics.space12
            y: Metrics.space12
            width: parent.width - 2 * Metrics.space12
            placeholderText: "Search rules…"
        }

        Segmented {
            id: filter

            anchors.top: search.bottom
            anchors.topMargin: Metrics.space8
            x: Metrics.space12
            label: "Filter Rules"
            options: [
                {
                    "value": "all",
                    "text": "All"
                },
                {
                    "value": "active",
                    "text": "Active"
                },
                {
                    "value": "system",
                    "text": "System"
                }
            ]
            value: "all"
        }

        // The first rule in the list has the highest priority. The user drags a rule to move it.
        Column {
            x: Metrics.space6
            anchors.top: filter.bottom
            anchors.topMargin: Metrics.space8
            width: parent.width - 2 * Metrics.space6

            Repeater {
                model: root.rules

                ListRow {
                    required property int index
                    required property var modelData

                    width: parent.width
                    text: modelData.name
                    value: modelData.action
                    selected: index === 0
                }
            }
        }

        Button {
            x: Metrics.space12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Metrics.space12
            text: "Add rule"
            icon.name: "plus"
        }
    }

    // One condition: a property of the window, how to compare it, and the value.
    component Condition: Item {
        property string field
        property string operation: "is"
        property string value
        property bool choice: false

        width: parent.width
        height: 40

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8

            ComboBox {
                width: 130
                model: [parent.parent.field]
                Accessible.name: "Property"
            }

            ComboBox {
                width: 112
                model: [parent.parent.operation]
                Accessible.name: "Comparison"
            }

            TextField {
                visible: !parent.parent.choice
                height: Metrics.controlHeight
                width: parent.parent.width - 130 - 112 - Metrics.controlHeight - 3 * Metrics.space8
                text: parent.parent.value
                Accessible.name: "Value"
            }

            ComboBox {
                visible: parent.parent.choice
                width: parent.parent.width - 130 - 112 - Metrics.controlHeight - 3 * Metrics.space8
                model: [parent.parent.value]
                Accessible.name: "Value"
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "close"
                text: "Remove the condition"
            }
        }
    }

    // A group of conditions. The line at the left shows which conditions are in the group.
    component ConditionGroup: Column {
        property string mode: "all"
        default property alias conditions: inner.data

        width: parent.width

        Item {
            width: parent.width
            height: 40

            Segmented {
                anchors.verticalCenter: parent.verticalCenter
                label: "The conditions that must be true"
                options: [
                    {
                        "value": "all",
                        "text": "All"
                    },
                    {
                        "value": "any",
                        "text": "Any"
                    },
                    {
                        "value": "none",
                        "text": "None"
                    }
                ]
                value: parent.parent.mode
            }
        }

        Item {
            width: parent.width
            height: inner.height

            Rectangle {
                x: Metrics.space6
                width: 2
                height: parent.height
                radius: 1
                color: Theme.line
            }

            Column {
                id: inner

                x: Metrics.space20
                width: parent.width - x
            }
        }
    }

    Column {
        id: editor

        anchors.top: list.top
        anchors.left: list.right
        anchors.leftMargin: Metrics.space20
        anchors.right: parent.right
        visible: root.rules.length > 0
        spacing: Metrics.space20

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Name"

                Row {
                    spacing: Metrics.space12

                    TextField {
                        height: Metrics.controlHeight
                        width: 220
                        text: "Steam friends"
                        Accessible.name: "Name"
                    }

                    Switch {
                        anchors.verticalCenter: parent.verticalCenter
                        checked: true
                        Accessible.name: "The rule is on"
                    }
                }
            }

            SettingRow {
                text: "Priority"

                SpinBox {
                    from: 0
                    to: 100000
                    value: 400
                    Accessible.name: "Priority"
                }
            }
        }

        SettingSection {
            text: "When"

            Rectangle {
                width: parent.width
                height: when.height + 2 * Metrics.space12
                radius: Metrics.radiusCard
                color: Theme.card

                Column {
                    id: when

                    x: Metrics.padCard
                    y: Metrics.space12
                    width: parent.width - 2 * Metrics.padCard

                    ConditionGroup {
                        mode: "all"

                        Condition {
                            field: "Application"
                            value: "steam"
                        }

                        ConditionGroup {
                            mode: "any"

                            Condition {
                                field: "Title"
                                operation: "contains"
                                value: "Friends List"
                            }

                            Condition {
                                field: "Window type"
                                value: "Utility"
                                choice: true
                            }
                        }

                        Row {
                            height: 40
                            spacing: Metrics.space8

                            Button {
                                anchors.verticalCenter: parent.verticalCenter
                                flat: true
                                text: "Add condition"
                            }

                            Button {
                                anchors.verticalCenter: parent.verticalCenter
                                flat: true
                                text: "Add group"
                            }
                        }
                    }
                }
            }
        }

        SettingSection {
            text: "Then"

            Rectangle {
                width: parent.width
                height: then.height + 2 * Metrics.space12
                radius: Metrics.radiusCard
                color: Theme.card

                Column {
                    id: then

                    x: Metrics.padCard
                    y: Metrics.space12
                    width: parent.width - 2 * Metrics.padCard

                    Item {
                        width: parent.width
                        height: 40

                        ComboBox {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 200
                            model: ["Float window"]
                            Accessible.name: "Action"
                        }

                        IconButton {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Remove the action"
                        }
                    }

                    Item {
                        width: parent.width
                        height: 40

                        ComboBox {
                            id: action

                            anchors.verticalCenter: parent.verticalCenter
                            width: 200
                            model: ["Border color"]
                            Accessible.name: "Action"
                        }

                        ColorButton {
                            anchors.left: action.right
                            anchors.leftMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            // The color that the sample rule sets. It is content, so it names a
                            // brand color.
                            color: Theme.purple
                        }

                        IconButton {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Remove the action"
                        }
                    }

                    Item {
                        width: parent.width
                        height: 40

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            flat: true
                            text: "Add action"
                        }
                    }
                }
            }
        }
    }

    EmptyState {
        anchors.fill: parent
        anchors.bottomMargin: Metrics.pageMargin
        visible: root.rules.length === 0
        iconName: "edit"
        text: "No rules yet"

        Button {
            text: "Add rule"
            highlighted: true
        }
    }

    Dialog {
        anchors.centerIn: parent
        width: 380
        visible: root.variant === "delete"
        dim: false
        closePolicy: Popup.NoAutoClose
        title: "Delete the rule Steam friends?"

        footer: DialogButtonBox {
            Button {
                text: "Cancel"
                DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
            }

            Button {
                text: "Delete"
                DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
            }
        }
    }
}
