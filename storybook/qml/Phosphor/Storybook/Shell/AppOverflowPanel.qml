// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// Overflow drawer for apps hidden behind the more button of the bar or dock. It preserves each
// app's icon, running state, focus state and badge, with optional search and quick actions.
Item {
    id: root

    // Each app: { icon, sample?, name, running, focused, attention, count?, windows?, pinned? }.
    property var apps: []
    property bool searchable: false
    property string query
    property bool showActions: false

    signal appActivated(string name)
    signal pinToggled(string name)
    signal closeRequested(string name)

    readonly property string _normalizedQuery: query.trim().toLowerCase()
    readonly property var _filtered: {
        const list = Array.isArray(apps) ? apps : [];
        if (_normalizedQuery === "")
            return list;
        return list.filter(app => app && String(app.name ?? "").toLowerCase().includes(_normalizedQuery));
    }

    implicitWidth: showActions || searchable ? 284 : 244
    width: implicitWidth
    implicitHeight: column.implicitHeight
    height: implicitHeight

    Column {
        id: column

        width: parent.width
        padding: Metrics.space10
        spacing: Metrics.space6

        SearchField {
            id: search

            visible: root.searchable
            width: parent.width - 2 * parent.padding
            placeholderText: "Search apps"
            onTextChanged: if (root.query !== text)
                root.query = text

            Binding {
                target: search
                property: "text"
                value: root.query
            }
        }

        Column {
            visible: root._filtered.length > 0
            width: parent.width - 2 * parent.padding
            spacing: Metrics.space4

            Repeater {
                model: root._filtered

                T.AbstractButton {
                    id: rowBtn

                    required property var modelData
                    readonly property bool running: modelData.running === true
                    readonly property bool focused: modelData.focused === true
                    readonly property bool attention: modelData.attention === true
                    readonly property bool pinned: modelData.pinned !== false
                    readonly property int badgeCount: modelData.count ?? 0
                    readonly property int windowCount: modelData.windows ?? (running ? 1 : 0)

                    width: parent.width
                    implicitHeight: Metrics.listRowHeight
                    hoverEnabled: true
                    onClicked: root.appActivated(String(modelData.name ?? ""))

                    Accessible.role: Accessible.Button
                    Accessible.name: String(modelData.name ?? "") + (running ? ", running" : "")

                    background: Rectangle {
                        radius: Metrics.radiusControl
                        color: rowBtn.focused ? Theme.selected : rowBtn.hovered ? Theme.hover : "transparent"

                        Behavior on color {
                            Tint {}
                        }

                        FocusRing {
                            target: rowBtn
                            around: parent.radius
                        }
                    }

                    contentItem: Item {
                        Item {
                            id: iconWrap

                            x: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                            height: 24

                            AppIconSample {
                                anchors.fill: parent
                                visible: rowBtn.modelData.sample !== undefined
                                kind: rowBtn.modelData.sample ?? "browser"
                                size: parent.width
                            }

                            Icon {
                                anchors.centerIn: parent
                                visible: rowBtn.modelData.sample === undefined
                                name: rowBtn.modelData.icon ?? rowBtn.modelData.iconName ?? "window"
                                size: Metrics.iconSize
                                color: Theme.text
                            }
                        }

                        Column {
                            anchors.left: iconWrap.right
                            anchors.leftMargin: Metrics.space10
                            anchors.right: trailing.left
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space2

                            Text {
                                width: parent.width
                                text: String(rowBtn.modelData.name ?? "")
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightStrong
                            }

                            Text {
                                visible: root.showActions && rowBtn.windowCount > 1
                                width: parent.width
                                text: rowBtn.windowCount + " windows"
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                        }

                        Row {
                            id: trailing

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: rowBtn.running
                                width: Metrics.space6
                                height: Metrics.space6
                                radius: width / 2
                                color: rowBtn.focused ? Theme.accent : Theme.muted
                            }

                            Badge {
                                anchors.verticalCenter: parent.verticalCenter
                                shown: rowBtn.attention || rowBtn.badgeCount > 0
                                count: rowBtn.badgeCount
                            }

                            IconButton {
                                visible: root.showActions
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "pin"
                                iconSize: Metrics.iconSmall
                                text: rowBtn.pinned ? "Unpin " + String(rowBtn.modelData.name ?? "") : "Pin " + String(rowBtn.modelData.name ?? "")
                                opacity: rowBtn.pinned ? 1 : Theme.disabled
                                onClicked: root.pinToggled(String(rowBtn.modelData.name ?? ""))
                            }

                            IconButton {
                                visible: root.showActions && rowBtn.running
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "close"
                                iconSize: Metrics.iconSmall
                                text: "Close " + String(rowBtn.modelData.name ?? "")
                                onClicked: root.closeRequested(String(rowBtn.modelData.name ?? ""))
                            }
                        }
                    }
                }
            }
        }

        EmptyState {
            visible: root._filtered.length === 0
            width: parent.width - 2 * parent.padding
            iconName: "search"
            text: root._normalizedQuery !== "" ? "No matching apps." : "All apps fit in the strip."
        }
    }
}
