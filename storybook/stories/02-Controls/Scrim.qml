// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// A translucent backdrop behind a modal surface or overlay. Scrim blocks pointer and wheel input
// from reaching the content behind it and emits dismissed on click or Escape.
Story {
    id: story

    Variant {
        name: "Shown over content with a modal dialog card"

        Rectangle {
            width: 520
            height: 260
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.pad
                spacing: Metrics.gap

                Label {
                    text: "Background workspace"
                    font.pixelSize: Metrics.textHeading
                    font.weight: Metrics.weightStrong
                }

                Label {
                    text: "The scrim dims this surface and blocks clicks behind the dialog."
                    color: Theme.muted
                }
            }

            Scrim {
                anchors.fill: parent
                shown: true
                radius: parent.radius

                DialogCard {
                    anchors.centerIn: parent
                    width: 380
                    title: "Remove workspace?"
                    text: "Open windows move to the previous workspace."
                    acceptText: "Remove"
                }
            }
        }
    }

    Variant {
        name: "Interactive: toggle the scrim, then click the backdrop or press Escape"

        Rectangle {
            id: interactiveStage

            property bool overlayOpen: false
            property string status: "Backdrop hidden"

            width: 520
            height: 240
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true

            Column {
                anchors.centerIn: parent
                spacing: Metrics.gap

                Button {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Show scrim"
                    highlighted: true
                    onClicked: {
                        interactiveStage.overlayOpen = true;
                        interactiveStage.status = "Backdrop open";
                        interactiveScrim.forceActiveFocus();
                    }
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: interactiveStage.status
                    color: Theme.muted
                }
            }

            Scrim {
                id: interactiveScrim

                anchors.fill: parent
                shown: interactiveStage.overlayOpen
                radius: parent.radius
                onDismissed: {
                    interactiveStage.overlayOpen = false;
                    interactiveStage.status = "Dismissed by backdrop or Escape";
                }

                Surface {
                    anchors.centerIn: parent
                    width: 280
                    height: 112

                    Column {
                        anchors.centerIn: parent
                        spacing: Metrics.gap

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Modal content"
                            font.weight: Metrics.weightStrong
                        }

                        Button {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Close"
                            onClicked: {
                                interactiveStage.overlayOpen = false;
                                interactiveStage.status = "Closed by button";
                            }
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "Locked scrim: dismissOnClick is false, so only the explicit action closes it"

        Rectangle {
            id: lockedStage

            property bool busy: true

            width: 520
            height: 220
            radius: Metrics.radiusSurface
            color: Theme.surface
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true

            Button {
                anchors.centerIn: parent
                text: "Start task"
                onClicked: lockedStage.busy = true
            }

            Scrim {
                anchors.fill: parent
                shown: lockedStage.busy
                dismissOnClick: false
                dismissOnEscape: false
                radius: parent.radius

                Surface {
                    anchors.centerIn: parent
                    width: 260
                    height: 116

                    Column {
                        anchors.centerIn: parent
                        spacing: Metrics.gap

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: Metrics.gap

                            Spinner {
                                anchors.verticalCenter: parent.verticalCenter
                                size: Metrics.iconSize
                            }

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Applying profile"
                                font.weight: Metrics.weightStrong
                            }
                        }

                        Button {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: "Finish"
                            flat: true
                            onClicked: lockedStage.busy = false
                        }
                    }
                }
            }
        }
    }
}
