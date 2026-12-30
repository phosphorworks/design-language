// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// A list that also takes a value of the user. The last item opens a field below the list. A value
// that is not in the list shows in the field as it is.
//
// This story draws `OwnValueList` of `Phosphor.Settings` (phosphor-components,
// `libs/phosphor-settings/qml/Phosphor/Settings/OwnValueList.qml`), because the storybook loads only
// `Phosphor.Design` and `Phosphor.Style`. Change both together.
Story {
    id: story

    component Part: SettingGroup {
        id: part

        property var options: ["Follow desktop", "Firefox", "Command…"]
        property int index: 0
        property string value
        property string problem
        property bool open: false
        readonly property alias field: input
        readonly property alias list: list

        width: 560

        SettingRow {
            text: "Open links in"

            Column {
                spacing: Metrics.space8

                ComboBox {
                    id: list

                    anchors.right: parent.right
                    model: part.options
                    currentIndex: part.index
                    Accessible.name: "Open links in"
                    onActivated: index => {
                        part.open = index === part.options.length - 1;
                        if (part.open)
                            input.forceActiveFocus(Qt.TabFocusReason);
                    }
                }

                InputField {
                    id: input

                    anchors.right: parent.right
                    width: 220
                    visible: part.open
                    text: part.value
                    errorText: part.problem
                    placeholderText: "Program and options"
                    Accessible.name: "Open links in"
                }
            }
        }
    }

    Variant {
        name: "A long list. The own value is always the last item."

        Item {
            width: 560
            height: 400

            Part {
                options: ["Follow desktop", "Brave", "Chromium", "Falkon", "Firefox", "Konqueror", "LibreWolf", "Vivaldi", "Zen Browser", "Command…"]
                index: 4
                Component.onCompleted: list.popup.open()
            }
        }
    }

    Variant {
        name: "Closed: a value of the list"

        Part {}
    }

    Variant {
        name: "\"Command…\" opens the field. Nothing changes until the user types a value."

        Part {
            id: opened

            index: 2
            open: true

            Timer {
                interval: 100
                running: true
                onTriggered: opened.field.forceActiveFocus(Qt.TabFocusReason)
            }
        }
    }

    Variant {
        name: "A value of the user. The page takes each valid text at once."

        Part {
            index: 2
            open: true
            value: "firefox --private-window"
        }
    }

    Variant {
        name: "A value that is not valid stays in the field, with the reason"

        Item {
            width: 560
            height: 150

            Part {
                index: 2
                open: true
                value: "--private-window"
                problem: "Start with a program"
            }
        }
    }
}
