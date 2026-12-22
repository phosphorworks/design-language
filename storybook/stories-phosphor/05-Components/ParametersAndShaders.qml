// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Phosphor.Components
import Phosphor.Design as Design
import Phosphor.Storybook

// Parameter rows, collapsible sections, editors, shader diagnostics and pack previews
// from Phosphor.Components.
Story {
    id: story

    property bool sectionExpanded: true
    property var rowValues: ({
            "glowStrength": 0.65,
            "ringSteps": 4,
            "pulseEnabled": true,
            "blendMode": "Screen",
            "accentTint": "#38BDF8",
            "maskTexture": "grid-mask.svg",
            "maskTexture_svgSize": 64
        })
    property var rowLocked: ({
            "ringSteps": true
        })

    property var editorValues: ({
            "intensity": 0.72,
            "spread": 14,
            "edgeSoftness": 0.35,
            "tintColor": "#6366F1",
            "adaptive": true,
            "falloff": "Smooth"
        })
    property var editorLocked: ({
            "spread": true
        })
    property var shaderValues: ({
            "glowRadius": 0.45,
            "borderWidth": 2,
            "tintColor": "#22D3EE",
            "animate": true
        })
    property string lastEvent: "Ready"

    readonly property var sampleParams: [
        {
            "id": "glowStrength",
            "name": "Glow strength",
            "type": "float",
            "min": 0.0,
            "max": 1.0,
            "step": 0.05,
            "default": 0.5,
            "description": "Controls outer halo intensity"
        },
        {
            "id": "ringSteps",
            "name": "Ring steps",
            "type": "int",
            "min": 1,
            "max": 12,
            "step": 1,
            "default": 4
        },
        {
            "id": "pulseEnabled",
            "name": "Pulse",
            "type": "bool",
            "default": true,
            "description": "Animate opacity while focused"
        },
        {
            "id": "blendMode",
            "name": "Blend mode",
            "type": "enum",
            "enumOptions": ["Normal", "Screen", "Additive"],
            "default": "Screen"
        },
        {
            "id": "accentTint",
            "name": "Accent tint",
            "type": "color",
            "default": "#38BDF8"
        },
        {
            "id": "maskTexture",
            "name": "Mask image",
            "type": "image",
            "default": ""
        }
    ]

    readonly property var groupedParams: [
        {
            "id": "intensity",
            "name": "Intensity",
            "type": "float",
            "min": 0.0,
            "max": 1.0,
            "step": 0.05,
            "default": 0.6,
            "group": "Light"
        },
        {
            "id": "spread",
            "name": "Spread",
            "type": "int",
            "min": 0,
            "max": 48,
            "step": 1,
            "default": 12,
            "group": "Light"
        },
        {
            "id": "tintColor",
            "name": "Tint color",
            "type": "color",
            "default": "#6366F1",
            "group": "Color"
        },
        {
            "id": "falloff",
            "name": "Falloff",
            "type": "enum",
            "enumOptions": ["Linear", "Smooth", "Sharp"],
            "default": "Smooth",
            "group": "Color"
        },
        {
            "id": "edgeSoftness",
            "name": "Edge softness",
            "type": "float",
            "min": 0.0,
            "max": 1.0,
            "step": 0.05,
            "default": 0.3,
            "group": "Motion"
        },
        {
            "id": "adaptive",
            "name": "Adaptive contrast",
            "type": "bool",
            "default": true,
            "group": "Motion"
        }
    ]

    readonly property var shaderParams: [
        {
            "id": "glowRadius",
            "name": "Glow radius",
            "type": "float",
            "min": 0.0,
            "max": 1.0,
            "step": 0.05,
            "default": 0.45,
            "group": "Halo"
        },
        {
            "id": "borderWidth",
            "name": "Border width",
            "type": "int",
            "min": 1,
            "max": 8,
            "step": 1,
            "default": 2,
            "group": "Halo"
        },
        {
            "id": "tintColor",
            "name": "Rim color",
            "type": "color",
            "default": "#22D3EE",
            "group": "Tint"
        },
        {
            "id": "animate",
            "name": "Animate",
            "type": "bool",
            "default": true,
            "group": "Tint"
        }
    ]

    function updateMap(sourceMap: var, key: string, value: var): var {
        const next = Object.assign({}, sourceMap);
        next[key] = value;
        return next;
    }

    Variant {
        name: "ParameterRow: float, int, bool, enum, color and image rows"
        surface: true

        ColumnLayout {
            width: 520
            spacing: Design.Metrics.space4

            Repeater {
                model: story.sampleParams

                delegate: ParameterRow {
                    required property var modelData

                    Layout.fillWidth: true
                    paramData: modelData
                    currentValues: story.rowValues
                    lockedParams: story.rowLocked
                    overrideHint: modelData.id === "glowStrength" ? "Overrides preset default" : ""
                    onValueChanged: (paramId, value) => {
                        story.rowValues = story.updateMap(story.rowValues, paramId, value);
                    }
                    onLockToggled: (paramId, locked) => {
                        story.rowLocked = story.updateMap(story.rowLocked, paramId, locked);
                    }
                    onRandomizeRequested: paramId => {
                        story.lastEvent = "Randomized " + paramId;
                    }
                    onRequestColorPicker: (paramId, paramName, current) => {
                        story.lastEvent = "Color picker requested for " + paramName;
                    }
                    onRequestImagePicker: paramId => {
                        story.lastEvent = "Image picker requested for " + paramId;
                    }
                }
            }
        }
    }

    Variant {
        name: "ParameterSection: collapsible accordion with group lock and randomize"
        surface: true

        ColumnLayout {
            width: 500
            spacing: Design.Metrics.space8

            ParameterSection {
                title: "Halo parameters"
                groupParams: story.sampleParams.slice(0, 3)
                expanded: story.sectionExpanded
                lockedParams: story.rowLocked
                onToggled: story.sectionExpanded = !story.sectionExpanded
                onGroupLockToggled: lock => {
                    const next = Object.assign({}, story.rowLocked);
                    for (const item of story.sampleParams.slice(0, 3)) {
                        next[item.id] = lock;
                    }
                    story.rowLocked = next;
                }
                onGroupRandomizeRequested: story.lastEvent = "Group randomize requested"
                contentComponent: Component {
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Design.Metrics.space2

                        Repeater {
                            model: story.sampleParams.slice(0, 3)

                            delegate: ParameterRow {
                                required property var modelData

                                Layout.fillWidth: true
                                compact: true
                                paramData: modelData
                                currentValues: story.rowValues
                                lockedParams: story.rowLocked
                                onValueChanged: (paramId, value) => {
                                    story.rowValues = story.updateMap(story.rowValues, paramId, value);
                                }
                                onLockToggled: (paramId, locked) => {
                                    story.rowLocked = story.updateMap(story.rowLocked, paramId, locked);
                                }
                                onRandomizeRequested: paramId => {
                                    story.lastEvent = "Randomized " + paramId;
                                }
                            }
                        }
                    }
                }
            }

            ParameterSection {
                title: "Collapsed group"
                groupParams: story.sampleParams.slice(3, 5)
                expanded: false
                lockedParams: story.rowLocked
            }
        }
    }

    Variant {
        name: "ParameterEditor: grouped parameters with overrides, lock and reset"
        surface: true

        ColumnLayout {
            width: 560
            spacing: Design.Metrics.space8

            ParameterEditor {
                id: fullEditor

                Layout.fillWidth: true
                parameters: story.groupedParams
                currentValues: story.editorValues
                lockedParams: story.editorLocked
                overriddenParams: ({
                        "intensity": true
                    })
                onValueChanged: (paramId, value) => {
                    story.editorValues = story.updateMap(story.editorValues, paramId, value);
                }
                onLockToggled: (paramId, locked) => {
                    story.editorLocked = fullEditor.lockedAfterToggle(paramId, locked);
                }
                onLockAllRequested: locked => {
                    story.editorLocked = fullEditor.lockedAfterAllToggle(locked);
                }
                onRandomizeRequested: story.editorValues = fullEditor.computeRandomized()
                onResetRequested: story.editorValues = fullEditor.computeDefaults()
                onRequestColorPicker: (paramId, paramName, current) => {
                    story.lastEvent = "Color picker requested for " + paramName;
                }
            }
        }
    }

    Variant {
        name: "ShaderParamsEditor: compact shader controls and missing-subject state"
        surface: true

        Flow {
            width: 820
            spacing: Design.Metrics.space20

            ColumnLayout {
                width: 440
                spacing: Design.Metrics.space8

                ShaderParamsEditor {
                    Layout.fillWidth: true
                    effectId: "accent-rim"
                    parameters: story.shaderParams
                    currentValues: story.shaderValues
                    onValueChanged: (effectId, paramId, value) => {
                        story.shaderValues = story.updateMap(story.shaderValues, paramId, value);
                        story.lastEvent = effectId + "." + paramId + " = " + String(value);
                    }
                    onLockToggled: (paramId, locked) => {
                        story.lastEvent = (locked ? "Locked " : "Unlocked ") + paramId;
                    }
                    onLockAllRequested: locked => {
                        story.lastEvent = locked ? "Locked all shader parameters" : "Unlocked all shader parameters";
                    }
                    onRandomizeRequested: rolled => story.shaderValues = rolled
                    onResetRequested: defaults => story.shaderValues = defaults
                }

                Label {
                    text: story.lastEvent
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.family: Design.Metrics.fontMono
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            ColumnLayout {
                width: 340
                spacing: Design.Metrics.space8

                ShaderParamsEditor {
                    Layout.fillWidth: true
                    effectId: "missing-pack"
                    parameters: []
                    currentValues: ({})
                    subjectMissing: true
                }
            }
        }
    }

    Variant {
        name: "ShaderErrorBanner and ShaderPreviewPlaceholder"
        surface: true

        Row {
            spacing: Design.Metrics.space16

            ShaderErrorBanner {
                width: 340
                height: 128
                errorLog: "ERROR: 0:42: 'uAccentMix' : undeclared identifier\nERROR: 0:42: 'assign' : cannot convert from 'const float' to '4-component vector of float'"
            }

            ShaderPreviewPlaceholder {
                width: 220
                height: 128
                backgroundColor: Design.Theme.desktop
                radius: Design.Metrics.radiusControl
            }

            ShaderPreviewPlaceholder {
                width: 220
                height: 128
                backgroundColor: Design.Theme.desktop
                radius: Design.Metrics.radiusControl
                text: "Pack requires a live compositor surface"
            }
        }
    }

    Variant {
        name: "DecorationPreviewCard: standard and thumbnail window subjects"
        surface: true

        Row {
            spacing: Design.Metrics.space20

            DecorationPreviewCard {
                width: 260
                height: 164
                title: "Document"
            }

            DecorationPreviewCard {
                width: 156
                height: 98
                title: "Settings"
            }
        }
    }

    Variant {
        name: "PackPreview: zone, decoration, animation, pointer and status states"
        surface: true

        Flow {
            width: 820
            spacing: Design.Metrics.space16

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    previewKind: "zone"
                }

                Label {
                    text: "Zone stage"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    previewKind: "decoration"
                    cardTitle: "Sample window"
                }

                Label {
                    text: "Decoration stage"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    previewKind: "animation"
                }

                Label {
                    text: "Animation stage"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    previewKind: "pointer"
                }

                Label {
                    text: "Pointer stage"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    active: false
                    placeholderText: "Preview paused"
                }

                Label {
                    text: "Inactive placeholder"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    loading: true
                }

                Label {
                    text: "Loading state"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }

            Column {
                spacing: Design.Metrics.space4

                PackPreview {
                    width: 240
                    height: 135
                    errorText: "ERROR: 0:18: syntax error near 'uTime'"
                }

                Label {
                    text: "Error banner state"
                    textFormat: Text.PlainText
                    color: Design.Theme.muted
                    font.pixelSize: Design.Metrics.textCaption
                }
            }
        }
    }
}
