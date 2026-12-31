// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// The notifications of programs that Afterglow does not show. A rule is too long for a chip, so each one is a line of the
// section. "Add" opens a field in the last line, as in `PairList` of `Phosphor.Settings`.
Story {
    id: story

    component Part: SettingSection {
        id: part

        property var rules: ["title:\"Build finished\" and app:make", "app:\"[ng]?vim\" and not body:\"(?i)update\""]
        property string value
        property string problem
        property bool open: false
        readonly property alias field: input

        width: 640
        text: "Program notifications"

        trailing: Switch {
            checked: true
            Accessible.name: "Program notifications"
        }

        SettingGroup {
            width: parent.width

            Repeater {
                model: part.rules

                SettingRow {
                    id: rule

                    required property int index
                    required property string modelData

                    text: modelData

                    IconButton {
                        iconName: "close"
                        text: "Remove " + rule.modelData
                        onClicked: part.rules = part.rules.filter((other, i) => i !== rule.index)
                    }
                }
            }

            SettingRow {
                id: last

                text: "Blocked notifications"

                Row {
                    spacing: Metrics.space8

                    TextField {
                        id: input

                        anchors.verticalCenter: parent.verticalCenter
                        width: 320
                        height: Metrics.controlHeight
                        visible: part.open
                        font.family: Metrics.fontMono
                        text: part.value
                        errorText: part.problem
                        placeholderText: "title:\"Build finished\""
                        Accessible.name: "Add to Blocked notifications"
                        onTextEdited: part.problem = ""
                        onAccepted: add.clicked()
                        Keys.onEscapePressed: cancel.clicked()
                    }

                    IconButton {
                        id: cancel

                        anchors.verticalCenter: parent.verticalCenter
                        visible: part.open
                        iconName: "close"
                        text: "Cancel"
                        onClicked: {
                            part.open = false;
                            part.problem = "";
                            input.clear();
                        }
                    }

                    Button {
                        id: add

                        anchors.verticalCenter: parent.verticalCenter
                        text: "Add"
                        Accessible.name: "Add to Blocked notifications"
                        onClicked: {
                            if (part.problem !== "")
                                return;
                            if (part.open && input.text !== "")
                                part.rules = part.rules.concat([input.text]);
                            part.open = !part.open;
                            input.clear();
                            if (part.open)
                                input.forceActiveFocus(Qt.TabFocusReason);
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "The rules"

        Part {}
    }

    Variant {
        name: "\"Add\" opens a line for a rule"

        Part {
            id: opened

            open: true

            Timer {
                interval: 100
                running: true
                onTriggered: opened.field.forceActiveFocus(Qt.TabFocusReason)
            }
        }
    }

    Variant {
        name: "A new rule. Return or \"Add\" takes it, Escape or the cross closes the field."

        Part {
            open: true
            value: "body:\"Download complete\""
        }
    }

    Variant {
        name: "A rule with a mistake"

        Item {
            width: 640
            height: 260

            Part {
                open: true
                value: "text:finished"
                problem: "\"text\" is not a field. Use title, body, app or type"
            }
        }
    }

    Variant {
        name: "No rules"

        Part {
            rules: []
        }
    }
}
