// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The panel of one app: its windows as pictures, and the actions of the app. It opens from the
// icon of the app, in the bar or in the dock.
//
// `app` is { name, icon, titles, pinned, running }. An app that is not pinned has Pin in the
// place of Unpin. An app that does not run shows Open and omits Quit.
Column {
    id: root

    property var app: null
    // Index of a window preview whose close button stays visible for static captures.
    property int showCloseIndex: -1

    readonly property bool _running: app ? app.running !== false : true
    readonly property var _titles: app ? app.titles ?? [] : []
    readonly property var _actions: {
        const list = [["plus", _running ? "New window" : "Open"], ["pin", app && app.pinned === false ? "Pin" : "Unpin"]];
        if (_running)
            list.push(["close", "Quit"]);
        return list;
    }

    padding: Metrics.pad
    topPadding: Metrics.space8
    spacing: Metrics.gap

    Text {
        visible: Boolean(root.app) && (root.app.name ?? "") !== ""
        text: root.app ? (root.app.name ?? "") : ""
        textFormat: Text.PlainText
        color: Theme.text
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textBody
        font.weight: Metrics.weightStrong
    }

    Row {
        visible: root._titles.length > 0
        spacing: Metrics.gap

        Repeater {
            model: root._titles

            Item {
                id: card

                required property string modelData
                required property int index

                width: 150
                height: Math.round(width * 0.62) + Metrics.lineRow + Metrics.space8

                WindowThumb {
                    id: thumb

                    anchors.fill: parent
                    text: card.modelData
                    iconName: root.app ? (root.app.icon ?? "") : ""
                    down: card.index === 0
                }

                IconButton {
                    id: closeBtn

                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: Metrics.space4
                    opacity: thumb.hovered || hovered || activeFocus || card.index === root.showCloseIndex ? 1 : 0
                    iconName: "close"
                    iconSize: Metrics.iconSmall
                    text: "Close " + card.modelData
                }
            }
        }
    }

    Row {
        spacing: Metrics.space4

        Repeater {
            model: root._actions

            T.AbstractButton {
                id: act

                required property var modelData

                implicitHeight: Metrics.controlHeight
                implicitWidth: label.implicitWidth + Metrics.iconSmall + Metrics.space8 + 2 * Metrics.space10
                hoverEnabled: true

                Accessible.name: modelData[1]

                background: Rectangle {
                    radius: Metrics.radiusControl
                    color: act.hovered ? Theme.hover : "transparent"

                    FocusRing {
                        target: act
                        around: parent.radius
                    }
                }

                contentItem: Item {
                    Icon {
                        id: glyph

                        x: Metrics.space10
                        anchors.verticalCenter: parent.verticalCenter
                        name: act.modelData[0]
                        size: Metrics.iconSmall
                        color: Theme.muted
                    }

                    Text {
                        id: label

                        anchors.left: glyph.right
                        anchors.leftMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        text: act.modelData[1]
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightStrong
                    }
                }
            }
        }
    }
}
