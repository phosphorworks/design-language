// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Components
import Phosphor.Design as Design
import Phosphor.Storybook

// Badges, directional indicators, category menus, popup frames and strip placeholders
// from Phosphor.Components.
Story {
    id: story

    property string pickedEffectId: "glow-rim"
    property string pickedRuleId: "move-zone"

    readonly property var effectItems: [
        {
            "id": "glow-rim",
            "name": "Accent rim",
            "category": "Borders",
            "categoryOrder": 1,
            "order": 1
        },
        {
            "id": "frost-glass",
            "name": "Frosted glass",
            "category": "Borders",
            "categoryOrder": 1,
            "order": 2
        },
        {
            "id": "soft-halo",
            "name": "Soft halo",
            "category": "Shadows/Ambient",
            "categoryOrder": 2,
            "order": 1
        },
        {
            "id": "drop-depth",
            "name": "Deep drop",
            "category": "Shadows/Ambient",
            "categoryOrder": 2,
            "order": 2
        },
        {
            "id": "high-contrast",
            "name": "High contrast",
            "category": "Utility",
            "categoryOrder": 3,
            "dimmed": true,
            "dimReason": "Requires hardware shader support"
        },
        {
            "id": "plain-fill",
            "name": "Flat fill"
        }
    ]

    readonly property var ruleActionItems: [
        {
            "id": "move-zone",
            "name": "Assign to zone",
            "category": "Placement",
            "categoryOrder": 1
        },
        {
            "id": "float-window",
            "name": "Keep floating",
            "category": "Placement",
            "categoryOrder": 1
        },
        {
            "id": "apply-effect",
            "name": "Apply surface pack",
            "category": "Appearance",
            "categoryOrder": 2
        }
    ]

    Variant {
        name: "AspectRatioBadge: standard, ultrawide, super-ultrawide, portrait"
        surface: true

        Row {
            spacing: Design.Metrics.space12

            AspectRatioBadge {
                aspectRatioClass: "standard"
            }

            AspectRatioBadge {
                aspectRatioClass: "ultrawide"
            }

            AspectRatioBadge {
                aspectRatioClass: "super-ultrawide"
            }

            AspectRatioBadge {
                aspectRatioClass: "portrait"
            }

            // "any" hides itself so universal layouts reserve no pill space.
            AspectRatioBadge {
                aspectRatioClass: "any"
            }
        }
    }

    Variant {
        name: "CategoryBadge: manual, auto-assign, autotile, scrolling template"
        surface: true

        Row {
            spacing: Design.Metrics.space12

            CategoryBadge {
                category: 0
            }

            CategoryBadge {
                category: 0
                autoAssign: true
            }

            CategoryBadge {
                category: 0
                globalAutoAssign: true
            }

            CategoryBadge {
                category: 1
            }

            CategoryBadge {
                category: 2
            }
        }
    }

    Variant {
        name: "CapabilityBadgeRow: full capability set and partial set"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            Row {
                spacing: Design.Metrics.space12

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "All five flags"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textLabel
                }

                CapabilityBadgeRow {
                    anchors.verticalCenter: parent.verticalCenter
                    layoutData: ({
                            "supportsMemory": true,
                            "reflowsOnResize": true,
                            "supportsScriptState": true,
                            "supportsSingleWindow": true,
                            "reflowsOnFocus": true
                        })
                }
            }

            Row {
                spacing: Design.Metrics.space12

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Reflow and focus"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textLabel
                }

                CapabilityBadgeRow {
                    anchors.verticalCenter: parent.verticalCenter
                    layoutData: ({
                            "reflowsOnResize": true,
                            "reflowsOnFocus": true
                        })
                }
            }
        }
    }

    Variant {
        name: "AxisChevron: left, right, up and down directions"
        surface: true

        Row {
            spacing: Design.Metrics.space20

            Repeater {
                model: [
                    {
                        "dir": 0,
                        "label": "Left"
                    },
                    {
                        "dir": 1,
                        "label": "Right"
                    },
                    {
                        "dir": 2,
                        "label": "Up"
                    },
                    {
                        "dir": 3,
                        "label": "Down"
                    }
                ]

                delegate: Column {
                    required property var modelData

                    spacing: Design.Metrics.space6

                    AxisChevron {
                        anchors.horizontalCenter: parent.horizontalCenter
                        direction: parent.modelData.dir
                        arm: Design.Metrics.space10
                        thickness: Design.Metrics.space2
                        strokeColor: Design.Theme.text
                    }

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: parent.modelData.label
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }
            }
        }
    }

    Variant {
        name: "CategoryMenuButton: nested categories with optional None entry"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            Row {
                spacing: Design.Metrics.space12

                CategoryMenuButton {
                    implicitWidth: 220
                    items: story.effectItems
                    currentId: story.pickedEffectId
                    includeNoneEntry: true
                    noneText: "None"
                    onSelected: id => story.pickedEffectId = id
                }

                CategoryMenuButton {
                    implicitWidth: 220
                    items: story.ruleActionItems
                    currentId: story.pickedRuleId
                    includeNoneEntry: false
                    placeholderText: "Pick action"
                    onSelected: id => story.pickedRuleId = id
                }
            }

            Label {
                text: "Selected effect: " + (story.pickedEffectId === "" ? "None" : story.pickedEffectId) + " | Action: " + story.pickedRuleId
                textFormat: Text.PlainText
                color: Design.Theme.muted
                font.family: Design.Metrics.fontMono
                font.pixelSize: Design.Metrics.textCaption
            }
        }
    }

    Variant {
        name: "PopupFrame: opaque shader-anchor body with capture runway"

        Item {
            implicitWidth: popupSample.width + popupSample.captureMargin * 2
            implicitHeight: popupSample.height + popupSample.captureMargin * 2

            Rectangle {
                anchors.fill: parent
                radius: Design.Metrics.radiusSurface
                color: Design.Theme.desktop
                border.width: Design.Metrics.lineWidth
                border.color: Design.Theme.line
            }

            PopupFrame {
                id: popupSample

                anchors.centerIn: parent
                width: 268
                height: 112

                Column {
                    anchors.fill: parent
                    anchors.margins: Design.Metrics.space12
                    spacing: Design.Metrics.space6

                    Label {
                        text: "Zone selector"
                        textFormat: Text.PlainText
                        color: Design.Theme.text
                        font.pixelSize: Design.Metrics.textHeading
                        font.weight: Design.Metrics.weightStrong
                    }

                    Label {
                        text: "Capture margin: " + popupSample.captureMargin + " px"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.family: Design.Metrics.fontMono
                        font.pixelSize: Design.Metrics.textCaption
                    }

                    Label {
                        text: "Opaque square body for surface packs"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textLabel
                    }
                }
            }
        }
    }

    Variant {
        name: "StripEmptyState: horizontal and vertical empty strips"
        surface: true

        Row {
            spacing: Design.Metrics.space16

            Rectangle {
                width: 220
                height: 112
                radius: Design.Metrics.radiusControl
                color: Design.Theme.desktop
                border.width: Design.Metrics.lineWidth
                border.color: Design.Theme.line

                StripEmptyState {
                    anchors.fill: parent
                    verticalAxis: false
                    caption: "Windows scroll horizontally"
                }
            }

            Rectangle {
                width: 140
                height: 140
                radius: Design.Metrics.radiusControl
                color: Design.Theme.desktop
                border.width: Design.Metrics.lineWidth
                border.color: Design.Theme.line

                StripEmptyState {
                    anchors.fill: parent
                    verticalAxis: true
                    caption: "Vertical strip"
                }
            }
        }
    }
}
