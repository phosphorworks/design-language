// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The page about Facet: its version, the modules that it has and where to get help. A module has
// the settings of one app. The variant "update" shows an app that has a new release: the badge
// is at the release notes and at the module. The variant "stopped" shows a module that stopped Facet at its last
// start. The variant "refused" shows a module that is for a different version of Facet.
Column {
    id: root

    property string variant
    property var modules: ["placement", "plasmazones"]

    readonly property var parts: [
        {
            "id": "placement",
            "text": "Window placement",
            "version": "3.4.0"
        },
        {
            "id": "plasmazones",
            "text": "PlasmaZones",
            "version": "3.4.0"
        },
        {
            "id": "phosphor",
            "text": "Phosphor",
            "version": "0.3.0"
        },
        {
            "id": "lambent",
            "text": "Lambent",
            "version": "0.9.2"
        },
        {
            "id": "afterglow",
            "text": "Afterglow",
            "version": "1.6.1"
        },
        {
            "id": "mullion",
            "text": "Mullion",
            "version": "0.1.0"
        }
    ].filter(part => modules.includes(part.id))

    spacing: Metrics.gapSection

    Row {
        spacing: Metrics.space16

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "facet"
            size: 56
            color: Theme.accent
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space6

            Text {
                text: "Facet"
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textTitle
                font.weight: Metrics.weightStrong
            }

            Row {
                spacing: Metrics.space8

                Chip {
                    text: "1.0.0"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Modules"

        SettingGroup {
            width: parent.width

            Repeater {
                model: root.parts

                SettingRow {
                    id: part

                    required property int index
                    required property var modelData
                    // The last module is the example of a module that has a problem.
                    readonly property bool faulty: root.variant !== "" && root.variant !== "update" && index === root.parts.length - 1

                    text: modelData.text

                    Row {
                        spacing: Metrics.space8

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: part.faulty
                            text: root.variant === "stopped" ? "Stopped at the last start" : "For a newer version of Facet"
                            tone: root.variant === "stopped" ? "danger" : "warning"
                        }

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: part.faulty && root.variant === "stopped"
                            text: "Try again"
                            Accessible.name: "Try " + part.modelData.text + " again"
                        }

                        // A release of this app that the user did not see.
                        Badge {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.variant === "update" && part.index < 2
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !part.faulty
                            text: part.modelData.version
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)

        Repeater {
            model: [
                {
                    "text": "What is new",
                    "action": "Read"
                },
                {
                    "text": "Documentation",
                    "action": "Open"
                },
                {
                    "text": "Source code",
                    "action": "Open"
                },
                {
                    "text": "A problem with the app",
                    "action": "Make a report"
                }
            ]

            SettingRow {
                id: link

                required property int index
                required property var modelData

                text: modelData.text

                Row {
                    spacing: Metrics.space10

                    // The release notes have a release that the user did not see.
                    Badge {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.variant === "update" && link.index === 0
                    }

                    Button {
                        text: link.modelData.action
                        Accessible.name: link.modelData.text
                    }
                }
            }
        }
    }

    SettingGroup {
        width: Math.min(parent.width, Metrics.pageWidth)

        Repeater {
            model: [
                {
                    "text": "License",
                    "value": "GPL-3.0-or-later"
                },
                {
                    "text": "Qt",
                    "value": "6.11.2"
                },
                {
                    "text": "Compositor",
                    "value": root.modules.includes("phosphor") ? "Phosphor 0.3.0, Wayland" : "KWin 6.6.1, Wayland"
                }
            ]

            SettingRow {
                required property var modelData

                text: modelData.text

                Text {
                    text: parent.parent.modelData.value
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }
            }
        }
    }
}
