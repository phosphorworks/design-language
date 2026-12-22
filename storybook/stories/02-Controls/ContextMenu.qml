// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// An in-scene context menu that flips to stay inside its container bounds. It supports section
// headers, separators, icons, shortcuts, checkable items, danger actions and one submenu level.
Story {
    id: story

    readonly property var fullItems: [
        {
            "section": true,
            "label": "Selection"
        },
        {
            "id": "copy",
            "label": "Copy",
            "icon": "copy",
            "shortcut": "Ctrl+Shift+C"
        },
        {
            "id": "paste",
            "label": "Paste",
            "icon": "paste",
            "shortcut": "Ctrl+Shift+V"
        },
        {
            "id": "copyHtml",
            "label": "Copy as HTML",
            "icon": "code",
            "enabled": false
        },
        {
            "separator": true
        },
        {
            "section": true,
            "label": "Pane"
        },
        {
            "id": "split",
            "label": "Split pane",
            "icon": "panes",
            "submenu": [
                {
                    "id": "splitRight",
                    "label": "Split right",
                    "icon": "paneRight",
                    "shortcut": "Ctrl+D"
                },
                {
                    "id": "splitDown",
                    "label": "Split down",
                    "icon": "paneDown",
                    "shortcut": "Ctrl+Shift+D"
                },
                {
                    "separator": true
                },
                {
                    "id": "zoomPane",
                    "label": "Zoom pane",
                    "icon": "zoomPane",
                    "checkable": true,
                    "checked": false
                }
            ]
        },
        {
            "id": "broadcast",
            "label": "Type in all panes",
            "icon": "broadcast",
            "checkable": true,
            "checked": true
        },
        {
            "separator": true
        },
        {
            "id": "close",
            "label": "Close pane",
            "icon": "trash",
            "shortcut": "Ctrl+W",
            "danger": true
        }
    ]

    readonly property var longItems: [
        {
            "id": "one",
            "label": "Workspace 1",
            "icon": "grid"
        },
        {
            "id": "two",
            "label": "Workspace 2",
            "icon": "grid"
        },
        {
            "id": "three",
            "label": "Workspace 3",
            "icon": "grid"
        },
        {
            "id": "four",
            "label": "Workspace 4",
            "icon": "grid"
        },
        {
            "id": "five",
            "label": "Workspace 5",
            "icon": "grid"
        },
        {
            "id": "six",
            "label": "Workspace 6",
            "icon": "grid"
        },
        {
            "id": "seven",
            "label": "Workspace 7",
            "icon": "grid"
        },
        {
            "id": "eight",
            "label": "Workspace 8",
            "icon": "grid"
        }
    ]

    Variant {
        name: "Sections, icons, shortcuts, checkable, disabled, submenu and danger"

        Rectangle {
            width: 520
            height: 410
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            ContextMenu {
                anchors.fill: parent
                shown: true
                dismissOnOutsideClick: false
                minWidth: 264
                anchorX: Metrics.space16
                anchorY: Metrics.space16
                items: story.fullItems
            }
        }
    }

    Variant {
        name: "Edge flip: anchor near the bottom-right flips left and up to stay inside bounds"

        Rectangle {
            width: 420
            height: 260
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Rectangle {
                x: 392 - width / 2
                y: 236 - height / 2
                width: Metrics.space8
                height: Metrics.space8
                radius: width / 2
                color: Theme.accent
            }

            ContextMenu {
                anchors.fill: parent
                shown: true
                dismissOnOutsideClick: false
                anchorX: 392
                anchorY: 236
                items: [
                    {
                        "id": "rename",
                        "label": "Rename tab",
                        "icon": "edit"
                    },
                    {
                        "id": "duplicate",
                        "label": "Duplicate tab",
                        "icon": "tabNew"
                    },
                    {
                        "separator": true
                    },
                    {
                        "id": "close",
                        "label": "Close tab",
                        "icon": "close",
                        "danger": true
                    }
                ]
            }
        }
    }

    Variant {
        name: "Scrollable: maxHeight caps a long menu"

        Rectangle {
            width: 300
            height: 210
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            ContextMenu {
                anchors.fill: parent
                shown: true
                dismissOnOutsideClick: false
                anchorX: Metrics.space16
                anchorY: Metrics.space16
                maxHeight: 176
                items: story.longItems
            }
        }
    }

    Variant {
        name: "Interactive: right-click anywhere in the surface to open the menu"

        Rectangle {
            id: interactiveSurface

            property string lastAction: "Right-click to open"

            width: 460
            height: 280
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Label {
                anchors.centerIn: parent
                text: interactiveSurface.lastAction
                color: Theme.muted
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.RightButton
                onClicked: mouse => interactiveMenu.open(mouse.x, mouse.y)
            }

            ContextMenu {
                id: interactiveMenu

                anchors.fill: parent
                items: story.fullItems
                onTriggered: id => interactiveSurface.lastAction = "Triggered: " + id
            }
        }
    }
}
