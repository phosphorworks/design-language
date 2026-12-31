// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dock and the apps, a page of the Lambent module. The dock is a surface of its own for the
// apps. The row of apps in the bar is a widget of the bar, and the Bar page adds it. The two show
// the same apps. Thus the pinned apps, the apps that show and the marks of an app are one
// setting for the two. The variant "on" shows the page with the dock on.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    readonly property var pinnedApps: [
        {
            "id": "afterglow",
            "text": "Afterglow",
            "icon": "terminal"
        },
        {
            "id": "firefox",
            "text": "Firefox",
            "icon": "globe"
        },
        {
            "id": "files",
            "text": "Files",
            "icon": "folder"
        },
        {
            "id": "messages",
            "text": "Messages",
            "icon": "chat"
        },
        {
            "id": "paint",
            "text": "Paint (not installed)",
            "icon": "window"
        }
    ]
    readonly property var otherApps: [
        {
            "id": "calculator",
            "text": "Calculator",
            "icon": "window"
        },
        {
            "id": "calendar",
            "text": "Calendar",
            "icon": "window"
        },
        {
            "id": "mail",
            "text": "Mail",
            "icon": "chat"
        },
        {
            "id": "music",
            "text": "Music",
            "icon": "music"
        },
        {
            "id": "notes",
            "text": "Notes",
            "icon": "edit"
        },
        {
            "id": "photos",
            "text": "Photos",
            "icon": "window"
        },
        {
            "id": "settings",
            "text": "Settings",
            "icon": "settings"
        },
        {
            "id": "videos",
            "text": "Videos",
            "icon": "window"
        }
    ]

    spacing: Metrics.gapSection

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "dock"
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Pinned apps"

        trailing: Button {
            id: pin

            text: "Pin app"
            onClicked: {
                menu.open(content.width, 0, root.otherApps.map(app => ({
                            "id": app.id,
                            "label": app.text,
                            "icon": app.icon
                        })));
                menu.currentIndex = 0;
            }
        }

        // Each app has a button that removes it, as a widget of the bar has. An app that is no longer installed keeps its
        // row. The apps of the story do not change.
        Item {
            id: content

            width: parent.width
            height: Math.max(list.implicitHeight, menu.visible ? Math.min(menu.maxHeight, menu.items.length * (Metrics.controlHeight + Metrics.space6) + 2 * Metrics.space6) : 0)

            ReorderList {
                id: list

                width: parent.width - buttons.width - Metrics.space8
                model: root.pinnedApps
            }

            Column {
                id: buttons

                anchors.right: parent.right

                Repeater {
                    model: list.model

                    Item {
                        id: action

                        required property var modelData

                        width: remove.width
                        height: Metrics.listRowHeight

                        IconButton {
                            id: remove

                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Remove " + action.modelData.text + " from the pinned apps"
                        }
                    }
                }
            }

            // The installed apps that are not pinned, in the order of their names. A longer list scrolls.
            ContextMenu {
                id: menu

                anchors.fill: parent
                z: 1
                accessibleName: pin.text
                maxHeight: 10 * (Metrics.controlHeight + Metrics.space6) + 2 * Metrics.space6
                onActiveFocusChanged: if (!activeFocus)
                    shown = false
                onClosed: Qt.callLater(() => pin.forceActiveFocus(Qt.OtherFocusReason))
            }
        }
    }
}
