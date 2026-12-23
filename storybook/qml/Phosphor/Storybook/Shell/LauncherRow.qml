// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// One result of the launcher: an app, a window, an action or an emoji.
T.AbstractButton {
    id: rowItem

    // { icon, name, detail, kind, glyph, subtitle }. `detail` is the kind, at the right.
    required property var entry
    property bool isCurrent: false
    property bool copied: false

    implicitHeight: Metrics.listRowHeight
    hoverEnabled: true

    Accessible.role: Accessible.ListItem
    Accessible.name: entry.name
    Accessible.selected: isCurrent

    background: Rectangle {
        radius: Metrics.radiusControl
        color: rowItem.isCurrent ? Theme.selected : rowItem.hovered ? Theme.hover : "transparent"

        Behavior on color {
            Tint {}
        }

        FocusRing {
            target: rowItem
            around: parent.radius
        }
    }

    contentItem: Item {
        Icon {
            id: appIcon

            x: Metrics.padRow
            anchors.verticalCenter: parent.verticalCenter
            visible: rowItem.entry.kind !== "emoji"
            name: rowItem.entry.icon ?? ""
            size: Metrics.iconSize
            color: rowItem.isCurrent ? Theme.accent : Theme.muted
        }

        Text {
            // No weight: an emoji has none.
            id: emojiLead

            x: Metrics.padRow
            width: Metrics.iconSize
            horizontalAlignment: Text.AlignHCenter
            anchors.verticalCenter: parent.verticalCenter
            visible: rowItem.entry.kind === "emoji"
            text: rowItem.entry.glyph ?? ""
            renderType: Text.NativeRendering
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textHeading
        }

        Row {
            id: titleRow

            anchors.left: appIcon.visible ? appIcon.right : emojiLead.right
            anchors.leftMargin: Metrics.iconGap
            anchors.right: rowTrail.left
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8
            clip: true

            Text {
                id: rowTitle

                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, titleRow.width)
                text: rowItem.entry.name
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textRow
                font.weight: Metrics.weightStrong
                elide: Text.ElideRight
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: (rowItem.entry.subtitle ?? "") !== ""
                width: Math.max(0, titleRow.width - rowTitle.width - Metrics.space8)
                text: rowItem.entry.subtitle ?? ""
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
                elide: Text.ElideRight
            }
        }

        Row {
            id: rowTrail

            anchors.right: parent.right
            anchors.rightMargin: Metrics.padRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8

            Chip {
                anchors.verticalCenter: parent.verticalCenter
                visible: rowItem.copied
                text: "Copied"
                iconName: "check"
                tone: "success"
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: !rowItem.copied
                text: rowItem.entry.detail ?? ""
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            Keycap {
                anchors.verticalCenter: parent.verticalCenter
                visible: rowItem.isCurrent && !rowItem.copied
                text: "↵"
            }
        }
    }
}
