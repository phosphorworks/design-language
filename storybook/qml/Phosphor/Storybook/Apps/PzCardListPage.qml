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

    // The scrolling events have no group of their own. They use the defaults of the General page.
    readonly property bool grouped: !(motion && tab === "Scrolling")
    readonly property string all: (motion ? ({
                "Windows": "All Windows",
                "Dragging": "Dragged",
                "Scrolling": "the global defaults",
                "Side panels": "All Side Panels",
                "Widgets": "All Widget Events",
                "Editor": "All Editor Events"
            }) : ({
                "Windows": "All Windows",
                "OSDs": "All OSDs",
                "Overlays": "All Overlays",
                "Desktop": "All Desktop Events",
                "Shell": "All Shell Surfaces"
            }))[tab] ?? "All events"
    readonly property var events: (motion ? ({
                "Windows": ["Placed", "Released", "Layout Switched"],
                "Dragging": [],
                "Scrolling": ["Strip Scrolled", "Tab Switched"],
                "Side panels": ["Slide In", "Slide Out", "Fade In", "Fade Out"],
                "Widgets": ["Hover", "Press", "Toggle On", "Toggle Off", "Show (badge)", "Hide (badge)", "Pulse (badge)", "Tint", "Dim", "Fade In", "Fade Out", "Reorder", "Expand (accordion)", "Collapse (accordion)", "Progress", "Zone Highlight", "Zone Highlight: Pop", "Zone Highlight: Border", "Zone Overlay: Layout-Switch Flash", "Cursor Hover", "Cursor Click"],
                "Editor": ["Snap Into Zone (Fill Preview)", "Snap Out of Zone", "Snap Resize (Drag Preview)"]
            }) : ({
                "Windows": ["Opened", "Closed", "Minimized", "Focused"],
                "OSDs": ["Shown", "Emphasized", "Hidden"],
                "Overlays": ["Zone Selector Shown", "Zone Selector Hidden", "Layout Picker Shown", "Layout Picker Hidden", "Snap Assist Shown", "Snap Assist Hidden", "Shortcut Cheatsheet Shown", "Shortcut Cheatsheet Hidden"],
                "Desktop": ["Desktop Switched", "Peeked at Desktop"],
                "Shell": ["Applet Popup Shown", "Applet Popup Hidden"]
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
            text: "Customize…"
            Accessible.name: "Customize the curve"
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.grouped
        text: root.all

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Timing mode"

                ComboBox {
                    model: ["Easing", "Spring"]
                    Accessible.name: "Timing mode"
                }
            }

            SettingRow {
                text: "Curve"

                CurveValue {
                    x1: 0.22
                    y1: 0.61
                    x2: 0.36
                    y2: 1
                    text: "Custom"
                }
            }

            SettingRow {
                text: "Duration"

                Slider {
                    from: 50
                    to: 2000
                    stepSize: 10
                    value: 320
                    suffix: "ms"
                    Accessible.name: "Duration"
                }
            }

            SettingRow {
                text: "Shader pack"

                ComboBox {
                    model: ["No effect", "Fade and scale", "Slide", "Glitch", "Burn"]
                    currentIndex: 1
                    Accessible.name: "Shader pack"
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
                        text: event.own ? "Overshoot, 240 ms, Glitch" : "Same as " + root.all
                        color: event.own ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    SettingRow {
                        text: "Timing mode"

                        ComboBox {
                            model: ["Easing", "Spring"]
                            Accessible.name: "Timing mode of " + event.modelData
                        }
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
                        text: "Shader pack"
                        modified: true

                        ComboBox {
                            model: ["No effect", "Fade and scale", "Slide", "Glitch", "Burn"]
                            currentIndex: 3
                            Accessible.name: "Shader pack"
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
