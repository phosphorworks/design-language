// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Reference surfaces for the Phosphor compositor views: universal window groups, live
// picture-in-picture (PiP) corner portals, screen capture privacy redaction and dropdown
// scratchpads.
Rectangle {
    id: root

    property string view: "groups" // groups, portal, privacy, scratchpad

    implicitWidth: 820
    implicitHeight: 380
    radius: Metrics.radiusSurface
    color: Theme.desktop
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // Universal window group: tabbed header bar over one grouped window container.
    Item {
        anchors.fill: parent
        anchors.margins: Metrics.padCard
        visible: root.view === "groups"

        Rectangle {
            anchors.fill: parent
            radius: Metrics.radiusCard
            color: Theme.surface
            clip: true

            Rectangle {
                id: groupHeader

                x: Metrics.focusWidth
                y: Metrics.focusWidth
                width: parent.width - 2 * Metrics.focusWidth
                height: Metrics.barHeight
                topLeftRadius: Math.max(0, Metrics.radiusCard - Metrics.focusWidth)
                topRightRadius: Math.max(0, Metrics.radiusCard - Metrics.focusWidth)
                color: Theme.card

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: Metrics.gap
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space4

                    WindowTab {
                        text: "Afterglow"
                        chip: "term"
                        chipTone: "accent"
                        current: true
                    }

                    WindowTab {
                        text: "Compositor.cpp"
                        chip: "code"
                    }

                    WindowTab {
                        text: "Test log"
                        status: "done"
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.gap
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space6

                    // The lock is closed while the group takes no other window.
                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "lock"
                        text: "Unlock the group"
                    }

                    IconButton {
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "detach"
                        text: "Ungroup active window"
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: Metrics.lineWidth
                    color: Theme.line
                }
            }

            Column {
                anchors.top: groupHeader.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Metrics.padCard
                spacing: Metrics.gap

                Text {
                    text: "ctest --test-dir build --output-on-failure"
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textSize("textBody", 1)
                    font.weight: Metrics.weightBody
                }

                Row {
                    spacing: Metrics.gap

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Passed"
                        tone: "success"
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "1/4 test_phase14_workspaces"
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }
                }

                Row {
                    spacing: Metrics.gap

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Passed"
                        tone: "success"
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "2/4 test_phase13d_scripting"
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textSize("textLabel", 1)
                        font.weight: Metrics.weightBody
                    }
                }
            }

            // The border of the focused window, on top, so that the headers inside do not cover the
            // round corners.
            Rectangle {
                anchors.fill: parent
                radius: Metrics.radiusCard
                color: "transparent"
                border.width: Metrics.focusWidth
                border.color: Theme.accent
            }
        }
    }

    // Live picture-in-picture corner portal pinned over tiled windows.
    Item {
        anchors.fill: parent
        anchors.margins: Metrics.padCard
        visible: root.view === "portal"

        Row {
            anchors.fill: parent
            spacing: Metrics.gap

            Rectangle {
                width: (parent.width - Metrics.gap) * 0.58
                height: parent.height
                radius: Metrics.radiusCard
                color: Theme.surface
                border.width: Metrics.focusWidth
                border.color: Theme.accent

                Column {
                    anchors.fill: parent
                    anchors.margins: Metrics.padCard
                    spacing: Metrics.gap

                    Text {
                        text: "Afterglow"
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightStrong
                    }

                    Text {
                        text: "src/core/Compositor.cpp"
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }
                }
            }

            Rectangle {
                width: (parent.width - Metrics.gap) * 0.42
                height: parent.height
                radius: Metrics.radiusCard
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Column {
                    anchors.fill: parent
                    anchors.margins: Metrics.padCard
                    spacing: Metrics.gap

                    Text {
                        text: "Documentation"
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightStrong
                    }

                    Text {
                        text: "docs/scripting.md"
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }

        // Pinned zero-copy corner portal in the bottom-right corner.
        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Metrics.pad
            width: 248
            height: 138
            radius: Metrics.radiusCard
            color: Theme.card
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.pad
                spacing: Metrics.space6

                Row {
                    width: parent.width
                    spacing: Metrics.space6

                    Icon {
                        name: "pin"
                        size: Metrics.iconSmall
                        color: Theme.accent
                        Accessible.role: Accessible.StaticText
                        Accessible.name: "Live picture of a window"
                    }

                    Icon {
                        name: "layers"
                        size: Metrics.iconSmall
                        color: Theme.muted
                        Accessible.role: Accessible.StaticText
                        Accessible.name: "On all workspaces"
                    }
                }

                Text {
                    text: "Build watcher"
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightStrong
                }

                Text {
                    text: "[39/42] Linking lambent"
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textSize("textCaption", 1)
                    font.weight: Metrics.weightBody
                }
            }
        }
    }

    // Screen capture privacy redaction: local display and redacted capture output.
    Row {
        anchors.fill: parent
        anchors.margins: Metrics.padCard
        spacing: Metrics.gapLoose
        visible: root.view === "privacy"

        Repeater {
            model: [
                {
                    "title": "Local screen",
                    "redacted": false
                },
                {
                    "title": "Screen capture output",
                    "redacted": true
                }
            ]

            Column {
                id: pane

                required property var modelData

                width: (parent.width - Metrics.gapLoose) / 2
                height: parent.height
                spacing: Metrics.gap

                Row {
                    id: paneHeader

                    spacing: Metrics.gap

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: pane.modelData.title
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightStrong
                    }

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: pane.modelData.redacted ? "shield" : "eye"
                        size: Metrics.iconSmall
                        color: pane.modelData.redacted ? Theme.warning : Theme.muted
                        Accessible.role: Accessible.StaticText
                        Accessible.name: pane.modelData.redacted ? "Private windows are hidden" : "All windows show"
                    }
                }

                Rectangle {
                    width: parent.width
                    height: parent.height - paneHeader.height - parent.spacing
                    radius: Metrics.radiusCard
                    color: Theme.surface
                    border.width: Metrics.lineWidth
                    border.color: Theme.line

                    Row {
                        anchors.fill: parent
                        anchors.margins: Metrics.padRow
                        spacing: Metrics.gap

                        Rectangle {
                            width: (parent.width - Metrics.gap) / 2
                            height: parent.height
                            radius: Metrics.radiusControl
                            color: Theme.card
                            border.width: Metrics.lineWidth
                            border.color: Theme.line

                            Column {
                                anchors.centerIn: parent
                                spacing: Metrics.space6

                                Icon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    name: "terminal"
                                    size: Metrics.iconLarge
                                    color: Theme.text
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "Afterglow"
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightBody
                                }
                            }
                        }

                        Rectangle {
                            width: (parent.width - Metrics.gap) / 2
                            height: parent.height
                            radius: Metrics.radiusControl
                            color: pane.modelData.redacted ? Theme.desktop : Theme.card
                            border.width: Metrics.lineWidth
                            border.color: pane.modelData.redacted ? Theme.warning : Theme.line

                            Column {
                                anchors.centerIn: parent
                                spacing: Metrics.space6

                                Icon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    name: pane.modelData.redacted ? "shield" : "lock"
                                    size: Metrics.iconLarge
                                    color: pane.modelData.redacted ? Theme.warning : Theme.accent
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    visible: !pane.modelData.redacted
                                    text: "KeePassXC"
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightStrong
                                }

                                Chip {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    visible: !pane.modelData.redacted
                                    iconName: "tag"
                                    text: "#private"
                                    tone: "warning"
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Smart dropdown scratchpad sliding from the top edge with scope chip.
    Item {
        anchors.fill: parent
        visible: root.view === "scratchpad"

        // Tiled windows behind the scratchpad.
        Row {
            anchors.fill: parent
            anchors.margins: Metrics.padCard
            spacing: Metrics.gap

            Rectangle {
                width: (parent.width - Metrics.gap) / 2
                height: parent.height
                radius: Metrics.radiusCard
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line
            }

            Rectangle {
                width: (parent.width - Metrics.gap) / 2
                height: parent.height
                radius: Metrics.radiusCard
                color: Theme.surface
                border.width: Metrics.lineWidth
                border.color: Theme.line
            }
        }

        // Scrim over tiled windows using the surface depth shade token.
        Rectangle {
            anchors.fill: parent
            color: Theme.shade
        }

        // Top-edge dropdown scratchpad clamped inside usable area.
        Rectangle {
            anchors.top: parent.top
            anchors.topMargin: Metrics.pad
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width * 0.72
            height: parent.height * 0.54
            radius: Metrics.radiusCard
            color: Theme.card
            border.width: Metrics.focusWidth
            border.color: Theme.accent

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.padCard
                spacing: Metrics.gap

                Row {
                    width: parent.width
                    spacing: Metrics.gap

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "terminal"
                        size: Metrics.iconSmall
                        color: Theme.accent
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "term"
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightStrong
                    }

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "layers"
                        text: "phosphor"
                        tone: "accent"
                        Accessible.name: "Project phosphor"
                    }
                }

                Text {
                    text: "git status --short"
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textSize("textLabel", 1)
                    font.weight: Metrics.weightBody
                }

                Text {
                    text: "M src/core/Compositor.cpp"
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textSize("textCaption", 1)
                    font.weight: Metrics.weightBody
                }
            }
        }
    }
}
