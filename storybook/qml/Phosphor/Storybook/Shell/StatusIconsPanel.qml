// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// The status icons panel of the bar: icon visibility settings, overflow list and quick context
// menus for individual indicators.
Item {
    id: root

    // "settings", "overflow", "audio", "battery", "power", "wifi", "bluetooth"
    property string page: "settings"
    property int maxVisible: 4
    property bool showBatteryPercentage: true
    property string errorText
    property real volume: 0.68
    property bool muted: false
    property string output: "Buds"
    property real battery: 0.76
    property bool charging: false
    property string powerProfile: "balanced" // saver, balanced, performance
    property bool hasBack: false

    property var icons: [
        {
            "id": "wifi",
            "icon": "wifi",
            "title": "Wi-Fi",
            "description": "Wireless connection and signal strength",
            "summary": "Home network",
            "condition": "When active",
            "visibility": "always",
            "detailLabel": "Choose a network",
            "active": true,
            "available": true
        },
        {
            "id": "audio",
            "icon": "volume",
            "title": "Sound",
            "description": "Output volume and mute state",
            "summary": "Buds, 68 %",
            "condition": "When muted",
            "visibility": "always",
            "detailLabel": "Sound controls",
            "active": true,
            "available": true
        },
        {
            "id": "battery",
            "icon": "battery",
            "title": "Battery",
            "description": "Remaining charge and charging state",
            "summary": "76 %, 3 h 10 min remaining",
            "condition": "When low",
            "visibility": "always",
            "detailLabel": "Battery details",
            "active": true,
            "available": true
        },
        {
            "id": "bluetooth",
            "icon": "bluetooth",
            "title": "Bluetooth",
            "description": "Connected headphones and accessories",
            "summary": "2 devices connected",
            "condition": "When connected",
            "visibility": "auto",
            "detailLabel": "Connect a device",
            "active": true,
            "available": true
        },
        {
            "id": "microphone",
            "icon": "microphone",
            "title": "Microphone",
            "description": "Active input or hardware mute",
            "summary": "In use by Browser",
            "condition": "When in use",
            "visibility": "auto",
            "detailLabel": "Input controls",
            "active": true,
            "available": true
        },
        {
            "id": "power",
            "icon": "bolt",
            "title": "Power profile",
            "description": "Balanced, Power saver or Performance",
            "summary": "Balanced",
            "condition": "When non-default",
            "visibility": "auto",
            "detailLabel": "Power profiles",
            "active": true,
            "available": true
        },
        {
            "id": "focus",
            "icon": "moon",
            "title": "Do not disturb",
            "description": "Pauses arriving notification toasts",
            "summary": "Off",
            "condition": "When on",
            "visibility": "hidden",
            "detailLabel": "Notification center",
            "active": false,
            "available": true
        }
    ]

    readonly property bool _settingsPage: page === "settings"
    readonly property bool _overflowPage: page === "overflow"
    readonly property var _iconList: Array.isArray(icons) ? icons : []
    readonly property var _entry: _iconList.find(item => item && item.id === page) ?? null
    readonly property var _visibleIcons: _iconList.filter(item => item && item.visibility !== "hidden").slice(0, maxVisible)
    readonly property var _overflowIcons: _iconList.filter(item => item && item.visibility !== "hidden").slice(maxVisible)
    readonly property real _inner: width - 2 * Metrics.pad
    readonly property string _heading: _settingsPage ? "Status icons" : _overflowPage ? "More status" : (_entry ? _entry.title : "Indicator unavailable")
    readonly property string _description: _settingsPage ? "Choose what stays in view." : _overflowPage ? "Other active indicators." : (_entry ? _entry.summary : "")
    readonly property string _headerIcon: _settingsPage ? "tune" : _overflowPage ? "more" : (_entry ? _entry.icon : "tune")

    implicitWidth: _settingsPage ? 508 : 316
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

    function _toggleEntry(id: string) {
        if (!Array.isArray(icons))
            return;
        const index = icons.findIndex(item => item && item.id === id);
        if (index < 0)
            return;
        const copy = icons.slice();
        const nextActive = copy[index].active !== true;
        copy[index] = Object.assign({}, copy[index], {
            "active": nextActive
        });
        icons = copy;
    }

    Column {
        id: layout

        width: root.width
        padding: Metrics.pad
        topPadding: Metrics.space12
        spacing: Metrics.gap

        // Panel header with icon badge, heading and close control.
        Item {
            width: root._inner
            height: Math.max(36, headingCol.implicitHeight)

            IconButton {
                id: backBtn

                visible: root.hasBack
                anchors.verticalCenter: parent.verticalCenter
                iconName: "back"
                text: "Back"
                onClicked: root.page = "overflow"
            }

            Rectangle {
                id: badge

                x: backBtn.visible ? backBtn.width + Metrics.space8 : 0
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36
                radius: Metrics.radiusControl
                color: Theme.tint(Theme.accent, 0.14)
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Icon {
                    anchors.centerIn: parent
                    name: root._headerIcon
                    size: Metrics.iconSize
                    color: Theme.accent
                }
            }

            Column {
                id: headingCol

                anchors.left: badge.right
                anchors.leftMargin: Metrics.space10
                anchors.right: closeBtn.left
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space2

                Text {
                    width: parent.width
                    text: root._heading
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textHeading
                    font.weight: Metrics.weightStrong
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    text: root._description
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }
            }

            IconButton {
                id: closeBtn

                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                iconName: "close"
                text: "Close"
            }
        }

        Rectangle {
            width: root._inner
            height: Metrics.lineWidth
            color: Theme.line
        }

        // ── Settings page (StatusIconsSettings) ──────────────────────────
        Column {
            visible: root._settingsPage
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

                    Column {
                        id: previewText

                        anchors.left: parent.left
                        anchors.right: chipPreview.left
                        anchors.rightMargin: Metrics.space12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space2

                        Text {
                            width: parent.width
                            text: "In the bar"
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightStrong
                        }

                        Text {
                            width: parent.width
                            text: "Updates as you arrange"
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }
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
                                    }
                                }
                            }

                            Icon {
                                visible: root._overflowIcons.length > 0
                                anchors.verticalCenter: parent.verticalCenter
                                name: "chevronDown"
                                size: Metrics.iconSmall
                                color: Theme.muted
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

                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Drag or use arrows to reorder"
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                }
            }

            Column {
                width: parent.width
                spacing: Metrics.space2

                Repeater {
                    model: root._iconList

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
                            }
                        }

                        ComboBox {
                            id: policyBox

                            readonly property list<string> policies: ["always", "auto", "hidden"]

                            anchors.right: orderControls.left
                            anchors.rightMargin: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            width: 152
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

        // ── Overflow page ────────────────────────────────────────────────
        Column {
            visible: root._overflowPage
            width: root._inner
            spacing: Metrics.space4

            Repeater {
                model: root._overflowIcons

                ListRow {
                    required property var modelData

                    icon: modelData.icon
                    text: modelData.title
                    value: modelData.summary
                    onClicked: {
                        root.hasBack = true;
                        root.page = modelData.id;
                    }
                }
            }

            EmptyState {
                visible: root._overflowIcons.length === 0
                width: parent.width
                iconName: "check"
                text: "All visible icons fit in the bar."
            }
        }

        // ── Individual status icon menu (StatusIconMenu) ─────────────────
        Column {
            visible: !root._settingsPage && !root._overflowPage
            width: root._inner
            spacing: Metrics.gap

            InlineMessage {
                width: parent.width
                visible: root.errorText !== ""
                kind: "error"
                text: root.errorText
            }

            // Audio menu: volume slider, mute toggle, output radio list.
            Column {
                visible: root.page === "audio"
                width: parent.width
                spacing: Metrics.gap

                BigSlider {
                    width: parent.width
                    iconName: root.muted || root.volume === 0 ? "volumeMute" : root.volume < 0.5 ? "volumeLow" : "volume"
                    label: root.muted ? "Muted" : Math.round(root.volume * 100) + " %"
                    value: root.muted ? 0 : root.volume
                    onMoved: {
                        root.muted = false;
                        root.volume = value;
                    }

                    Accessible.name: "Volume"
                }

                ListRow {
                    icon: "volumeMute"
                    text: "Mute sound"
                    selected: root.muted
                    onClicked: root.muted = !root.muted
                }

                Text {
                    x: Metrics.padRow
                    text: "Output device"
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightStrong
                }

                Column {
                    width: parent.width

                    Repeater {
                        model: [["headphones", "Buds"], ["screen", "Display"], ["volume", "Speakers"]]

                        ListRow {
                            required property var modelData

                            icon: modelData[0]
                            text: modelData[1]
                            selected: modelData[1] === root.output
                            onClicked: root.output = modelData[1]
                        }
                    }
                }
            }

            // Battery menu: charge meter, status text and Power saver shortcut.
            Column {
                visible: root.page === "battery"
                width: parent.width
                spacing: Metrics.gap

                Meter {
                    width: parent.width
                    value: root.battery
                    color: root.charging ? Theme.success : root.battery < 0.2 ? Theme.warning : Theme.accent
                }

                Text {
                    width: parent.width
                    text: root.charging ? "Charging, full in 38 min." : Math.round(root.battery * 100) + " % remaining, 3 h 10 min left."
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                }

                ListRow {
                    icon: "leaf"
                    text: "Use Power saver"
                    selected: root.powerProfile === "saver"
                    onClicked: root.powerProfile = "saver"
                }
            }

            // Power profile menu: radio choices.
            Column {
                visible: root.page === "power"
                width: parent.width

                Repeater {
                    model: [["saver", "Power saver", "leaf"], ["balanced", "Balanced", "tune"], ["performance", "Performance", "bolt"]]

                    ListRow {
                        required property var modelData

                        icon: modelData[2]
                        text: modelData[1]
                        selected: modelData[0] === root.powerProfile
                        onClicked: root.powerProfile = modelData[0]
                    }
                }
            }

            // Toggle menu for Wi-Fi, Bluetooth, Microphone or Do not disturb.
            ListRow {
                readonly property bool active: root._entry !== null && root._entry.active === true

                visible: root.page === "wifi" || root.page === "bluetooth" || root.page === "microphone" || root.page === "focus"
                icon: root._entry ? root._entry.icon : "wifi"
                text: root._entry ? root._entry.title : ""
                value: active ? "On" : "Off"
                selected: active
                onClicked: if (root._entry)
                    root._toggleEntry(root._entry.id)
            }

            Rectangle {
                width: parent.width
                height: Metrics.lineWidth
                color: Theme.line
            }

            ListRow {
                visible: root._entry !== null && root._entry.detailLabel !== ""
                icon: "chevronRight"
                text: root._entry ? root._entry.detailLabel : ""
            }
        }

        Rectangle {
            width: root._inner
            height: Metrics.lineWidth
            color: Theme.line
        }

        // Footer controls: Reset + Done on settings, Arrange on overflow and menus.
        Item {
            width: root._inner
            height: Metrics.controlHeight

            Button {
                visible: root._settingsPage
                flat: true
                text: "Reset icons"
            }

            Text {
                visible: root._settingsPage
                anchors.centerIn: parent
                text: "Changes apply immediately"
                textFormat: Text.PlainText
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
            }

            Button {
                visible: root._settingsPage
                anchors.right: parent.right
                highlighted: true
                text: "Done"
            }

            Button {
                visible: !root._settingsPage
                width: parent.width
                flat: true
                icon.name: "tune"
                text: "Arrange status icons"
                onClicked: {
                    root.hasBack = false;
                    root.page = "settings";
                }
            }
        }
    }
}
