// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design
import Phosphor.Storybook

// The shared selection indicator for lists, tab bars and segmented controls. Its leading edge
// runs on the flow spring and its trailing edge runs on the trail spring.
Story {
    Variant {
        name: "Horizontal: click any item to watch the indicator stretch to its new target"
        surface: true

        Rectangle {
            id: horizontalBar

            property int currentIndex: 0

            width: horizontalRow.implicitWidth + 2 * Metrics.space4
            height: Metrics.controlHeight + 2 * Metrics.space4
            radius: Metrics.radiusControl
            color: Theme.field

            StretchIndicator {
                anchors.fill: parent
                inset: Metrics.space4
                radius: Metrics.radiusInner
                target: horizontalItems.count > horizontalBar.currentIndex ? horizontalItems.itemAt(horizontalBar.currentIndex) : null
            }

            Row {
                id: horizontalRow

                x: Metrics.space4
                y: Metrics.space4
                spacing: Metrics.space2

                Repeater {
                    id: horizontalItems

                    model: ["General", "Appearance", "Shortcuts", "Screens"]

                    T.AbstractButton {
                        id: tabButton

                        required property int index
                        required property string modelData
                        readonly property bool chosen: index === horizontalBar.currentIndex

                        implicitWidth: label.implicitWidth + 2 * Metrics.space12
                        implicitHeight: Metrics.controlHeight
                        text: modelData
                        onClicked: horizontalBar.currentIndex = index

                        contentItem: Text {
                            id: label

                            text: tabButton.text
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            color: tabButton.chosen ? Theme.ink : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightStrong

                            Behavior on color {
                                Tint {}
                            }
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "Vertical with selected tint: click rows to move the highlight"
        surface: true

        Item {
            id: verticalList

            property int currentIndex: 1

            width: 220
            height: verticalColumn.implicitHeight

            StretchIndicator {
                anchors.fill: parent
                vertical: true
                color: Theme.selected
                radius: Metrics.radiusControl
                target: verticalItems.count > verticalList.currentIndex ? verticalItems.itemAt(verticalList.currentIndex) : null
            }

            Column {
                id: verticalColumn

                width: parent.width
                spacing: Metrics.space2

                Repeater {
                    id: verticalItems

                    model: ["Display", "Audio", "Network", "Power"]

                    T.AbstractButton {
                        id: rowButton

                        required property int index
                        required property string modelData
                        readonly property bool chosen: index === verticalList.currentIndex

                        width: verticalColumn.width
                        implicitHeight: Metrics.navRowHeight
                        text: modelData
                        onClicked: verticalList.currentIndex = index

                        contentItem: Text {
                            leftPadding: Metrics.padRow
                            text: rowButton.text
                            verticalAlignment: Text.AlignVCenter
                            color: rowButton.chosen ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: rowButton.chosen ? Metrics.weightStrong : Metrics.weightBody

                            Behavior on color {
                                Tint {}
                            }
                        }
                    }
                }
            }
        }
    }
}
