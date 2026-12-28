// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The menu of each text field. The right button and the menu key open it. The states are drawn in
// their place, because an open popup closes the others and takes the focus. The fields at the end
// open the menu of the design itself.
Story {
    id: story

    function entries(off: list<string>): var {
        const entry = (text, keys, current) => ({
                    text: text,
                    keys: keys,
                    off: off.includes(text),
                    current: current === true
                });
        return [entry("Undo", ["Ctrl", "Z"], true), entry("Redo", ["Ctrl", "Shift", "Z"]),
            {
                line: true
            },
            entry("Cut", ["Ctrl", "X"]), entry("Copy", ["Ctrl", "C"]), entry("Paste", ["Ctrl", "V"]), entry("Delete", ["Del"]),
            {
                line: true
            },
            entry("Select all", ["Ctrl", "A"])];
    }

    component Shown: Column {
        id: pane

        property alias echoMode: field.echoMode
        property alias readOnly: field.readOnly
        property list<string> off: []

        spacing: Metrics.space4

        TextField {
            id: field

            width: 300
            text: "phosphor"
            Component.onCompleted: selectAll()
        }

        OpenMenu {
            entries: story.entries(pane.off)
            iconSpace: false
            minimumWidth: 0
        }
    }

    Variant {
        name: "Selected text"

        Shown {
            off: ["Redo"]
        }
    }

    Variant {
        name: "Password: Cut and Copy stay dim"

        Shown {
            echoMode: TextInput.Password
            off: ["Redo", "Cut", "Copy"]
        }
    }

    Variant {
        name: "Text that the user can only read"

        Shown {
            readOnly: true
            off: ["Undo", "Redo", "Cut", "Paste", "Delete"]
        }
    }

    Variant {
        name: "Beside a context menu of the shell: both have one look"

        Row {
            spacing: Metrics.space16

            OpenMenu {
                entries: story.entries(["Redo"])
                iconSpace: false
                minimumWidth: 0
            }

            Item {
                width: 260
                height: 320

                ContextMenu {
                    anchors.fill: parent
                    shown: true
                    dismissOnOutsideClick: false
                    items: story.entries(["Redo"]).map(entry => entry.line ? {
                            separator: true
                        } : {
                            label: entry.text,
                            shortcut: entry.keys.join("+"),
                            enabled: !entry.off
                        })
                    Component.onCompleted: currentIndex = 0
                }
            }
        }
    }

    Variant {
        name: "Interactive: right-click a field to open its menu"

        Column {
            spacing: Metrics.space12

            TextField {
                width: 300
                text: "Main and stack"
            }
            SearchField {
                width: 300
            }
            TextField {
                width: 300
                echoMode: TextInput.Password
                text: "phosphor"
            }
        }
    }
}
