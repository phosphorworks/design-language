// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Storybook

Story {
    Variant {
        name: "Actions, a check and a submenu"
        surface: true

        Column {
            width: 220

            MenuItem {
                width: parent.width
                text: "Library"
            }
            MenuItem {
                width: parent.width
                text: "Friends"
            }
            MenuItem {
                width: parent.width
                text: "Mute notifications"
                checkable: true
                checked: true
            }
            MenuSeparator {
                width: parent.width
            }
            MenuItem {
                width: parent.width
                text: "Quit"
            }
        }
    }

    Variant {
        name: "Icons and keys: an action that does not apply, the current entry, a setting that is on, and an entry with no icon"
        surface: true

        Column {
            width: 300

            MenuItem {
                width: parent.width
                text: "Copy"
                iconName: "copy"
                keys: ["Ctrl", "Shift", "C"]
                enabled: false
            }
            MenuItem {
                width: parent.width
                text: "Paste"
                iconName: "paste"
                keys: ["Ctrl", "Shift", "V"]
                highlighted: true
            }
            MenuItem {
                width: parent.width
                text: "Type in all panes"
                iconName: "broadcast"
                checkable: true
                checked: true
            }
            MenuSeparator {
                width: parent.width
            }
            MenuItem {
                width: parent.width
                text: "Open the settings file"
                iconSpace: true
            }
        }
    }

    Variant {
        name: "Opens from its button"

        Button {
            text: "Steam"
            onClicked: menu.open()

            Menu {
                id: menu

                y: parent.height + 6

                MenuItem {
                    text: "Library"
                }
                MenuItem {
                    text: "Store"
                }
                Menu {
                    title: "Status"

                    MenuItem {
                        text: "Online"
                        checkable: true
                        checked: true
                    }
                    MenuItem {
                        text: "Away"
                        checkable: true
                    }
                }
                MenuItem {
                    text: "Quit"
                }
            }
        }
    }
}
