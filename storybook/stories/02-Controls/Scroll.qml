// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// ScrollBar, ScrollIndicator and ScrollView styled by Phosphor.Style. Scroll bars fade in when
// active or when policy is AlwaysOn.
Story {
    Variant {
        name: "ScrollView with interactive vertical ScrollBar always visible"
        surface: true

        Rectangle {
            width: 280
            height: 170
            radius: Metrics.radiusCard
            color: Theme.card
            clip: true

            ScrollView {
                anchors.fill: parent
                anchors.margins: Metrics.space4
                clip: true
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn

                ListView {
                    id: scrollList

                    model: 12
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: ItemDelegate {
                        required property int index

                        width: scrollList.width - Metrics.space12
                        text: "Workspace item " + (index + 1)
                        highlighted: index === 2
                    }
                }
            }
        }
    }

    Variant {
        name: "ScrollBar states: interactive vertical, non-interactive vertical and horizontal"
        surface: true

        Row {
            spacing: Metrics.gapSection

            Rectangle {
                width: Metrics.space20
                height: 140
                radius: Metrics.radiusInner
                color: Theme.card

                ScrollBar {
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: parent.height
                    orientation: Qt.Vertical
                    policy: ScrollBar.AlwaysOn
                    size: 0.35
                    position: 0.2
                }
            }

            Rectangle {
                width: Metrics.space20
                height: 140
                radius: Metrics.radiusInner
                color: Theme.card

                ScrollBar {
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: parent.height
                    orientation: Qt.Vertical
                    policy: ScrollBar.AlwaysOn
                    interactive: false
                    size: 0.45
                    position: 0.35
                }
            }

            Rectangle {
                width: 160
                height: Metrics.space20
                anchors.verticalCenter: parent.verticalCenter
                radius: Metrics.radiusInner
                color: Theme.card

                ScrollBar {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    orientation: Qt.Horizontal
                    policy: ScrollBar.AlwaysOn
                    size: 0.4
                    position: 0.25
                }
            }
        }
    }

    Variant {
        name: "ScrollIndicator: thin passive indicator active on a Flickable"
        surface: true

        Rectangle {
            width: 260
            height: 140
            radius: Metrics.radiusCard
            color: Theme.card
            clip: true

            Flickable {
                anchors.fill: parent
                anchors.margins: Metrics.space8
                contentHeight: contentColumn.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                ScrollIndicator.vertical: ScrollIndicator {
                    active: true
                }

                Column {
                    id: contentColumn

                    width: parent.width - Metrics.space12
                    spacing: Metrics.space6

                    Repeater {
                        model: 10

                        Label {
                            required property int index

                            text: "Log line " + (index + 1) + ": layout synced"
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            color: index === 0 ? Theme.text : Theme.muted
                        }
                    }
                }
            }
        }
    }
}
