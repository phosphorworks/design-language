// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import Phosphor.Design

// Integrated tab strip for scrolling and tiling columns with two or more tabbed windows.
// Displays an active pill with accent bar, per-tab close button, overflow chip and drop highlight.
Item {
    id: root

    // Each tab entry is { title, icon, urgent, closable }.
    property var tabs: []
    property int currentIndex: 0
    property bool focused: true
    property bool compact: Metrics.compact
    property int overflowCount: 0
    // Set to 0..tabs.length to show a drag-to-tab drop indicator at that slot.
    property int dropHighlightIndex: -1

    signal tabSelected(int index)
    signal tabClosed(int index)

    readonly property int _tabCount: tabs ? tabs.length : 0
    readonly property int _gap: Metrics.space4
    readonly property int _overflowWidth: overflowCount > 0 ? 34 : 0
    readonly property int _dropWidth: dropHighlightIndex >= 0 ? Metrics.space4 : 0
    readonly property real _availWidth: Math.max(24, width - _overflowWidth - (overflowCount > 0 ? _gap : 0) - _dropWidth)
    readonly property real _tabWidth: _tabCount > 0 ? Math.max(24, Math.min(188, (_availWidth - Math.max(0, _tabCount - 1) * _gap) / _tabCount)) : 120

    implicitHeight: ChromeSpec.titleBarHeight(compact) - Metrics.space6

    Accessible.role: Accessible.PageTabList

    // Horizontal clip prevents narrow strips from painting over window buttons while leaving room for FocusRing.
    Item {
        id: clipHost

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: -Metrics.focusOffset
        anchors.bottomMargin: -Metrics.focusOffset
        clip: true

        Row {
            id: tabRow

            anchors.verticalCenter: parent.verticalCenter
            height: root.height
            spacing: root._gap

            Repeater {
                model: root.tabs ?? []

                delegate: T.AbstractButton {
                    id: slot

                    required property int index
                    required property var modelData

                    readonly property bool _isCurrent: index === root.currentIndex
                    readonly property bool _isUrgent: modelData.urgent === true
                    readonly property bool _isClosable: modelData.closable !== false
                    readonly property bool _showClose: _isClosable && (_isCurrent || hovered || closeBtn.hovered)

                    width: root._tabWidth
                    height: tabRow.height
                    padding: 0
                    hoverEnabled: true
                    onClicked: root.tabSelected(slot.index)

                    Accessible.role: Accessible.PageTab
                    Accessible.name: modelData.title ?? ""
                    Accessible.selected: _isCurrent

                    background: Rectangle {
                        radius: ChromeSpec.buttonRadius(root.compact)
                        color: {
                            if (slot._isCurrent) {
                                if (root.focused)
                                    return Theme.tint(Theme.accent, Theme.dark ? 0.16 : 0.12);
                                return Theme.tint(Theme.text, Theme.dark ? 0.08 : 0.06);
                            }
                            if (slot.hovered)
                                return Theme.hover;
                            return "transparent";
                        }
                        border.width: slot._isCurrent ? Metrics.lineWidth : 0
                        border.color: root.focused ? Theme.tint(Theme.accent, 0.36) : Theme.line

                        Behavior on color {
                            Tint {}
                        }

                        // Bottom accent bar marks the active tab inside the integrated strip.
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.max(12, parent.width - Metrics.space16)
                            height: Metrics.space2
                            radius: 1
                            visible: slot._isCurrent
                            color: slot._isUrgent ? Theme.danger : (root.focused ? Theme.accent : Theme.muted)
                        }

                        FocusRing {
                            target: slot
                            around: parent.radius
                        }
                    }

                    contentItem: Item {
                        Row {
                            id: leading

                            anchors.left: parent.left
                            anchors.leftMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: slot._isUrgent
                                width: Metrics.space6
                                height: Metrics.space6
                                radius: width / 2
                                color: Theme.danger
                            }

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: (slot.modelData.icon ?? "") !== ""
                                name: slot.modelData.icon ?? ""
                                size: root.compact ? 12 : 14
                                color: slot._isUrgent ? Theme.danger : (slot._isCurrent && root.focused ? Theme.text : Theme.muted)
                                opacity: root.focused ? 1 : ChromeSpec.unfocusedTitleOpacity
                            }
                        }

                        Text {
                            anchors.left: leading.right
                            anchors.leftMargin: leading.width > 0 ? Metrics.space6 : 0
                            anchors.right: closeBtn.visible ? closeBtn.left : parent.right
                            anchors.rightMargin: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            text: slot.modelData.title ?? ""
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: slot._isCurrent && root.focused ? Theme.text : Theme.muted
                            opacity: root.focused ? 1 : ChromeSpec.unfocusedTitleOpacity
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: slot._isCurrent ? Metrics.weightStrong : Metrics.weightBody

                            Behavior on color {
                                Tint {}
                            }
                        }

                        T.AbstractButton {
                            id: closeBtn

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space4
                            anchors.verticalCenter: parent.verticalCenter
                            width: root.compact ? 16 : 18
                            height: width
                            padding: 0
                            visible: slot._showClose
                            hoverEnabled: true
                            onClicked: root.tabClosed(slot.index)

                            Accessible.role: Accessible.Button
                            Accessible.name: qsTr("Close %1").arg(slot.modelData.title ?? "")

                            background: Rectangle {
                                radius: Math.max(0, Metrics.radiusInner - 1)
                                color: closeBtn.down ? Theme.danger : (closeBtn.hovered ? Theme.tint(Theme.danger, 0.2) : "transparent")

                                Behavior on color {
                                    Tint {}
                                }

                                FocusRing {
                                    target: closeBtn
                                    around: parent.radius
                                }
                            }

                            contentItem: Item {
                                Shape {
                                    anchors.centerIn: parent
                                    width: 10
                                    height: 10
                                    preferredRendererType: Shape.CurveRenderer

                                    ShapePath {
                                        strokeColor: closeBtn.down ? Theme.ink : (closeBtn.hovered ? Theme.danger : Theme.muted)
                                        fillColor: "transparent"
                                        strokeWidth: Metrics.iconStroke
                                        capStyle: ShapePath.RoundCap
                                        joinStyle: ShapePath.RoundJoin

                                        PathSvg {
                                            path: "M7 7 L17 17 M17 7 L7 17"
                                        }
                                    }

                                    transform: Scale {
                                        xScale: 10 / 24
                                        yScale: 10 / 24
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Overflow pill shows hidden tabs when a column holds many windows.
            Rectangle {
                visible: root.overflowCount > 0
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: parent.height - Metrics.space4
                radius: ChromeSpec.buttonRadius(root.compact)
                color: Theme.tint(Theme.field, 0.9)
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Text {
                    anchors.centerIn: parent
                    text: "+" + root.overflowCount
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightStrongMono
                }
            }
        }
    }

    // Drag-to-tab drop highlight renders an accent rail and subtle insertion zone.
    Item {
        id: dropMarker

        readonly property int _clamped: Math.max(0, Math.min(root._tabCount, root.dropHighlightIndex))
        readonly property real _slotX: _clamped * (root._tabWidth + root._gap) - root._gap / 2

        visible: root.dropHighlightIndex >= 0
        x: Math.max(0, Math.min(Math.max(0, root.width - width), _slotX - width / 2))
        anchors.verticalCenter: parent.verticalCenter
        width: 10
        height: root.height

        Rectangle {
            anchors.fill: parent
            radius: Metrics.radiusInner
            color: Theme.tint(Theme.accent, Theme.dark ? 0.24 : 0.18)
        }

        Rectangle {
            anchors.centerIn: parent
            width: Metrics.space2
            height: parent.height - Metrics.space4
            radius: 1
            color: Theme.accent
        }
    }
}
