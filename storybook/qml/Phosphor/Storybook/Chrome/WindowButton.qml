// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T
import Phosphor.Design

// Phosphor window action button with 1.7 stroke vectors on the 24 unit icon grid.
// Every action stays quiet at rest, and close shows danger tint only on hover or press.
T.AbstractButton {
    id: control

    // Supported kinds: "minimize", "maximize", "restore", "close", "pin" and "float".
    property string kind: "close"
    property bool compact: Metrics.compact
    property bool focused: true
    property bool active: false
    // Optional preview override ("hover" or "press") for static anatomy frames.
    property string demoState: ""

    readonly property bool _isClose: kind === "close"
    readonly property bool _hovered: hovered || demoState === "hover"
    readonly property bool _pressed: down || demoState === "press"
    readonly property real _iconSize: ChromeSpec.buttonIconSize(compact)
    readonly property real _scale: _iconSize / 24

    readonly property string _label: {
        if (kind === "minimize")
            return qsTr("Minimize");
        if (kind === "maximize")
            return qsTr("Maximize");
        if (kind === "restore")
            return qsTr("Restore");
        if (kind === "pin")
            return qsTr("Pin window");
        if (kind === "float")
            return qsTr("Float window");
        return qsTr("Close");
    }

    readonly property string _glyphPath: {
        if (kind === "minimize")
            return "M6 12 H18";
        if (kind === "maximize")
            return "M6.5 6.5 H17.5 V17.5 H6.5 Z";
        if (kind === "restore")
            return "M9 6.5 H17.5 V15 M6.5 9 H15 V17.5 H6.5 Z";
        if (kind === "pin")
            return "M8.5 5.5 H15.5 L14.5 11.5 L17 14 H7 L9.5 11.5 Z M12 14 V19";
        if (kind === "float")
            return "M5.5 8.5 H14.5 V17.5 H5.5 Z M10 5.5 H18.5 V14";
        return "M7 7 L17 17 M17 7 L7 17";
    }

    readonly property color _fillColor: {
        if (_isClose) {
            if (_pressed)
                return Theme.danger;
            if (_hovered)
                return Theme.tint(Theme.danger, Theme.dark ? 0.22 : 0.16);
            return "transparent";
        }
        if (_pressed)
            return Theme.tint(Theme.text, Theme.dark ? 0.16 : 0.14);
        if (_hovered)
            return Theme.hover;
        if (active)
            return Theme.tint(Theme.accent, Theme.dark ? 0.2 : 0.15);
        return "transparent";
    }

    readonly property color _glyphColor: {
        if (_isClose) {
            if (_pressed)
                return Theme.ink;
            if (_hovered)
                return Theme.danger;
        }
        if (_hovered || _pressed)
            return Theme.text;
        if (active)
            return Theme.accent;
        return focused ? Theme.muted : Theme.tint(Theme.muted, ChromeSpec.unfocusedButtonOpacity);
    }

    implicitWidth: ChromeSpec.buttonSize(compact)
    implicitHeight: ChromeSpec.buttonSize(compact)
    hoverEnabled: true
    scale: _pressed ? Metrics.pressScaleSmall : 1

    Accessible.role: Accessible.Button
    Accessible.name: _label

    Behavior on scale {
        SnapSpring {
            epsilon: 0.002
        }
    }

    background: Rectangle {
        radius: ChromeSpec.buttonRadius(control.compact)
        color: control._fillColor

        Behavior on color {
            Tint {}
        }

        FocusRing {
            target: control
            around: parent.radius
        }
    }

    contentItem: Item {
        Shape {
            anchors.centerIn: parent
            width: control._iconSize
            height: control._iconSize
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: control._glyphColor
                fillColor: "transparent"
                strokeWidth: Metrics.iconStroke
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg {
                    path: control._glyphPath
                }

                Behavior on strokeColor {
                    Tint {}
                }
            }

            transform: Scale {
                xScale: control._scale
                yScale: control._scale
            }
        }
    }
}
