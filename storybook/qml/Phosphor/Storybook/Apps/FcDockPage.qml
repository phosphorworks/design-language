// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dock and the apps, a page of the Lambent module. The dock is a surface of its own for the
// apps. The row of apps in the bar is a widget of the bar, and the Bar page adds it. The two show
// the same apps. Thus the pinned apps, the apps that show and the marks of an app are one setting
// for the two. The page decides nothing for the user: each mark has a switch. The variant "off"
// shows the page with the dock off.
Column {
    id: root

    property string variant

    readonly property bool on: variant !== "off"

    spacing: Metrics.gapSection

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Dock"
        active: root.on

        trailing: Switch {
            checked: root.on
            Accessible.name: "Dock"
        }

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Edge of the screen"

                Segmented {
                    label: "Edge of the screen"
                    options: ["Bottom", "Top", "Left", "Right"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "Bottom"
                }
            }

            SettingRow {
                text: "Size of the icons"

                Slider {
                    from: 32
                    to: 64
                    stepSize: 4
                    value: 40
                    suffix: "px"
                    Accessible.name: "Size of the icons"
                }
            }

            SettingRow {
                text: "Size below the pointer"

                Slider {
                    from: 100
                    to: 200
                    stepSize: 10
                    value: 140
                    format: value => value <= 100 ? "Off" : Math.round(value) + " %"
                    Accessible.name: "Size below the pointer"
                }
            }

            SettingRow {
                text: "Hide the dock"

                Segmented {
                    label: "Hide the dock"
                    options: ["Never", "Behind a window", "Always"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "Never"
                }
            }
        }
    }

    // The marks of an app. They are the same in the bar and in the dock, so they are one setting.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Apps"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Apps that run"

                Segmented {
                    label: "Apps that run"
                    options: ["All workspaces", "This workspace"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "All workspaces"
                }
            }

            SettingRow {
                text: "Windows of one app"

                Segmented {
                    label: "Windows of one app"
                    options: ["One icon", "An icon for each"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "One icon"
                }
            }
        }

        SettingGroup {
            width: parent.width

            Repeater {
                model: [["Name below the pointer", true], ["Dot for an app that runs", true], ["Pill for the app with the focus", true], ["Move when an app needs you", true], ["Lines between the groups", true]]

                SettingRow {
                    required property var modelData

                    text: modelData[0]

                    Switch {
                        checked: parent.parent.modelData[1]
                        Accessible.name: parent.parent.modelData[0]
                    }
                }
            }

            // The badge and its number are one setting, because the number needs the badge.
            SettingRow {
                text: "New items"

                Segmented {
                    label: "New items"
                    options: ["Off", "Badge", "Number"].map(name => ({
                                "value": name,
                                "text": name
                            }))
                    value: "Number"
                }
            }
        }
    }

    // The places of the dock, after the apps.
    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Places"
        active: root.on

        SettingGroup {
            width: parent.width

            Repeater {
                model: [["Downloads", true], ["Trash", true], ["Launcher", false]]

                SettingRow {
                    required property var modelData

                    text: modelData[0]

                    Switch {
                        checked: parent.parent.modelData[1]
                        Accessible.name: parent.parent.modelData[0] + " in the dock"
                    }
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Pinned apps"

        trailing: Button {
            text: "Pin an app"
            icon.name: "plus"
        }

        ReorderList {
            width: parent.width
            model: [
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
                }
            ]
        }
    }
}
