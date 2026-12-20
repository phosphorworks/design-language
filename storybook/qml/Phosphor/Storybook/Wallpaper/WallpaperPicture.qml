// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Effects
import Phosphor.Design
import Phosphor.Storybook

// One sample picture of WallpaperSamples: a tile of the picker, a screen in a small map, or the
// wallpaper of a desktop. `look` is { kind, tone, colors, seed }. The drawing has the shape of a
// screen, 16 to 9, and it covers the item. `shift` moves the drawing in an item that is less wide,
// from -1 to 1. A row of pictures uses it for parallax: a picture moves less than its frame.
//
// When `look` changes, `change` selects how the new picture replaces the old one: "none", "fade",
// "wipe", "slide" or "grow". A wipe and a slide start at the top, where the bar is. A circle grows
// from `origin`. `speed` is "slow", "normal" or "fast". The edge of a wipe, the picture of a slide
// and the circle move on a spring that does not go past its target. With reduced motion, each
// change is a fade. `changing` is true during a change.
//
// The software renderer has no effects. It shows square corners, and "grow" is a fade.
Item {
    id: root

    property var look
    property real radius: 0
    property real shift: 0
    property string change: "none"
    property string speed: "normal"
    property point origin: Qt.point(width / 2, 0)
    readonly property bool changing: _old !== null

    readonly property bool _effects: GraphicsInfo.api !== GraphicsInfo.Software
    readonly property bool _round: _effects && radius > 0
    // The speeds of a change, as the omega of its spring. They are slower than the trail spring,
    // because the picture is the largest item on the screen.
    readonly property real _omega: (speed === "slow" ? 3 : speed === "fast" ? 8 : 5) / Motion.slow
    readonly property string _change: Session.capture && !root._play ? "none" : Motion.reduced && change !== "none" ? "fade" : change === "grow" && !_effects ? "fade" : change
    // A capture shows the end of a change. A story that plays a change sets this.
    property bool _play: false
    property var _shown: null
    property var _old: null
    property real _progress: 1

    function play() {
        _play = true;
    }

    Component.onCompleted: _shown = look
    onLookChanged: {
        if (look === _shown)
            return;
        mover.stop();
        fader.stop();
        if (_change === "none" || !_shown) {
            _shown = look;
            _old = null;
            _progress = 1;
            return;
        }
        _old = _shown;
        _shown = look;
        _progress = 0;
        if (_change === "fade")
            fader.start();
        else
            mover.start();
    }

    SpringAnimation {
        id: mover

        target: root
        property: "_progress"
        to: 1
        spring: Motion.springFor(root._omega, 1)
        damping: Motion.dampingFor(root._omega, 1)
        epsilon: 0.002
        onFinished: root._old = null
    }

    Fade {
        id: fader

        target: root
        property: "_progress"
        to: 1
        duration: Motion.glowFade
        onFinished: root._old = null
    }

    // The drawing of one look, at the size of a screen that covers the item.
    component Drawing: Item {
        id: drawing

        property var look
        readonly property color _c0: look ? look.colors[0] : "transparent"
        readonly property color _c1: look ? look.colors[1] : "transparent"
        readonly property color _c2: look ? look.colors[2] : "transparent"
        readonly property color _c3: look ? look.colors[3] : "transparent"
        readonly property string kind: look ? look.kind : ""
        readonly property real seed: look ? look.seed : 0
        readonly property real w: width
        readonly property real h: height

        // A number from 0 to 1 that is always the same for one look and one `key`.
        function chance(key: int): real {
            const value = Math.sin(seed * 91.7 + key * 12.9898) * 43758.5453;
            return value - Math.floor(value);
        }

        function mix(a: color, b: color, part: real): color {
            return Qt.rgba(a.r + (b.r - a.r) * part, a.g + (b.g - a.g) * part, a.b + (b.b - a.b) * part, 1);
        }

        width: Math.max(root.width, root.height * 16 / 9)
        height: width * 9 / 16
        x: -(width - root.width) / 2 * (1 + Math.max(-1, Math.min(1, root.shift)))
        y: -(height - root.height) / 2

        // The sky, or the ground of an abstract picture.
        Rectangle {
            anchors.fill: parent

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: drawing.kind === "dunes" ? drawing._c0 : drawing.kind === "horizon" ? drawing._c1 : drawing.kind === "strata" ? drawing._c0 : drawing._c3
                }

                GradientStop {
                    position: 1
                    color: drawing.kind === "dunes" ? drawing._c1 : drawing.kind === "horizon" ? drawing._c0 : drawing.kind === "strata" ? drawing.mix(drawing._c0, drawing._c1, 0.5) : drawing.kind === "orbit" ? drawing._c2 : drawing.mix(drawing._c3, drawing._c2, 0.7)
                }
            }
        }

        // The sun or the moon.
        Rectangle {
            readonly property real size: drawing.h * (drawing.kind === "horizon" ? 0.34 : drawing.kind === "orbit" ? 0.16 : 0.2)

            visible: drawing.kind !== "aurora"
            x: drawing.w * (0.2 + 0.6 * drawing.chance(1)) - size / 2
            y: drawing.h * (drawing.kind === "horizon" ? 0.6 : drawing.kind === "orbit" ? 0.5 : 0.3) - size / 2
            width: size
            height: size
            radius: size / 2
            color: drawing.kind === "orbit" ? drawing._c1 : drawing.kind === "night" ? drawing._c0 : Qt.lighter(drawing._c0, 1.12)
        }

        // The rings of an orbit, around its planet.
        Repeater {
            model: drawing.kind === "orbit" ? 4 : 0

            Rectangle {
                required property int index
                readonly property real size: drawing.h * (0.34 + 0.2 * index)

                x: drawing.w * (0.2 + 0.6 * drawing.chance(1)) - size / 2
                y: drawing.h * 0.5 - size / 2
                width: size
                height: size
                radius: size / 2
                color: "transparent"
                border.width: Math.max(1, drawing.h * 0.008)
                border.color: Theme.tint(drawing._c0, 0.55 - 0.12 * index)
            }
        }

        // The stars of a night.
        Repeater {
            model: drawing.kind === "night" ? 9 : 0

            Rectangle {
                required property int index
                readonly property real size: Math.max(1, drawing.h * (0.008 + 0.012 * drawing.chance(20 + index)))

                x: drawing.w * drawing.chance(40 + index)
                y: drawing.h * 0.55 * drawing.chance(60 + index)
                width: size
                height: size
                radius: size / 2
                color: Theme.tint(drawing._c0, 0.5 + 0.5 * drawing.chance(80 + index))
            }
        }

        // The curtains of an aurora.
        Repeater {
            model: drawing.kind === "aurora" ? 7 : 0

            Rectangle {
                required property int index

                x: drawing.w * (index / 7 + 0.02 * drawing.chance(index))
                width: drawing.w / 7 * (0.7 + 0.5 * drawing.chance(10 + index))
                height: drawing.h * (0.4 + 0.5 * drawing.chance(30 + index))

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Theme.tint(index % 2 ? drawing._c1 : drawing._c0, 0.05)
                    }

                    GradientStop {
                        position: 0.65
                        color: Theme.tint(index % 2 ? drawing._c0 : drawing._c1, 0.55)
                    }

                    GradientStop {
                        position: 1
                        color: "transparent"
                    }
                }
            }
        }

        // The sea of a horizon, with the light of the sun on it.
        Rectangle {
            visible: drawing.kind === "horizon"
            y: drawing.h * 0.6
            width: drawing.w
            height: drawing.h * 0.4

            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: drawing._c2
                }

                GradientStop {
                    position: 1
                    color: drawing._c3
                }
            }

            Repeater {
                model: drawing.kind === "horizon" ? 4 : 0

                Rectangle {
                    required property int index

                    x: drawing.w * (0.2 + 0.6 * drawing.chance(1)) - width / 2
                    y: drawing.h * (0.035 + 0.075 * index)
                    width: drawing.h * (0.3 - 0.06 * index)
                    height: Math.max(1, drawing.h * 0.016)
                    radius: height / 2
                    color: Theme.tint(drawing._c0, 0.6 - 0.12 * index)
                }
            }
        }

        // The hills of a dune, the layers of a strata and the ridge of a night or an aurora. A
        // hill is the top of a large circle. A layer of a strata is a plane with a small slope.
        Repeater {
            model: drawing.kind === "dunes" ? 3 : drawing.kind === "strata" ? 5 : drawing.kind === "night" || drawing.kind === "aurora" ? 2 : 0

            Rectangle {
                id: layer

                required property int index
                readonly property bool flat: drawing.kind === "strata"
                readonly property int count: flat ? 5 : drawing.kind === "dunes" ? 3 : 2
                readonly property real part: count > 1 ? index / (count - 1) : 0
                readonly property real level: flat ? 0.34 + 0.14 * index : drawing.kind === "dunes" ? 0.5 + 0.15 * index : 0.74 + 0.1 * index
                readonly property real size: drawing.w * (flat ? 2 : 1.3 + 1.2 * drawing.chance(100 + index))

                x: flat ? -drawing.w / 2 : drawing.w * (0.15 + 0.7 * drawing.chance(120 + index)) - size / 2
                y: drawing.h * level
                width: size
                height: size
                radius: flat ? 0 : size / 2
                rotation: flat ? 7 * (drawing.chance(140 + index) - 0.5) : 0
                transformOrigin: Item.Top
                color: flat ? drawing.mix(drawing._c1, drawing._c3, part) : drawing.kind === "dunes" ? drawing.mix(drawing._c2, drawing._c3, part) : drawing.mix(drawing._c3, Qt.darker(drawing._c3, 1.6), 0.4 + 0.6 * part)
            }
        }
    }

    Item {
        id: frame

        anchors.fill: parent
        clip: true
        // The effect below draws the frame with the round corners.
        visible: !root._round

        // The picture that goes away. A slide pushes it out.
        Loader {
            width: root.width
            height: root.height
            y: root._change === "slide" ? root._progress * root.height : 0
            active: root._old !== null

            sourceComponent: Drawing {
                look: root._old
            }
        }

        // The picture that comes. A wipe shows it from the top to an edge that moves down.
        Item {
            id: incoming

            width: root.width
            height: root._change === "wipe" ? Math.round(root._progress * root.height) : root.height
            y: root._change === "slide" ? (root._progress - 1) * root.height : 0
            // During "grow", the circle shows the picture, and the opacity hides this item. A
            // change of `visible` in a frame that an effect draws does not draw the frame again.
            opacity: root._change === "grow" && root.changing ? 0 : root._change === "fade" ? root._progress : 1
            clip: root._change === "wipe"

            Drawing {
                look: root._shown
            }
        }

        // The circle of "grow", and the picture inside it.
        Loader {
            anchors.fill: parent
            active: root._change === "grow" && root.changing

            sourceComponent: Item {
                // The effect hides its source. Thus the circle has a picture of its own, and
                // the picture of the frame shows again when the change ends. The picture is in
                // an item with the size of the frame, because the effect shows the full source.
                Item {
                    id: grown

                    anchors.fill: parent
                    clip: true
                    visible: false

                    Drawing {
                        look: root._shown
                    }
                }

                Item {
                    id: circle

                    anchors.fill: parent
                    layer.enabled: true
                    visible: false

                    Rectangle {
                        // The distance to the corner that is farthest from the origin.
                        readonly property real reach: Math.hypot(Math.max(root.origin.x, root.width - root.origin.x), Math.max(root.origin.y, root.height - root.origin.y))

                        x: root.origin.x - width / 2
                        y: root.origin.y - width / 2
                        width: 2 * reach * root._progress
                        height: width
                        radius: width / 2
                    }
                }

                MultiEffect {
                    anchors.fill: parent
                    source: grown
                    maskEnabled: true
                    maskSource: circle
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
            }
        }
    }

    Item {
        id: corners

        anchors.fill: parent
        layer.enabled: root._round
        visible: false

        Rectangle {
            anchors.fill: parent
            radius: root.radius
        }
    }

    Loader {
        anchors.fill: parent
        active: root._round

        sourceComponent: MultiEffect {
            source: frame
            maskEnabled: true
            maskSource: corners
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
    }
}
