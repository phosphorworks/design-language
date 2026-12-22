// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import Phosphor.Design

// The wallpaper of the greeter, as a drawing. `look` is a look of GreeterSamples: a sky, three
// ridges and a disc. A look that the samples do not have gives the built-in wallpaper. It has
// two lights in the accent color on the desktop ground, as the lock screen has.
//
// A picture is not a part of the theme, so the colors of a look are its own. The built-in
// wallpaper reads only the roles.
Item {
    id: root

    property string look
    readonly property var _look: GreeterSamples.looks[look] ?? null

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

    Rectangle {
        anchors.fill: parent
        visible: root._look !== null
        gradient: Gradient {
            GradientStop {
                position: 0
                color: root._look ? root._look.sky[0] : "transparent"
            }
            GradientStop {
                position: 0.55
                color: root._look ? root._look.sky[1] : "transparent"
            }
            GradientStop {
                position: 1
                color: root._look ? root._look.sky[2] : "transparent"
            }
        }
    }

    Rectangle {
        visible: root._look !== null
        x: root.width * 0.66 - width / 2
        y: root.height * 0.5 - height / 2
        width: root.height * 0.22
        height: width
        radius: width / 2
        color: root._look ? root._look.disc : "transparent"
    }

    // One ridge: a line of low hills from the left edge to the right edge.
    component Ridge: ShapePath {
        id: ridge

        property real top: 0.6
        property real swing: 0.08
        property real shift: 0

        strokeColor: "transparent"

        PathSvg {
            path: {
                const w = root.width, h = root.height;
                const y = part => (ridge.top + ridge.swing * Math.sin((part + ridge.shift) * Math.PI * 2)) * h;
                // The first curve has a control point. Each next curve continues it with no corner.
                let d = `M0 ${h}V${y(0)}Q${w / 8} ${y(0.125) - ridge.swing * h * 0.6} ${w / 4} ${y(0.25)}`;
                for (let i = 2; i <= 4; ++i)
                    d += `T${i / 4 * w} ${y(i / 4)}`;
                return d + `V${h}Z`;
            }
        }
    }

    Shape {
        anchors.fill: parent
        visible: root._look !== null

        Ridge {
            top: 0.62
            swing: 0.05
            shift: 0.1
            fillColor: root._look ? root._look.ridges[0] : "transparent"
        }
        Ridge {
            top: 0.74
            swing: 0.06
            shift: 0.55
            fillColor: root._look ? root._look.ridges[1] : "transparent"
        }
        Ridge {
            top: 0.87
            swing: 0.04
            shift: 0.3
            fillColor: root._look ? root._look.ridges[2] : "transparent"
        }
    }
}
