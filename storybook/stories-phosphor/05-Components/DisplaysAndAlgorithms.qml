// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Components
import Phosphor.Design as Design
import Phosphor.Storybook

// Multi-display spatial selector and tiling algorithm preview components from Phosphor.Components.
Story {
    id: story

    property string selectedDisplay: "DP-1"
    property string singleDisplay: "HDMI-A-1"
    property int masterCount: 1
    property string selectedAlgorithm: "master-stack"

    readonly property var sampleScreens: [
        {
            "name": "DP-1",
            "label": "Center 27 in",
            "x": 0,
            "y": 0,
            "width": 2560,
            "height": 1440,
            "overrideCount": 0,
            "hasOverrides": false
        },
        {
            "name": "DP-2",
            "label": "Ultrawide 34 in",
            "x": 2560,
            "y": 0,
            "width": 3440,
            "height": 1440,
            "overrideCount": 3,
            "hasOverrides": true
        },
        {
            "name": "HDMI-A-1",
            "label": "Side portrait",
            "x": -1080,
            "y": -240,
            "width": 1080,
            "height": 1920,
            "overrideCount": 1,
            "hasOverrides": true
        }
    ]

    readonly property var masterStackZones: [
        {
            "x": 0.0,
            "y": 0.0,
            "width": 0.58,
            "height": 1.0,
            "zoneNumber": 1
        },
        {
            "x": 0.58,
            "y": 0.0,
            "width": 0.42,
            "height": 0.34,
            "zoneNumber": 2
        },
        {
            "x": 0.58,
            "y": 0.34,
            "width": 0.42,
            "height": 0.33,
            "zoneNumber": 3
        },
        {
            "x": 0.58,
            "y": 0.67,
            "width": 0.42,
            "height": 0.33,
            "zoneNumber": 4
        }
    ]

    readonly property var spiralZones: [
        {
            "x": 0.0,
            "y": 0.0,
            "width": 0.55,
            "height": 1.0,
            "zoneNumber": 1
        },
        {
            "x": 0.55,
            "y": 0.0,
            "width": 0.45,
            "height": 0.55,
            "zoneNumber": 2
        },
        {
            "x": 0.55,
            "y": 0.55,
            "width": 0.25,
            "height": 0.45,
            "zoneNumber": 3
        },
        {
            "x": 0.80,
            "y": 0.55,
            "width": 0.20,
            "height": 0.45,
            "zoneNumber": 4
        }
    ]

    readonly property var threeColumnZones: [
        {
            "x": 0.0,
            "y": 0.0,
            "width": 0.24,
            "height": 1.0,
            "zoneNumber": 1
        },
        {
            "x": 0.24,
            "y": 0.0,
            "width": 0.52,
            "height": 1.0,
            "zoneNumber": 2
        },
        {
            "x": 0.76,
            "y": 0.0,
            "width": 0.24,
            "height": 0.5,
            "zoneNumber": 3
        },
        {
            "x": 0.76,
            "y": 0.5,
            "width": 0.24,
            "height": 0.5,
            "zoneNumber": 4
        }
    ]

    readonly property var monocleZones: [
        {
            "x": 0.05,
            "y": 0.05,
            "width": 0.78,
            "height": 0.78,
            "zoneNumber": 1
        },
        {
            "x": 0.11,
            "y": 0.11,
            "width": 0.78,
            "height": 0.78,
            "zoneNumber": 2
        },
        {
            "x": 0.17,
            "y": 0.17,
            "width": 0.78,
            "height": 0.78,
            "zoneNumber": 3
        }
    ]

    Variant {
        name: "DisplayMap: multi-display layout with All displays and override counts"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            DisplayMap {
                width: 620
                screens: story.sampleScreens
                selectedScreenName: story.selectedDisplay
                showAll: true
                onScreenPicked: name => story.selectedDisplay = name
            }

            Label {
                text: "Selected display: " + (story.selectedDisplay === "" ? "All displays" : story.selectedDisplay)
                textFormat: Text.PlainText
                color: Design.Theme.muted
                font.family: Design.Metrics.fontMono
                font.pixelSize: Design.Metrics.textCaption
            }
        }
    }

    Variant {
        name: "DisplayMap: per-screen selector without All displays button"
        surface: true

        DisplayMap {
            width: 480
            mapHeight: 132
            screens: story.sampleScreens
            selectedScreenName: story.singleDisplay
            showAll: false
            onScreenPicked: name => story.singleDisplay = name
        }
    }

    Variant {
        name: "AlgorithmPreview: master dots, spiral, three-column and overlapping monocle"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            Flow {
                width: 820
                spacing: Design.Metrics.space16

                Column {
                    spacing: Design.Metrics.space4

                    AlgorithmPreview {
                        implicitWidth: 192
                        implicitHeight: 108
                        zones: story.masterStackZones
                        masterCount: story.masterCount
                        capabilities: ({
                                "supportsMasterCount": true
                            })
                        isActive: true
                    }

                    Label {
                        text: "Master and stack"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }

                Column {
                    spacing: Design.Metrics.space4

                    AlgorithmPreview {
                        implicitWidth: 192
                        implicitHeight: 108
                        zones: story.spiralZones
                    }

                    Label {
                        text: "Dwindle spiral"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }

                Column {
                    spacing: Design.Metrics.space4

                    AlgorithmPreview {
                        implicitWidth: 192
                        implicitHeight: 108
                        zones: story.threeColumnZones
                    }

                    Label {
                        text: "Three columns"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }

                Column {
                    spacing: Design.Metrics.space4

                    AlgorithmPreview {
                        implicitWidth: 192
                        implicitHeight: 108
                        zones: story.monocleZones
                        capabilities: ({
                                "producesOverlappingZones": true
                            })
                    }

                    Label {
                        text: "Overlapping stack"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }
            }

            Design.Segmented {
                label: "Master windows"
                options: [
                    {
                        "value": 1,
                        "text": "1"
                    },
                    {
                        "value": 2,
                        "text": "2"
                    }
                ]
                value: story.masterCount
                onPicked: value => story.masterCount = value
            }
        }
    }

    Variant {
        name: "AlgorithmPreviewCard: selectable tiling cards with capability badges"
        surface: true

        Flow {
            width: 840
            spacing: Design.Metrics.space16

            AlgorithmPreviewCard {
                width: 264
                previewWidth: 232
                previewHeight: 130
                title: "Master and stack"
                description: "Keeps primary windows on the left and stacks secondary windows on the right."
                captionText: "4 windows, 58% split"
                selected: story.selectedAlgorithm === "master-stack"
                zones: story.masterStackZones
                masterCount: story.masterCount
                capabilities: ({
                        "supportsMasterCount": true,
                        "supportsMemory": true,
                        "reflowsOnResize": true
                    })
                onActivated: story.selectedAlgorithm = "master-stack"
            }

            AlgorithmPreviewCard {
                width: 264
                previewWidth: 232
                previewHeight: 130
                title: "Dwindle spiral"
                description: "Splits each new window along the longest remaining edge."
                captionText: "4 windows, alternating"
                selected: story.selectedAlgorithm === "spiral"
                zones: story.spiralZones
                capabilities: ({
                        "reflowsOnResize": true,
                        "supportsScriptState": true
                    })
                onActivated: story.selectedAlgorithm = "spiral"
            }

            AlgorithmPreviewCard {
                width: 264
                previewWidth: 232
                previewHeight: 130
                title: "Centered focus"
                description: "Places the focused window in the center column with side wings."
                captionText: "4 windows, focus-led"
                selected: story.selectedAlgorithm === "three-column"
                zones: story.threeColumnZones
                capabilities: ({
                        "reflowsOnFocus": true,
                        "supportsSingleWindow": true
                    })
                onActivated: story.selectedAlgorithm = "three-column"
            }
        }
    }
}
