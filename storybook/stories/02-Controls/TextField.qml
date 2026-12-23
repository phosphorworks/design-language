// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Storybook

Story {
    Variant {
        name: "Empty"

        TextField {
            width: 260
            placeholderText: "Search"
        }
    }

    Variant {
        name: "Filled"

        TextField {
            width: 260
            text: "Main and stack"
        }
    }

    Variant {
        name: "Password"

        TextField {
            width: 260
            echoMode: TextInput.Password
            text: "phosphor"
        }
    }

    Variant {
        name: "Disabled"

        TextField {
            width: 260
            placeholderText: "Search"
            enabled: false
        }
    }

    Variant {
        name: "A value that is not valid: the field keeps the text and tells the cause"

        Item {
            width: 320
            height: 90

            TextField {
                width: 300
                text: "/home/sam/Projekts"
                errorText: "/home/sam has no folder Projekts"
            }
        }
    }

    Variant {
        name: "The values that complete the text. Down moves in the list, and Tab takes a value."

        Item {
            width: 320
            height: 170

            TextField {
                width: 300
                text: "/home/sam/P"
                completions: ["Pictures", "Projects", "Public"].map(name => ({
                            "text": name,
                            "icon": "folder"
                        }))
                completionIndex: 0
                onCompletionPicked: index => {
                    text = "/home/sam/" + completions[index].text + "/";
                    completions = [];
                }
            }
        }
    }
}
