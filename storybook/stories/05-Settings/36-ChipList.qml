// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// A set of short words. "Add" opens a field in the last line of the chips.
//
// This story draws `ChipList` of `Phosphor.Settings` (phosphor-components,
// `libs/phosphor-settings/qml/Phosphor/Settings/ChipList.qml`), because the storybook loads only
// `Phosphor.Design` and `Phosphor.Style`. Change both together.
Story {
    id: story

    component Part: SettingGroup {
        id: part

        property var words: ["http", "https", "mailto"]
        property string value
        property string problem
        property bool open: false
        readonly property alias field: input

        width: 640

        SettingRow {
            id: row

            text: "Link types to open directly"

            Item {
                implicitWidth: flow.implicitWidth
                implicitHeight: flow.implicitHeight

                Flow {
                    id: flow

                    width: row.width * 0.6
                    spacing: Metrics.space6

                    Repeater {
                        model: part.words

                        Row {
                            id: word

                            required property int index
                            required property string modelData

                            height: Metrics.controlHeight

                            Chip {
                                anchors.verticalCenter: parent.verticalCenter
                                text: word.modelData
                            }

                            IconButton {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "close"
                                text: "Remove " + word.modelData + " from Link types to open directly"
                                onClicked: part.words = part.words.filter((other, i) => i !== word.index)
                            }
                        }
                    }

                    Row {
                        spacing: Metrics.space6

                        InputField {
                            id: input

                            anchors.verticalCenter: parent.verticalCenter
                            width: 150
                            visible: part.open
                            text: part.value
                            errorText: part.problem
                            placeholderText: "Link type"
                            Accessible.name: "Add to Link types to open directly"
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
                            Accessible.name: "Add to Link types to open directly"
                            onClicked: {
                                if (part.open && input.text !== "")
                                    part.words = part.words.concat([input.text]);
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
    }

    Variant {
        name: "Closed"

        Part {}
    }

    Variant {
        name: "\"Add\" opens the field"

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
        name: "A new word. Return or \"Add\" takes it, Escape or the cross closes the field."

        Part {
            open: true
            value: "ftp"
        }
    }

    Variant {
        name: "A word that the list has"

        Item {
            width: 640
            height: 150

            Part {
                open: true
                value: "https"
                problem: "https is in the list"
            }
        }
    }

    Variant {
        name: "A word that is not valid"

        Item {
            width: 640
            height: 150

            Part {
                open: true
                value: "my links"
                problem: "Use letters, digits, +, - and ."
            }
        }
    }

    Variant {
        name: "A long list goes on below"

        Part {
            words: ["http", "https", "mailto", "ftp", "file", "gemini", "gopher", "git", "ssh", "magnet", "matrix", "tel"]
        }
    }
}
