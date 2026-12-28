// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook.Wallpaper

// The properties of one icon of the desktop, or of several. `facts` is a list of [name, value, mono]:
// a path and a command have the font of code. `look` is the content of a picture file.
//
// An app also has the switch that allows it to start. `launch` is "" for all other icons, and "allowed"
// or "blocked" for an app.
DialogCard {
    id: root

    property var facts: []
    property var look: null
    property string launch

    signal launchToggled(bool allowed)

    width: 440
    color: Theme.shellSurface
    acceptText: "Close"
    rejectText: ""

    WallpaperPicture {
        width: parent.width
        height: 150
        visible: root.look !== null
        look: root.look ?? DesktopSamples.coastLook
        radius: Metrics.radiusCard
    }

    SettingGroup {
        width: parent.width

        Repeater {
            model: root.facts

            SettingRow {
                id: fact

                required property var modelData

                text: modelData[0]
                Accessible.description: modelData[1]

                Text {
                    width: Math.min(implicitWidth, 270)
                    text: fact.modelData[1]
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                    horizontalAlignment: Text.AlignRight
                    color: Theme.muted
                    font.family: fact.modelData[2] === true ? Metrics.fontMono : Metrics.fontUi
                    font.pixelSize: fact.modelData[2] === true ? Metrics.textLabel : Metrics.textBody
                    font.weight: Metrics.weightBody
                }
            }
        }

        SettingRow {
            visible: root.launch !== ""
            text: "Allow launching"

            Switch {
                checked: root.launch === "allowed"
                Accessible.name: "Allow launching"
                onToggled: root.launchToggled(checked)
            }
        }
    }
}
