// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The filters of the launcher, in one row below the field. The launcher and its emoji provider
// show the same row. The clipboard has no filter here.
Item {
    id: root

    property string value: "all"
    readonly property var filters: [
        {
            "id": "all",
            "text": "All"
        },
        {
            "id": "apps",
            "text": "Apps"
        },
        {
            "id": "windows",
            "text": "Windows"
        },
        {
            "id": "emoji",
            "text": "Emoji"
        }
    ]

    signal picked(string value)

    implicitHeight: Metrics.controlHeight

    Rectangle {
        anchors.fill: parent
        radius: Metrics.radiusControl
        color: Theme.track
    }

    StretchIndicator {
        anchors.fill: parent
        inset: Metrics.space2
        radius: Math.max(0, Metrics.radiusControl - Metrics.space2)
        target: providerRow.current
    }

    Row {
        id: providerRow

        property Item current: null

        x: Metrics.space2
        y: Metrics.space2
        width: parent.width - 2 * Metrics.space2
        height: parent.height - 2 * Metrics.space2

        Repeater {
            model: root.filters

            T.AbstractButton {
                id: pill

                required property var modelData
                readonly property bool active: modelData.id === root.value

                width: providerRow.width / root.filters.length
                height: providerRow.height
                hoverEnabled: true
                scale: down ? Metrics.pressScale : 1

                Accessible.name: modelData.text
                Accessible.selected: active

                onActiveChanged: if (active)
                    providerRow.current = pill
                Component.onCompleted: if (active)
                    providerRow.current = pill
                onClicked: root.picked(modelData.id)

                Behavior on scale {
                    SnapSpring {
                        epsilon: 0.002
                    }
                }

                contentItem: Text {
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: pill.modelData.text
                    color: pill.active ? Theme.ink : pill.hovered ? Theme.text : Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightStrong

                    Behavior on color {
                        Tint {}
                    }
                }

                background: Item {
                    // The selected filter has the accent already.
                    Rectangle {
                        anchors.fill: parent
                        radius: Math.max(0, Metrics.radiusControl - Metrics.space2)
                        color: pill.enabled && pill.hovered && !pill.active ? Theme.hover : "transparent"

                        Behavior on color {
                            Tint {}
                        }
                    }

                    FocusRing {
                        target: pill
                        around: Metrics.radiusInner
                    }
                }
            }
        }
    }
}
