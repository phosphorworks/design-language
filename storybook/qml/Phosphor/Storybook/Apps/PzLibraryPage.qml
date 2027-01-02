// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The library: the packs of effects, the curves and the sets that the user can use on other
// pages. A pack is a card with its name, its kind and where the app uses it. A pack has no
// picture, because its effect is motion. The dialog of a pack shows the preview.
Item {
    id: root

    property string variant
    property string tab

    implicitHeight: curves ? curveColumn.implicitHeight : sets ? setColumn.implicitHeight : 0
    onTabChanged: setMenu.shown = false
    readonly property bool curves: tab === "Curves"
    readonly property bool sets: tab === "Sets"
    readonly property bool packs: !curves && !sets
    readonly property var _decorations: [
        {
            "text": "Ambience",
            "packs": [
                {
                    "text": "Fireflies",
                    "params": 6,
                    "uses": 0
                },
                {
                    "text": "Glow",
                    "params": 8,
                    "uses": 1
                }
            ]
        },
        {
            "text": "Blur",
            "packs": [
                {
                    "text": "Frosted glass",
                    "params": 19,
                    "uses": 0
                },
                {
                    "text": "Rain on glass",
                    "params": 16,
                    "uses": 0
                }
            ]
        },
        {
            "text": "Borders",
            "packs": [
                {
                    "text": "Border",
                    "params": 11,
                    "uses": 3
                },
                {
                    "text": "Gradient border",
                    "params": 7,
                    "uses": 0
                },
                {
                    "text": "Pulse border",
                    "params": 8,
                    "uses": 0
                }
            ]
        }
    ]
    readonly property var groups: variant === "empty" ? [] : tab === "Decorations" ? _decorations : [
        {
            "text": tab === "Overlays" ? "Audio" : "Appearance",
            "packs": [
                {
                    "text": tab === "Overlays" ? "Sonic ripple" : "Fade and scale",
                    "params": 4,
                    "uses": 3
                },
                {
                    "text": "Glitch",
                    "params": 7,
                    "uses": 1
                },
                {
                    "text": "Burn",
                    "params": 9,
                    "uses": 0
                },
                {
                    "text": "Neon dissolve",
                    "params": 12,
                    "uses": 0,
                    "user": true
                }
            ]
        },
        {
            "text": "Geometry",
            "packs": [
                {
                    "text": "Slide",
                    "params": 3,
                    "uses": 2
                },
                {
                    "text": "Wobble",
                    "params": 5,
                    "uses": 0
                }
            ]
        }
    ]

    function bounceOut(t: real): real {
        const n = 7.5625;
        if (t < 1 / 2.75)
            return n * t * t;
        if (t < 2 / 2.75)
            return n * Math.pow(t - 1.5 / 2.75, 2) + 0.75;
        if (t < 2.5 / 2.75)
            return n * Math.pow(t - 2.25 / 2.75, 2) + 0.9375;
        return n * Math.pow(t - 2.625 / 2.75, 2) + 0.984375;
    }

    function springAt(speed: real, damping: real, time: real): real {
        const t = time * 1.1;
        if (damping >= 1)
            return 1 - Math.exp(-speed * t) * (1 + speed * t);
        const rate = speed * Math.sqrt(1 - damping * damping);
        return 1 - Math.exp(-damping * speed * t) * (Math.cos(rate * t) + damping * speed / rate * Math.sin(rate * t));
    }

    Column {
        width: parent.width
        visible: root.packs
        spacing: Metrics.space16

        Item {
            width: parent.width
            height: search.height

            SearchField {
                id: search

                width: 240
                text: root.variant === "empty" ? "plasma" : ""
            }

            Segmented {
                anchors.left: search.right
                anchors.leftMargin: Metrics.space12
                anchors.verticalCenter: parent.verticalCenter
                label: "Source"
                options: [
                    {
                        "value": "all",
                        "text": "All"
                    },
                    {
                        "value": "built-in",
                        "text": "Included"
                    },
                    {
                        "value": "user",
                        "text": "Mine"
                    }
                ]
                value: "all"
            }

            Button {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Add pack"
            }
        }

        Repeater {
            model: root.groups

            SettingSection {
                id: group

                required property var modelData

                width: parent.width
                text: modelData.text

                Flow {
                    width: parent.width
                    spacing: Metrics.space12

                    Repeater {
                        model: group.modelData.packs

                        Rectangle {
                            id: card

                            required property var modelData

                            width: (parent.width - 2 * Metrics.space12) / 3
                            height: 84
                            radius: Metrics.radiusCard
                            color: Theme.card

                            Row {
                                x: Metrics.padCard
                                y: Metrics.space12
                                spacing: Metrics.space8

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: card.modelData.text
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textBody
                                    font.weight: Metrics.weightStrong
                                }

                                Chip {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: card.modelData.user === true
                                    text: "Mine"
                                    iconName: "user"
                                }
                            }

                            Text {
                                x: Metrics.padCard
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Metrics.space12
                                text: card.modelData.params + " parameters"
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }

                            Chip {
                                anchors.right: parent.right
                                anchors.rightMargin: Metrics.padCard
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: Metrics.space10
                                visible: card.modelData.uses > 0
                                text: "In use"
                                iconName: "check"
                                tone: "accent"
                            }
                        }
                    }
                }
            }
        }

        EmptyState {
            width: parent.width
            height: 280
            visible: root.groups.length === 0
            iconName: "search"
            text: "No pack has this name"
        }
    }

    // The curves that the user can give to an animation.
    Column {
        id: curveColumn

        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.curves
        spacing: Metrics.gapSection

        // Each family has a curve for the start, for the end and for the two. The functions are those of the shared
        // animation library.
        SettingSection {
            text: "Included"

            SettingGroup {
                width: parent.width

                Repeater {
                    model: [["Linear", t => t], ["Sine", t => 1 - Math.cos(t * Math.PI / 2)], ["Quad", t => t * t], ["Cubic", t => t * t * t], ["Quart", t => Math.pow(t, 4)], ["Quint", t => Math.pow(t, 5)], ["Expo", t => t <= 0 ? 0 : Math.pow(2, 10 * t - 10)], ["Circular", t => 1 - Math.sqrt(Math.max(0, 1 - t * t))], ["Back", t => 2.70158 * t * t * t - 1.70158 * t * t], ["Elastic", t => t <= 0 || t >= 1 ? t : -Math.pow(2, 10 * t - 10) * Math.sin((t * 10 - 10.75) * 2 * Math.PI / 3)], ["Bounce", t => 1 - root.bounceOut(1 - t)]]

                    FamilyRow {}
                }
            }
        }

        SettingSection {
            text: "Springs"

            SettingGroup {
                width: parent.width

                Repeater {
                    model: [["Snappy", 12, 0.8], ["Smooth", 8, 1], ["Bouncy", 10, 0.5]]

                    SettingRow {
                        id: spring

                        required property var modelData

                        text: modelData[0]

                        CurvePicture {
                            samples: time => root.springAt(spring.modelData[1], spring.modelData[2], time)
                        }
                    }
                }
            }
        }

        SettingSection {
            text: "Mine"

            SettingGroup {
                width: parent.width

                CurveRow {
                    text: "Slow start"
                    points: [0.7, 0, 0.84, 0]
                    value: "0.70, 0.00, 0.84, 0.00"
                    user: true
                }

                CurveRow {
                    text: "Late overshoot"
                    points: [0.68, -0.2, 0.27, 1.4]
                    value: "0.68, -0.20, 0.27, 1.40"
                    user: true
                }
            }
        }
    }

    component CurvePicture: CurveEditor {
        width: 60
        height: 32
        plain: true
        low: -0.3
        high: 1.4
    }

    // A family of curves. `modelData` has its name and the function of its start.
    component FamilyRow: SettingRow {
        id: family

        required property var modelData
        readonly property var start: modelData[1]

        text: modelData[0]

        Row {
            spacing: Metrics.space20

            Repeater {
                model: family.text === "Linear" ? [["", family.start]] : [["In", family.start], ["Out", t => 1 - family.start(1 - t)], ["In and out", t => t < 0.5 ? family.start(2 * t) / 2 : 1 - family.start(2 - 2 * t) / 2]]

                Row {
                    id: kind

                    required property var modelData

                    spacing: Metrics.space8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: kind.modelData[0]
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    CurvePicture {
                        samples: kind.modelData[1]
                        Accessible.name: family.text + ", " + kind.modelData[0]
                    }
                }
            }
        }
    }

    component CurveRow: SettingRow {
        id: curveRow

        property var points: [0.33, 1, 0.68, 1]
        property string value
        property bool user: false

        Row {
            spacing: Metrics.space12

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: curveRow.value
                color: Theme.muted
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightBody
            }

            CurvePicture {
                anchors.verticalCenter: parent.verticalCenter
                x1: curveRow.points[0]
                y1: curveRow.points[1]
                x2: curveRow.points[2]
                y2: curveRow.points[3]
            }

            IconButton {
                anchors.verticalCenter: parent.verticalCenter
                visible: curveRow.user
                iconName: "close"
                text: "Delete " + curveRow.text
            }
        }
    }

    // The actions of a set that the user needs less often than "Use".
    ContextMenu {
        id: setMenu

        // The button that opened the menu.
        property Item opener: null

        function openAt(button: Item): void {
            const place = button.mapToItem(setMenu, 0, button.height + Metrics.space4);
            opener = button;
            accessibleName = button.text;
            open(place.x, place.y, [
                {
                    "id": "rename",
                    "label": "Rename",
                    "icon": "edit"
                },
                {
                    "id": "export",
                    "label": "Export",
                    "icon": "upload"
                }
            ]);
        }

        anchors.fill: parent
        z: 1
        onClosed: Qt.callLater(() => {
            if (opener)
                opener.forceActiveFocus(Qt.OtherFocusReason);
        })
    }

    // A set has the values of many pages. The user saves the state of the app as a set and
    // applies it again later.
    Column {
        id: setColumn

        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.sets
        spacing: Metrics.gapSection

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Current settings"

                Row {
                    spacing: Metrics.space8

                    TextField {
                        width: 170
                        height: Metrics.controlHeight
                        placeholderText: "Name"
                        Accessible.name: "Set name"
                    }

                    Button {
                        text: "Save"
                    }
                }
            }
        }

        SettingGroup {
            width: parent.width

            Repeater {
                model: [
                    {
                        "text": "Calm",
                        "parts": "Animations, 3 surfaces",
                        "active": true
                    },
                    {
                        "text": "Neon",
                        "parts": "Animations, 5 surfaces, overlay",
                        "active": false
                    },
                    {
                        "text": "No effects",
                        "parts": "Animations",
                        "active": false
                    }
                ]

                SettingRow {
                    id: setRow

                    required property var modelData
                    required property int index

                    text: modelData.text

                    Row {
                        spacing: Metrics.space8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: setRow.modelData.parts
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }

                        Chip {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: setRow.modelData.active
                            text: "Active"
                            iconName: "check"
                            tone: "accent"
                        }

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !setRow.modelData.active
                            text: "Use"
                        }

                        IconButton {
                            id: moreButton

                            // The page gets its variant after it loads.
                            readonly property bool _opens: root.variant === "menu" && setRow.index === 1

                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "more"
                            text: "More actions for " + setRow.modelData.text
                            onClicked: setMenu.openAt(moreButton)
                            on_OpensChanged: Qt.callLater(() => {
                                if (_opens)
                                    setMenu.openAt(moreButton);
                            })
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "close"
                            text: "Delete " + setRow.modelData.text
                        }
                    }
                }
            }
        }

        DropZone {
            width: parent.width
            text: "Drop set file here"

            Button {
                text: "Select file"
            }
        }
    }
}
