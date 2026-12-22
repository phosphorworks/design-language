// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// Explanations live in a ToolTip rather than as subtitles on the surface. Phosphor.Style draws
// ToolTip on Theme.track with plain text.
Story {
    Variant {
        name: "Visible tooltip above its control"
        surface: true

        Item {
            width: 260
            height: 88

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                text: "Sync layout"

                ToolTip {
                    visible: true
                    closePolicy: Popup.NoAutoClose
                    text: "Write the layout to every monitor"
                }
            }
        }
    }

    Variant {
        name: "Wrapped multi-line tooltip"
        surface: true

        Item {
            width: 280
            height: 104

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                text: "Glass material"

                ToolTip {
                    visible: true
                    closePolicy: Popup.NoAutoClose
                    width: 230
                    x: (parent.width - width) / 2
                    text: "The compositor blurs the wallpaper behind the bar and keeps text readable."
                }
            }
        }
    }

    Variant {
        name: "Interactive: hover the button to open the tooltip"
        surface: true

        Item {
            width: 260
            height: 88

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                text: "Hover me"
                ToolTip.visible: hovered
                ToolTip.delay: 250
                ToolTip.text: "Shortcut: Ctrl+Shift+P"
            }
        }
    }
}
