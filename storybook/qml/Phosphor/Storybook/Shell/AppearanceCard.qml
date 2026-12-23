// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// A card of an Appearance page: a heading and its rows.
Rectangle {
    id: root

    property string title
    default property alias rows: body.data

    width: parent ? parent.width : implicitWidth
    implicitWidth: 480
    implicitHeight: body.implicitHeight + 2 * Metrics.padCard
    radius: Metrics.radiusCard
    color: Theme.card
    border.width: Metrics.lineWidth
    border.color: Theme.line

    Column {
        id: body

        x: Metrics.padCard
        y: Metrics.padCard
        width: root.width - 2 * Metrics.padCard
        spacing: Metrics.gap

        Text {
            text: root.title
            textFormat: Text.PlainText
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textHeading
            font.weight: Metrics.weightStrong
        }
    }
}
