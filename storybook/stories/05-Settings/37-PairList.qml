// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// Names with a value. "Add" opens two fields in the last row.
//
// This story draws `PairList` of `Phosphor.Settings` (phosphor-components,
// `libs/phosphor-settings/qml/Phosphor/Settings/PairList.qml`), because the storybook loads only
// `Phosphor.Design` and `Phosphor.Style`. Change both together.
Story {
    id: story

    component Part: SettingSection {
        id: part

        property var pairs: ["EDITOR = nano", "PAGER = less"]
        property string key
        property string value
        property string problem
        property bool open: false
        readonly property alias field: input

        width: 640
        text: "Environment variables"

        SettingGroup {
            width: part.width

            Repeater {
                model: part.pairs

                SettingRow {
                    id: pair

                    required property int index
                    required property string modelData

                    text: modelData

                    IconButton {
                        iconName: "close"
                        text: "Remove " + pair.modelData.split(" ")[0]
                        onClicked: part.pairs = part.pairs.filter((other, i) => i !== pair.index)
                    }
                }
            }

            SettingRow {
                text: "Add variable"

                Row {
                    spacing: Metrics.space8

                    InputField {
                        id: input

                        anchors.verticalCenter: parent.verticalCenter
                        width: 150
                        visible: part.open
                        text: part.key
                        errorText: part.problem
                        placeholderText: "Name"
                        Accessible.name: "Name"
                    }

                    InputField {
                        id: valueInput

                        anchors.verticalCenter: parent.verticalCenter
                        width: 150
                        visible: part.open
                        text: part.value
                        placeholderText: "Value"
                        Accessible.name: "Value"
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: part.open
                        iconName: "close"
                        text: "Cancel"
                        onClicked: part.open = false
                    }

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Add"
                        Accessible.name: "Add variable"
                        onClicked: {
                            if (part.open && input.text !== "")
                                part.pairs = part.pairs.concat([input.text + " = " + valueInput.text]);
                            part.open = !part.open;
                            input.clear();
                            valueInput.clear();
                            if (part.open)
                                input.forceActiveFocus(Qt.TabFocusReason);
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "Closed"

        Part {}
    }

    Variant {
        name: "\"Add\" opens the fields"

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
        name: "A new pair. Return or \"Add\" takes it, Escape or the cross closes the fields."

        Part {
            open: true
            key: "LESS"
            value: "-R --mouse"
        }
    }

    Variant {
        name: "A name that the list has"

        Item {
            width: 640
            height: 250

            Part {
                open: true
                key: "PAGER"
                value: "more"
                problem: "PAGER is in the list"
            }
        }
    }

    Variant {
        name: "A name that is not valid"

        Item {
            width: 640
            height: 250

            Part {
                open: true
                key: "my name"
                problem: "Use letters, digits and _"
            }
        }
    }

    Variant {
        name: "A long list and a long value"

        Part {
            pairs: ["BROWSER = firefox", "EDITOR = nano", "LANG = en_US.UTF-8", "LESS = -R --mouse", "LS_COLORS = rs=0:di=01;34:ln=01;36:mh=00:pi=40;33:so=01;35:do=01;35:bd=40;33;01:cd=40;33;01", "MANPAGER = less", "PAGER = less", "VISUAL = nano"]
        }
    }
}
