// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design
import Phosphor.Storybook

// A short popup list anchored below a control for completions, path segments, or an error cause.
Story {
    Variant {
        name: "Icons, checked entry and keyboard highlight"
        surface: true

        Item {
            width: 240
            height: 164

            ListPopup {
                visible: true
                keys: false
                closePolicy: T.Popup.NoAutoClose
                current: 1
                model: [
                    {
                        "text": "Documents",
                        "icon": "folder"
                    },
                    {
                        "text": "Layouts",
                        "icon": "folder",
                        "checked": true
                    },
                    {
                        "text": "Pictures",
                        "icon": "image"
                    },
                    {
                        "text": "Videos",
                        "icon": "camera"
                    }
                ]
            }
        }
    }

    Variant {
        name: "Plain string list capped to 3 visible rows"
        surface: true

        Item {
            width: 240
            height: 132

            ListPopup {
                visible: true
                keys: false
                closePolicy: T.Popup.NoAutoClose
                rows: 3
                current: 0
                model: ["coding.json", "focus.json", "priority.json", "studio.json", "ultrawide.json"]
            }
        }
    }

    Variant {
        name: "Error message mode replaces the list"
        surface: true

        Item {
            width: 340
            height: 64

            ListPopup {
                visible: true
                keys: false
                closePolicy: T.Popup.NoAutoClose
                message: "No folder named Projekts exists in /home/alex"
            }
        }
    }
}
