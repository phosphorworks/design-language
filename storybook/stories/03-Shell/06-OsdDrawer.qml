// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// Transient drawer panels that open from the bar: on-screen displays for hardware keys and
// toast cards for arriving notifications.
Story {
    Variant {
        name: "OSD volume meter"

        PanelFrame {
            OsdPanel {
                icon: "volume"
                value: 0.64
            }
        }
    }

    Variant {
        name: "OSD muted volume"

        PanelFrame {
            OsdPanel {
                icon: "volumeMute"
                value: 0
                muted: true
            }
        }
    }

    Variant {
        name: "OSD display brightness and keyboard backlight"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    icon: "sun"
                    value: 0.8
                }
            }

            PanelFrame {
                OsdPanel {
                    icon: "keyboard"
                    value: 0.5
                }
            }
        }
    }

    Variant {
        name: "OSD microphone level, and a microphone that is off"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    icon: "microphone"
                    value: 0.64
                }
            }

            PanelFrame {
                OsdPanel {
                    icon: "micOff"
                    value: 0
                    muted: true
                }
            }
        }
    }

    Variant {
        name: "OSD stateful keys: microphone and Caps Lock"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    icon: "micOff"
                    text: "Microphone"
                    on: false
                }
            }

            PanelFrame {
                OsdPanel {
                    icon: "microphone"
                    text: "Microphone"
                    on: true
                }
            }

            PanelFrame {
                OsdPanel {
                    icon: "capsLock"
                    text: "Caps Lock"
                    on: true
                    chipTone: "warning"
                }
            }
        }
    }

    Variant {
        name: "OSD power profile and media feedback"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    width: 280
                    icon: "bolt"
                    text: "Power profile"
                    chipText: "Performance"
                    chipTone: "accent"
                }
            }

            PanelFrame {
                OsdPanel {
                    width: 280
                    icon: "leaf"
                    text: "Power profile"
                    chipText: "Power saver"
                    chipTone: "success"
                }
            }

            PanelFrame {
                OsdPanel {
                    width: 280
                    icon: "music"
                    text: "Halcyon"
                    subtext: "Orbital"
                    stateName: "playing"
                }
            }
        }
    }

    Variant {
        name: "OSD message: an icon and a line of text"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    width: 280
                    icon: "camera"
                    text: "Screenshot saved"
                    stateName: ""
                }
            }

            PanelFrame {
                OsdPanel {
                    width: 280
                    icon: "screen"
                    text: "The second monitor shows the same picture"
                    stateName: ""
                }
            }
        }
    }

    Variant {
        name: "Toast drawer card: normal arrival with timeout progress"

        PanelFrame {
            ToastDrawerCard {
                icon: "chat"
                title: "Maya"
                body: "The drawer layout matches the bar edge now."
                time: "now"
                timeoutProgress: 0.68
            }
        }
    }

    Variant {
        name: "Toast drawer card: a message of the system has up to three lines of text, and a button when the text is longer. A popup of an app has one line"

        Grid {
            columns: 2
            spacing: Metrics.gapSection

            Repeater {
                model: [
                    {
                        "body": "idle.json: the file is empty. Keeping the current settings.",
                        "fromSystem": true
                    },
                    {
                        "icon": "chat",
                        "title": "Maya",
                        "body": "The drawer layout matches the bar edge now. I also moved the clock and the two buttons beside it."
                    },
                    {
                        "body": "config.json: in the key binding \"Super+Foo\", combo is not a key combination. Leaving it out.",
                        "fromSystem": true
                    },
                    {
                        "body": "appearance.json: trayOrder must be a list of different tray icons, such as \"id:Example\", 256 at most. A name has at most 512 characters. Keeping the current value.",
                        "fromSystem": true
                    }
                ]

                PanelFrame {
                    required property var modelData

                    ToastDrawerCard {
                        icon: modelData.icon ?? "bell"
                        title: modelData.title ?? "Mistake in a settings file"
                        body: modelData.body
                        fromSystem: modelData.fromSystem === true
                        timeoutProgress: 0.68
                    }
                }
            }
        }
    }

    Variant {
        name: "Toast drawer card: critical alert with action buttons"

        PanelFrame {
            ToastDrawerCard {
                urgency: "critical"
                title: "Battery at 8%"
                body: "Connect a charger or switch to Power saver."
                time: "now"
                actions: ["Use Power saver", "Dismiss"]
            }
        }
    }

    Variant {
        name: "Toast drawer card: action buttons with timeout paused under pointer"

        PanelFrame {
            ToastDrawerCard {
                icon: "calendar"
                title: "Design review in 5 min"
                body: "Room 3B or the shared video call."
                time: "now"
                actions: ["Join call", "Snooze"]
                timeoutProgress: 0.42
                paused: true
            }
        }
    }

    Variant {
        name: "Toast drawer card: hidden preview keeps message content private"

        PanelFrame {
            ToastDrawerCard {
                icon: "chat"
                title: "Messages"
                body: "Private message body"
                time: "now"
                hidePreview: true
                timeoutProgress: 0.8
            }
        }
    }

    Variant {
        name: "Anchored in the shell body: OSD opens from the status chip"

        ShellBody {
            width: 720
            height: 112
            open: true
            source: statusAnchor
            contentWidth: anchoredOsd.width
            contentHeight: anchoredOsd.implicitHeight

            barContent: [
                WorkspaceStrip {
                    anchors.left: parent.left
                    anchors.leftMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    count: 3
                    occupied: [0, 1]
                },
                BarChip {
                    anchors.centerIn: parent
                    text: "Calendar"
                    label: "10:24"
                },
                BarChip {
                    id: statusAnchor

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Quick settings"
                    icons: ["wifi", "volume", "battery"]
                    active: true
                }
            ]

            OsdPanel {
                id: anchoredOsd

                icon: "volume"
                value: 0.72
            }
        }
    }

    Variant {
        name: "Anchored in the shell body: toast opens from the bell chip"

        ShellBody {
            width: 720
            height: anchoredToast.implicitHeight + Metrics.barHeight + Metrics.space24
            open: true
            source: bellAnchor
            contentWidth: anchoredToast.width
            contentHeight: anchoredToast.implicitHeight

            barContent: [
                WorkspaceStrip {
                    anchors.left: parent.left
                    anchors.leftMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    count: 3
                    occupied: [0, 1]
                },
                BarChip {
                    anchors.centerIn: parent
                    text: "Calendar"
                    label: "10:24"
                },
                BarChip {
                    id: bellAnchor

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notifications"
                    icons: ["bell"]
                    active: true
                }
            ]

            ToastDrawerCard {
                id: anchoredToast

                icon: "image"
                title: "Screenshot saved"
                body: "Pictures/Screenshots/2026-12-22.png"
                time: "now"
                picture: Qt.resolvedUrl("../../assets/cover-a-walk.jpg")
                timeoutProgress: 0.55
            }
        }
    }
}
