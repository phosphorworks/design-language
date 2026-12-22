// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// A sample picture of a window, for a mockup. The real shell shows the live picture. `kind` is the
// app, with the kinds of AppIconSample. `look` is a number that changes the content, so that two
// windows of one app do not look the same.
//
// The colors of the content are the colors of the sample app. They are not states of the interface.
Rectangle {
    id: root

    property string kind: "browser"
    property int look: 0

    // No red: only the dot of a window that needs the user is red.
    readonly property var _tones: ["#22b8cf", "#4c8dff", "#9b6dff", "#f0a53a"]
    readonly property color _tone: _tones[look % 4]
    readonly property bool _dark: kind === "terminal" || kind === "editor"
    readonly property color _ink: _dark ? "#c9d1e0" : Theme.muted
    readonly property bool _sided: kind === "files" || kind === "chat" || kind === "editor"
    // The lengths of the lines, as parts of the width.
    readonly property var _lines: [0.62, 0.84, 0.45, 0.73, 0.9, 0.38, 0.66, 0.52, 0.8]

    function _line(index: int): real {
        return _lines[(index + 2 * look) % _lines.length];
    }

    color: _dark ? "#141821" : Theme.surface
    radius: Metrics.radiusInner
    clip: true

    // The title bar.
    Rectangle {
        id: bar

        width: parent.width
        height: 12
        topLeftRadius: root.radius
        topRightRadius: root.radius
        color: root._dark ? "#222838" : Theme.sidebar

        Rectangle {
            visible: root.kind === "browser"
            anchors.centerIn: parent
            width: parent.width * 0.5
            height: 6
            radius: 3
            color: Theme.track
        }
    }

    // The list at the side.
    Rectangle {
        id: side

        visible: root._sided
        anchors.top: bar.bottom
        anchors.bottom: parent.bottom
        width: visible ? parent.width * 0.26 : 0
        bottomLeftRadius: root.radius
        color: root._dark ? "#1a1f2c" : Theme.sidebar

        Column {
            x: 6
            y: 7
            spacing: 6

            Repeater {
                model: 6

                Rectangle {
                    required property int index

                    width: (side.width - 12) * root._line(index)
                    height: 4
                    radius: 2
                    color: index === root.look % 6 ? root._tone : root._ink
                    opacity: index === root.look % 6 ? 1 : 0.35
                }
            }
        }
    }

    Item {
        id: page

        anchors.left: side.right
        anchors.right: parent.right
        anchors.top: bar.bottom
        anchors.bottom: parent.bottom
        anchors.margins: 8

        // A page of the web: a picture, and the text below it.
        Column {
            visible: root.kind === "browser"
            width: parent.width
            spacing: 5

            Rectangle {
                width: parent.width
                height: 34
                radius: 4

                gradient: Gradient {
                    orientation: Gradient.Horizontal

                    GradientStop {
                        position: 0
                        color: root._tone
                    }
                    GradientStop {
                        position: 1
                        color: root._tones[(root.look + 1) % 4]
                    }
                }
            }

            Repeater {
                model: 5

                Rectangle {
                    required property int index

                    width: page.width * root._line(index)
                    height: 4
                    radius: 2
                    color: root._ink
                    opacity: 0.45
                }
            }
        }

        // Lines of a terminal or of source code. Each line has two colors.
        Column {
            visible: root._dark
            width: parent.width
            spacing: 5

            Repeater {
                model: 9

                Row {
                    id: line

                    required property int index

                    x: root.kind === "editor" ? [0, 8, 16, 16, 8, 0, 8, 16, 8][index] : 0
                    spacing: 4

                    Rectangle {
                        width: 14 + 4 * (line.index % 3)
                        height: 4
                        radius: 2
                        color: root.kind === "terminal" ? "#7ee787" : root._tone
                    }
                    Rectangle {
                        width: (page.width - 60) * root._line(line.index)
                        height: 4
                        radius: 2
                        color: root._ink
                        opacity: 0.6
                    }
                }
            }
        }

        // Folders and pictures in a grid.
        Grid {
            visible: root.kind === "files"
            columns: 4
            spacing: 7

            Repeater {
                model: 12

                Rectangle {
                    required property int index

                    width: (page.width - 21) / 4
                    height: width * 0.75
                    radius: 3
                    color: (index + root.look) % 3 === 0 ? root._tone : "#5aa9ff"
                    opacity: 0.8
                }
            }
        }

        // Messages from two persons.
        Column {
            visible: root.kind === "chat"
            width: parent.width
            spacing: 5

            Repeater {
                model: 5

                Rectangle {
                    required property int index
                    readonly property bool mine: (index + root.look) % 2 === 1

                    x: mine ? page.width - width : 0
                    width: page.width * 0.7 * root._line(index)
                    height: 11
                    radius: 5
                    color: mine ? "#3ddc84" : Theme.track
                }
            }
        }

        // A cover and the list of the tracks.
        Row {
            visible: root.kind === "music"
            spacing: 10

            Rectangle {
                width: 62
                height: 62
                radius: 4

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: root._tone
                    }
                    GradientStop {
                        position: 1
                        color: "#7a3dd8"
                    }
                }
            }

            Column {
                topPadding: 4
                spacing: 8

                Repeater {
                    model: 5

                    Rectangle {
                        required property int index

                        width: 72 * root._line(index)
                        height: 4
                        radius: 2
                        color: root._ink
                        opacity: index === 1 ? 1 : 0.45
                    }
                }
            }
        }
    }

    // The edge, above the content.
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: Metrics.lineWidth
        border.color: Theme.line
    }
}
