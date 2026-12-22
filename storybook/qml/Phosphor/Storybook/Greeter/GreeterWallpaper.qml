// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import Phosphor.Design
import Phosphor.Storybook.Wallpaper

// The wallpaper of the greeter. `look` is a look of GreeterSamples, and WallpaperPicture draws its
// picture. A look that the samples do not have gives the built-in wallpaper. It has two lights in
// the accent color on the desktop ground, as the lock screen has, and it reads only the roles.
Item {
    id: root

    property string look
    readonly property var _look: GreeterSamples.picture(look)

    clip: true

    Rectangle {
        anchors.fill: parent
        color: Theme.desktop
        visible: root._look === null
    }

    component Light: ShapePath {
        id: light

        property real cx: 0
        property real cy: 0
        property real reach: 0

        strokeColor: "transparent"
        fillGradient: RadialGradient {
            centerX: light.cx
            centerY: light.cy
            centerRadius: light.reach
            focalX: light.cx
            focalY: light.cy

            GradientStop {
                position: 0
                color: Theme.tint(Theme.accent, 0.2)
            }
            GradientStop {
                position: 1
                color: Theme.tint(Theme.accent, 0)
            }
        }

        PathSvg {
            path: `M0 0H${root.width}V${root.height}H0Z`
        }
    }

    Shape {
        anchors.fill: parent
        visible: root._look === null

        Light {
            cx: root.width * 0.3
            cy: root.height * 0.35
            reach: root.height * 0.75
        }
        Light {
            cx: root.width * 0.8
            cy: root.height * 0.75
            reach: root.height * 0.8
        }
    }

    WallpaperPicture {
        anchors.fill: parent
        visible: root._look !== null
        look: root._look
    }
}
