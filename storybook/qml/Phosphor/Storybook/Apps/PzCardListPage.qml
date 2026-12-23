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

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property string tab
    property string page

    readonly property bool motion: page === "animations-motion"

    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    // The scrolling events have no group of their own. They use the values of the General page.
    readonly property bool grouped: !(motion && tab === "Scrolling")
    readonly property string all: (motion ? ({
                "Windows": "All windows",
                "Dragging": "Dragged windows",
                "Scrolling": "General",
                "Side panels": "All side panels",
                "Controls": "All controls",
                "Mullion": "All events of Mullion"
            }) : ({
                "Windows": "All windows",
                "On-screen displays": "All on-screen displays",
                "Overlays": "All overlays",
                "Workspaces": "All workspaces",
                "Shell": "All shell surfaces"
            }))[tab] ?? "All events"
    readonly property var events: (motion ? ({
                "Windows": ["Placed", "Released", "New layout"],
                "Dragging": [],
                "Scrolling": ["Strip moves", "Tab changes"],
                "Side panels": ["Slide in", "Slide out", "Fade in", "Fade out"],
                "Controls": ["Hover", "Press", "Switch on", "Switch off", "Badge shows", "Badge hides", "Badge pulses", "Tint", "Dim", "Fade in", "Fade out", "New order", "Row opens", "Row closes", "Progress", "Zone below the pointer", "Zone below the pointer, size", "Zone below the pointer, border", "Flash after a change of layout", "Pointer over a control", "Pointer click"],
                "Mullion": ["Fill into a zone", "Fill out of a zone", "Drag to a new size"]
            }) : ({
                "Windows": ["Opened", "Closed", "Minimized", "Focused"],
                "On-screen displays": ["Shown", "Shown again", "Hidden"],
                "Overlays": ["Drag selector shown", "Drag selector hidden", "Layout picker shown", "Layout picker hidden", "Window picker shown", "Window picker hidden", "List of the shortcuts shown", "List of the shortcuts hidden"],
                "Workspaces": ["Workspace changes", "Desktop shows"],
                "Shell": ["Popup of the bar shown", "Popup of the bar hidden"]
            }))[tab] ?? []

    spacing: Metrics.gapSection

    component CurveValue: Row {
        property alias x1: thumb.x1
        property alias y1: thumb.y1
        property alias x2: thumb.x2
        property alias y2: thumb.y2
        property string text
        // The event of the curve.
        property string event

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
            Accessible.name: "Customize the curve, " + parent.event
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.grouped
        text: root.all

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Kind of the curve"

                ComboBox {
                    model: ["Easing", "Spring"]
                    Accessible.name: "Kind of the curve"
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
                    event: root.all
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
                    model: ["None", "Fade and scale", "Slide", "Glitch", "Burn"]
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
                        text: event.own ? "Overshoot, 240 ms, Glitch" : "As " + root.all
                        color: event.own ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    SettingRow {
                        text: "Kind of the curve"

                        ComboBox {
                            model: ["Easing", "Spring"]
                            Accessible.name: "Kind of the curve, " + event.modelData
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
                            text: "Overshoot"
                            event: event.modelData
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
                            Accessible.name: "Duration, " + event.modelData
                        }
                    }

                    SettingRow {
                        text: "Shader pack"
                        modified: true

                        ComboBox {
                            model: ["None", "Fade and scale", "Slide", "Glitch", "Burn"]
                            currentIndex: 3
                            Accessible.name: "Shader pack, " + event.modelData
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
                            Accessible.name: "Glitch strength, " + event.modelData
                        }
                    }
                }
            }
        }
    }

    // The Windows tab of Transitions has one more row.
    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        visible: sections.length > 0
        page: root.page
        tab: root.tab
        variant: root.variant
        modules: root.modules
        modes: root.modes
    }
}
