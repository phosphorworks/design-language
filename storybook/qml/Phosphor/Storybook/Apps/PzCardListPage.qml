// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// A row for each event of one kind. The first group has the values for all the events. An event
// uses these values until the user changes one in its row. A changed row shows the reset button,
// so the page needs no switch and no sentence about where a value comes from.
Column {
    id: root

    property string variant
    property string tab
    property string page

    readonly property bool motion: page === "animations-motion"

    readonly property string all: (motion ? ({
                "Windows": "All windows",
                "Dragging": "A dragged window",
                "Scrolling": "All scrolling events",
                "Side panels": "All side panels",
                "Widgets": "All widgets",
                "Editor": "All editor events"
            }) : ({
                "Windows": "All windows",
                "OSDs": "All OSDs",
                "Overlays": "All overlays",
                "Desktop": "All desktop events",
                "Shell": "All shell surfaces"
            }))[tab] ?? "All events"
    readonly property var events: (motion ? ({
                "Windows": ["Placed", "Released", "Layout switched"],
                "Dragging": [],
                "Scrolling": ["Strip scrolled", "Tab switched"],
                "Side panels": ["Slide in", "Slide out", "Fade in"],
                "Widgets": ["Hover", "Press", "Toggle on"],
                "Editor": ["Snap into a zone", "Snap out of a zone", "Resize in a zone"]
            }) : ({
                "Windows": ["Opened", "Closed", "Minimized"],
                "OSDs": ["Shown", "Emphasized", "Hidden"],
                "Overlays": ["Zone selector shown", "Zone selector hidden", "Layout picker shown"],
                "Desktop": ["Desktop switched", "Peeked at desktop"],
                "Shell": ["Applet popup shown", "Applet popup hidden"]
            }))[tab] ?? []

    spacing: Metrics.gapSection

    component CurveValue: Row {
        property alias x1: thumb.x1
        property alias y1: thumb.y1
        property alias x2: thumb.x2
        property alias y2: thumb.y2
        property string text

        spacing: Metrics.space12

        CurveEditor {
            id: thumb

            anchors.verticalCenter: parent.verticalCenter
            width: 60
            height: 32
            plain: true
            low: -0.3
            high: 1.4
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: parent.text
            color: Theme.text
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textBody
            font.weight: Metrics.weightBody
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            text: "Edit"
            Accessible.name: "Edit the curve"
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: root.all

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Curve"

                CurveValue {
                    text: "Standard, out"
                }
            }

            SettingRow {
                text: "Duration"

                Slider {
                    from: 50
                    to: 2000
                    stepSize: 10
                    value: 150
                    suffix: "ms"
                    Accessible.name: "Duration"
                }
            }

            SettingRow {
                text: "Effect"

                ComboBox {
                    model: ["No effect", "Fade and scale", "Slide", "Glitch", "Burn"]
                    currentIndex: 1
                    Accessible.name: "Effect"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        text: "Events"
        visible: root.events.length > 0

        SettingGroup {
            width: parent.width

            Repeater {
                model: root.events

                ExpandRow {
                    id: event

                    required property int index
                    required property string modelData
                    // The second event has a curve and an effect of its own.
                    readonly property bool own: index === 1

                    text: modelData
                    expanded: own && root.variant !== "closed"

                    trailing: Text {
                        text: event.own ? "Overshoot, 240 ms, Glitch" : "Same as " + root.all.toLowerCase()
                        color: event.own ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    SettingRow {
                        text: "Curve"
                        modified: true

                        CurveValue {
                            x1: 0.18
                            y1: 0.89
                            x2: 0.32
                            y2: 1.28
                            text: "Overshoot, out"
                        }
                    }

                    SettingRow {
                        text: "Duration"
                        modified: true

                        Slider {
                            from: 50
                            to: 2000
                            stepSize: 10
                            value: 240
                            suffix: "ms"
                            Accessible.name: "Duration"
                        }
                    }

                    SettingRow {
                        text: "Effect"
                        modified: true

                        ComboBox {
                            model: ["No effect", "Fade and scale", "Slide", "Glitch", "Burn"]
                            currentIndex: 3
                            Accessible.name: "Effect"
                        }
                    }

                    SettingRow {
                        text: "Glitch strength"

                        Slider {
                            from: 0
                            to: 1
                            stepSize: 0.01
                            value: 0.35
                            decimals: 2
                            Accessible.name: "Glitch strength"
                        }
                    }
                }
            }
        }
    }
}
