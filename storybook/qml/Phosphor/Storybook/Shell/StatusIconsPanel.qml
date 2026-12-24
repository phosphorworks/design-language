// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The settings of the status icons in the bar: how many show, which ones, and their order.
//
// The bar has one status chip, and the chip opens the quick settings. An icon has no menu of its
// own. An icon that does not show in the bar is still in the quick settings.
Item {
    id: root

    property int maxVisible: 4
    property bool showBatteryPercentage: true
    property string errorText
    property real battery: 0.76
    // The page opened from another page of the panel, so the header has a back button.
    property bool canGoBack: true

    // The icons that meet their condition now.
    property list<string> active: ["battery", "bluetooth"]

    // Do not disturb and keep awake are first by default, and the limit does not count them.
    property var icons: [
        {
            "id": "focus",
            "icon": "bellOff",
            "title": "Do not disturb",
            "description": "Shows when the bar has no bell",
            "condition": "When on",
            "visibility": "auto"
        },
        {
            "id": "awake",
            "icon": "cup",
            "title": "Keep awake",
            "description": "The screen does not lock or turn off",
            "condition": "When on",
            "visibility": "auto"
        },
        {
            "id": "wifi",
            "icon": "wifi",
            "title": "Wi-Fi",
            "description": "Wireless connection and signal",
            "condition": "When active",
            "visibility": "always"
        },
        {
            "id": "audio",
            "icon": "volume",
            "title": "Sound",
            "description": "Output volume and mute state",
            "condition": "When muted",
            "visibility": "always"
        },
        {
            "id": "battery",
            "icon": "battery",
            "title": "Battery",
            "description": "Remaining charge and charging state",
            // A computer with no battery shows no icon.
            "condition": "When present",
            "visibility": "auto"
        },
        {
            "id": "bluetooth",
            "icon": "bluetooth",
            "title": "Bluetooth",
            "description": "Headphones and accessories",
            "condition": "When connected",
            "visibility": "auto"
        },
        {
            "id": "microphone",
            "icon": "microphone",
            "title": "Microphone",
            "description": "Active input or hardware mute",
            "condition": "When in use",
            "visibility": "auto"
        },
        {
            "id": "power",
            "icon": "bolt",
            "title": "Power profile",
            "description": "Balanced, Power saver or Performance",
            "condition": "When changed",
            "visibility": "auto"
        },
        {
            "id": "nightlight",
            "icon": "bulb",
            "title": "Night light",
            "description": "Warmer colors on the screen",
            "condition": "When on",
            "visibility": "hidden"
        },
        {
            "id": "airplane",
            "icon": "airplane",
            "title": "Airplane mode",
            "description": "Wireless radio state",
            "condition": "When on",
            "visibility": "auto"
        }
    ]

    readonly property var _visibleIcons: {
        let left = maxVisible;
        const shown = icons.filter(item => item.visibility === "always" || (item.visibility === "auto" && active.includes(item.id)));
        return shown.filter(item => ["focus", "awake"].includes(item.id) || left-- > 0);
    }
    readonly property real _inner: width - 2 * Metrics.pad

    implicitWidth: 508
    width: implicitWidth
    implicitHeight: layout.implicitHeight
    clip: true

    function _moveIcon(index: int, delta: int) {
        if (!Array.isArray(icons) || index < 0 || index >= icons.length)
            return;
        const target = index + delta;
        if (target < 0 || target >= icons.length)
            return;
        const copy = icons.slice();
        const item = copy.splice(index, 1)[0];
        copy.splice(target, 0, item);
        icons = copy;
    }

    function _setVisibility(index: int, policy: string) {
        if (!Array.isArray(icons) || index < 0 || index >= icons.length)
            return;
        const copy = icons.slice();
        copy[index] = Object.assign({}, copy[index], {
            "visibility": policy
        });
        icons = copy;
    }

    Column {
        id: layout

        width: root.width
        padding: Metrics.pad
        topPadding: Metrics.space12
        spacing: Metrics.gap

        PanelHeader {
            width: root._inner
            text: "Status icons"
            canGoBack: root.canGoBack
        }

        Column {
            width: root._inner
            spacing: Metrics.gap

            // Live bar chip preview showing the active visible icons.
            Rectangle {
                width: parent.width
                height: previewContent.implicitHeight + 2 * Metrics.space12
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Item {
                    id: previewContent

                    x: Metrics.space12
                    y: Metrics.space12
                    width: parent.width - 2 * Metrics.space12
                    implicitHeight: Math.max(previewText.implicitHeight, chipPreview.implicitHeight)

                    Text {
                        id: previewText

                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "In the bar"
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightStrong
                    }

                    Rectangle {
                        id: chipPreview

                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: previewRow.implicitWidth + 2 * Metrics.space10
                        implicitHeight: Metrics.controlHeight
                        radius: Metrics.radiusControl
                        color: Theme.field
                        border.width: Metrics.lineWidth
                        border.color: Theme.line

                        Row {
                            id: previewRow

                            anchors.centerIn: parent
                            spacing: Metrics.space8

                            Repeater {
                                model: root._visibleIcons

                                Row {
                                    required property var modelData

                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: Metrics.space4

                                    Icon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: modelData.icon
                                        size: Metrics.iconSmall
                                        color: Theme.text
                                    }

                                    Text {
                                        visible: modelData.id === "battery" && root.showBatteryPercentage
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: Math.round(root.battery * 100) + "%"
                                        textFormat: Text.PlainText
                                        color: Theme.text
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightBody
                                    }
                                }
                            }
                        }
                    }
                }
            }

            InlineMessage {
                width: parent.width
                visible: root.errorText !== ""
                kind: "error"
                text: root.errorText
            }

            SettingRow {
                width: parent.width
                text: "Visible icons"

                Segmented {
                    label: "Visible icons"
                    options: [
                        {
                            "value": "2",
                            "text": "2"
                        },
                        {
                            "value": "3",
                            "text": "3"
                        },
                        {
                            "value": "4",
                            "text": "4"
                        },
                        {
                            "value": "5",
                            "text": "5"
                        },
                        {
                            "value": "6",
                            "text": "6"
                        }
                    ]
                    value: String(root.maxVisible)
                    onPicked: value => root.maxVisible = Number(value)
                }
            }

            SettingRow {
                width: parent.width
                text: "Battery percentage"

                Switch {
                    checked: root.showBatteryPercentage
                    onToggled: root.showBatteryPercentage = checked

                    Accessible.name: "Battery percentage"
                }
            }

            Item {
                width: parent.width
                height: Metrics.lineBody

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Indicators"
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                    font.weight: Metrics.weightStrong
                }
            }

            Column {
                width: parent.width
                spacing: Metrics.space2

                Repeater {
                    model: root.icons

                    Item {
                        id: indicatorRow

                        required property var modelData
                        required property int index

                        width: parent.width
                        height: Metrics.rowHeight

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: Metrics.lineWidth
                            color: Theme.line
                        }

                        Icon {
                            id: grip

                            x: Metrics.space4
                            anchors.verticalCenter: parent.verticalCenter
                            name: "grip"
                            size: Metrics.iconSmall
                            color: Theme.muted
                        }

                        Icon {
                            id: itemIcon

                            anchors.left: grip.right
                            anchors.leftMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            name: indicatorRow.modelData.icon
                            size: Metrics.iconSize
                            color: indicatorRow.modelData.visibility === "hidden" ? Theme.muted : Theme.text
                        }

                        Column {
                            anchors.left: itemIcon.right
                            anchors.leftMargin: Metrics.space10
                            anchors.right: policyBox.left
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space2

                            Text {
                                width: parent.width
                                text: indicatorRow.modelData.title
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightStrong
                            }

                            Text {
                                width: parent.width
                                text: indicatorRow.modelData.description
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                        }

                        ComboBox {
                            id: policyBox

                            readonly property list<string> policies: ["always", "auto", "hidden"]

                            anchors.right: orderControls.left
                            anchors.rightMargin: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            width: 159
                            model: ["Always", indicatorRow.modelData.condition, "Hidden"]
                            currentIndex: Math.max(0, policies.indexOf(indicatorRow.modelData.visibility))
                            onActivated: idx => root._setVisibility(indicatorRow.index, policies[idx])

                            Accessible.name: indicatorRow.modelData.title + " visibility"
                        }

                        Row {
                            id: orderControls

                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space2

                            IconButton {
                                iconName: "chevronUp"
                                iconSize: Metrics.iconSmall
                                text: "Move earlier"
                                enabled: indicatorRow.index > 0
                                opacity: enabled ? 1 : Theme.disabled
                                onClicked: root._moveIcon(indicatorRow.index, -1)
                            }

                            IconButton {
                                iconName: "chevronDown"
                                iconSize: Metrics.iconSmall
                                text: "Move later"
                                enabled: indicatorRow.index + 1 < root.icons.length
                                opacity: enabled ? 1 : Theme.disabled
                                onClicked: root._moveIcon(indicatorRow.index, 1)
                            }
                        }
                    }
                }
            }
        }

        Button {
            flat: true
            text: "Reset icons"
        }
    }
}
