// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Components
import Phosphor.Design as Design
import Phosphor.Storybook

// Zone color tokens, zone previews, layout cards, thumbnails and the layout picker
// from Phosphor.Components.
Story {
    id: story

    property int selectedZone: 0
    property string pickedLayoutId: "three-column"
    property string compactPickedLayoutId: ""

    readonly property var threeColumnZones: [
        {
            "zoneNumber": 1,
            "relativeGeometry": {
                "x": 0.0,
                "y": 0.0,
                "width": 0.25,
                "height": 1.0
            }
        },
        {
            "zoneNumber": 2,
            "relativeGeometry": {
                "x": 0.25,
                "y": 0.0,
                "width": 0.50,
                "height": 1.0
            }
        },
        {
            "zoneNumber": 3,
            "relativeGeometry": {
                "x": 0.75,
                "y": 0.0,
                "width": 0.25,
                "height": 1.0
            }
        }
    ]

    readonly property var masterStackZones: [
        {
            "zoneNumber": 1,
            "relativeGeometry": {
                "x": 0.0,
                "y": 0.0,
                "width": 0.58,
                "height": 1.0
            }
        },
        {
            "zoneNumber": 2,
            "relativeGeometry": {
                "x": 0.58,
                "y": 0.0,
                "width": 0.42,
                "height": 0.5
            }
        },
        {
            "zoneNumber": 3,
            "relativeGeometry": {
                "x": 0.58,
                "y": 0.5,
                "width": 0.42,
                "height": 0.5
            }
        }
    ]

    readonly property var overlappingZones: [
        {
            "zoneNumber": 1,
            "relativeGeometry": {
                "x": 0.04,
                "y": 0.06,
                "width": 0.72,
                "height": 0.76
            }
        },
        {
            "zoneNumber": 2,
            "relativeGeometry": {
                "x": 0.14,
                "y": 0.14,
                "width": 0.72,
                "height": 0.76
            }
        },
        {
            "zoneNumber": 3,
            "relativeGeometry": {
                "x": 0.24,
                "y": 0.20,
                "width": 0.72,
                "height": 0.76
            }
        }
    ]

    readonly property var portraitZones: [
        {
            "zoneNumber": 1,
            "relativeGeometry": {
                "x": 0.0,
                "y": 0.0,
                "width": 1.0,
                "height": 0.35
            }
        },
        {
            "zoneNumber": 2,
            "relativeGeometry": {
                "x": 0.0,
                "y": 0.35,
                "width": 1.0,
                "height": 0.65
            }
        }
    ]

    readonly property var sampleLayouts: [
        {
            "id": "three-column",
            "name": "Three columns",
            "displayName": "Three columns",
            "category": 0,
            "aspectRatioClass": "ultrawide",
            "autoAssign": true,
            "recommended": true,
            "zones": threeColumnZones
        },
        {
            "id": "master-stack",
            "name": "Master and stack",
            "displayName": "Master and stack",
            "category": 1,
            "aspectRatioClass": "standard",
            "supportsMemory": true,
            "reflowsOnResize": true,
            "recommended": true,
            "zones": masterStackZones
        },
        {
            "id": "vertical-split",
            "name": "Portrait stack",
            "displayName": "Portrait stack",
            "category": 0,
            "aspectRatioClass": "portrait",
            "recommended": false,
            "zones": portraitZones
        },
        {
            "id": "scroll-strip",
            "name": "Horizontal strip",
            "displayName": "Horizontal strip",
            "category": 2,
            "aspectRatioClass": "any",
            "recommended": true,
            "zones": []
        }
    ]

    readonly property var colorSwatches: [
        {
            "label": "Active fill",
            "swatch": ZoneColorDefaults.activeZoneColor
        },
        {
            "label": "Inactive fill",
            "swatch": ZoneColorDefaults.inactiveZoneColor
        },
        {
            "label": "Border",
            "swatch": ZoneColorDefaults.zoneBorderColor
        },
        {
            "label": "Preview active",
            "swatch": ZoneColorDefaults.previewActiveZoneColor
        },
        {
            "label": "Preview inactive",
            "swatch": ZoneColorDefaults.previewInactiveZoneColor
        },
        {
            "label": "Preview border",
            "swatch": ZoneColorDefaults.previewZoneBorderColor
        },
        {
            "label": "Tab active",
            "swatch": ZoneColorDefaults.tabActiveColor
        },
        {
            "label": "Tab bar",
            "swatch": ZoneColorDefaults.tabInactiveBarColor
        },
        {
            "label": "Tab urgent",
            "swatch": ZoneColorDefaults.tabUrgentColor
        }
    ]

    Variant {
        name: "ZoneColorDefaults: singleton zone and tab color tokens"
        surface: true

        Flow {
            width: 560
            spacing: Design.Metrics.space12

            Repeater {
                model: story.colorSwatches

                delegate: Column {
                    required property var modelData

                    width: 112
                    spacing: Design.Metrics.space4

                    Rectangle {
                        width: 112
                        height: 28
                        radius: Design.Metrics.radiusInner
                        color: parent.modelData.swatch
                        border.width: Design.Metrics.lineWidth
                        border.color: Design.Theme.line
                    }

                    Label {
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
        name: "ZonePreview: interactive selection, master dots, overlap and strip hints"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            Row {
                spacing: Design.Metrics.space16

                Column {
                    spacing: Design.Metrics.space4

                    ZonePreview {
                        width: 192
                        height: 108
                        zones: story.threeColumnZones
                        selectedZoneIndex: story.selectedZone
                        isActive: true
                    }

                    Label {
                        text: "Selected zone " + (story.selectedZone + 1)
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }

                Column {
                    spacing: Design.Metrics.space4

                    ZonePreview {
                        width: 192
                        height: 108
                        zones: story.masterStackZones
                        isHovered: true
                        showMasterDot: true
                        masterCount: 1
                    }

                    Label {
                        text: "Master dot"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }

                Column {
                    spacing: Design.Metrics.space4

                    ZonePreview {
                        width: 192
                        height: 108
                        zones: story.overlappingZones
                        isHovered: true
                        producesOverlappingZones: true
                    }

                    Label {
                        text: "Overlapping cascade"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }

                Column {
                    spacing: Design.Metrics.space4

                    ZonePreview {
                        width: 192
                        height: 108
                        zones: story.threeColumnZones
                        isHovered: true
                        stripAxisHint: "horizontal"
                    }

                    Label {
                        text: "Strip edge chevrons"
                        textFormat: Text.PlainText
                        color: Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }
            }

            Design.Segmented {
                label: "Zone"
                options: [
                    {
                        "value": 0,
                        "text": "Zone 1"
                    },
                    {
                        "value": 1,
                        "text": "Zone 2"
                    },
                    {
                        "value": 2,
                        "text": "Zone 3"
                    }
                ]
                value: story.selectedZone
                onPicked: value => story.selectedZone = value
            }
        }
    }

    Variant {
        name: "LayoutCard: resting, selected, active, strip empty and not recommended"
        surface: true

        Flow {
            width: 820
            spacing: Design.Metrics.space16

            LayoutCard {
                width: 256
                height: 164
                layoutData: story.sampleLayouts[0]
                previewWidth: 232
                previewHeight: 116
                showCardBackground: true
            }

            LayoutCard {
                width: 256
                height: 164
                layoutData: story.sampleLayouts[1]
                previewWidth: 232
                previewHeight: 116
                showCardBackground: true
                isSelected: true
            }

            LayoutCard {
                width: 256
                height: 164
                layoutData: story.sampleLayouts[0]
                previewWidth: 232
                previewHeight: 116
                showCardBackground: true
                isActive: true
            }

            LayoutCard {
                width: 256
                height: 164
                layoutData: story.sampleLayouts[3]
                previewWidth: 232
                previewHeight: 116
                showCardBackground: true
                stripAxisHint: "horizontal"
                stripEmptyCaption: "Scrollable strip"
            }

            LayoutCard {
                width: 256
                height: 164
                layoutData: story.sampleLayouts[2]
                previewWidth: 232
                previewHeight: 116
                showCardBackground: true
                isRecommended: false
            }
        }
    }

    Variant {
        name: "LayoutThumbnail: aspect ratios, selection and compact fit mode"
        surface: true

        Row {
            spacing: Design.Metrics.space16

            LayoutThumbnail {
                layout: story.sampleLayouts[1]
                screenAspectRatio: 16 / 9
                isActive: true
            }

            LayoutThumbnail {
                layout: story.sampleLayouts[0]
                screenAspectRatio: 21 / 9
                isSelected: true
            }

            LayoutThumbnail {
                layout: story.sampleLayouts[2]
                screenAspectRatio: 9 / 16
            }

            LayoutThumbnail {
                layout: story.sampleLayouts[1]
                fitWidth: 112
                fitHeight: 68
                showLabel: false
                showBadges: false
                isHovered: true
            }
        }
    }

    Variant {
        name: "LayoutPicker: preview popup and compact selector"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            Row {
                spacing: Design.Metrics.space16

                LayoutPicker {
                    width: 260
                    layouts: story.sampleLayouts
                    currentLayoutId: story.pickedLayoutId
                    resolvedDefaultId: "three-column"
                    showPreview: true
                    showNoneOption: true
                    showExplicitNoneOption: true
                    categoryLabels: ({
                            "0": "Manual",
                            "1": "Autotile",
                            "2": "Templates"
                        })
                    onLayoutSelected: layoutId => story.pickedLayoutId = layoutId
                }

                LayoutPicker {
                    width: 220
                    layouts: story.sampleLayouts
                    currentLayoutId: story.compactPickedLayoutId
                    resolvedDefaultId: "master-stack"
                    showPreview: false
                    showNoneOption: true
                    onLayoutSelected: layoutId => story.compactPickedLayoutId = layoutId
                }
            }

            Label {
                text: "Preview picker: " + (story.pickedLayoutId === "" ? "Default" : story.pickedLayoutId) + " | Compact picker: " + (story.compactPickedLayoutId === "" ? "Default" : story.compactPickedLayoutId)
                textFormat: Text.PlainText
                color: Design.Theme.muted
                font.family: Design.Metrics.fontMono
                font.pixelSize: Design.Metrics.textCaption
            }
        }
    }
}
