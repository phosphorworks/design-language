// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// InputField is the Phosphor.Design single-line field that Phosphor.Style.TextField mirrors.
// Components inside Phosphor.Design use InputField directly so the module does not import
// QtQuick.Controls.
Story {
    Variant {
        name: "Empty"
        surface: true

        InputField {
            width: 260
            placeholderText: "Folder name"
        }
    }

    Variant {
        name: "Filled"
        surface: true

        InputField {
            width: 260
            text: "screenshots"
        }
    }

    Variant {
        name: "Disabled"
        surface: true

        InputField {
            width: 260
            text: "Read only path"
            enabled: false
        }
    }

    Variant {
        name: "Validation error: keeps the text and opens a danger popup below"
        surface: true

        Item {
            width: 320
            height: 92

            InputField {
                width: 300
                text: "bad/name"
                errorText: "Folder name cannot contain path separators"
            }
        }
    }

    Variant {
        name: "Completions: arrow keys move the selection and Tab accepts"
        surface: true

        Item {
            width: 320
            height: 170

            InputField {
                width: 300
                text: "/home/alex/D"
                completions: [
                    {
                        "text": "Desktop",
                        "icon": "screen"
                    },
                    {
                        "text": "Documents",
                        "icon": "folder"
                    },
                    {
                        "text": "Downloads",
                        "icon": "download"
                    }
                ]
                completionIndex: 1
                onCompletionPicked: index => {
                    text = "/home/alex/" + completions[index].text + "/";
                    completions = [];
                }
            }
        }
    }
}
