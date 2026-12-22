// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Components
import Phosphor.Design as Design
import Phosphor.Storybook

// Motion curve thumbnails, interactive curve editor and grouped profile diffs
// from Phosphor.Components.
Story {
    id: story

    property string activeCurvePreset: "ease-out"
    property string appliedMode: ""
    property string appliedCurve: "cubic-bezier(0.22, 1.00, 0.36, 1.00)"
    property int appliedDuration: 220
    property real appliedOmega: 18
    property real appliedZeta: 0.72
    property string resetNotice: ""
    readonly property string lastAppliedSummary: {
        if (resetNotice !== "")
            return resetNotice;
        if (appliedMode === "bezier")
            return "Bezier: " + appliedCurve + " (" + appliedDuration + " ms)";
        if (appliedMode === "spring")
            return "Spring: omega " + appliedOmega.toFixed(1) + ", zeta " + appliedZeta.toFixed(2);
        return "No edits applied yet";
    }

    readonly property var initialDiffRows: [
        {
            "section": "Appearance",
            "label": "Active zone fill",
            "oldValue": "#2563EB",
            "newValue": "#0891B2",
            "isColor": true,
            "source": "activeFill"
        },
        {
            "section": "Appearance",
            "label": "Border highlight",
            "oldValue": "#80FFFFFF",
            "newValue": "#CC38BDF8",
            "isColor": true,
            "source": "borderColor"
        },
        {
            "section": "Motion",
            "label": "Window slide",
            "oldValue": "180 ms",
            "newValue": "240 ms",
            "source": "slideDuration"
        },
        {
            "section": "Motion",
            "label": "Spring damping",
            "oldValue": "0.85",
            "newValue": "0.72",
            "source": "springZeta"
        },
        {
            "section": "Behavior",
            "label": "Auto-assign windows",
            "oldValue": "Off",
            "newValue": "On",
            "source": "autoAssign"
        }
    ]
    property var diffRows: initialDiffRows.slice()

    readonly property var curveSamples: [
        {
            "id": "ease-out",
            "label": "Ease out",
            "timingMode": 0,
            "curve": "cubic-bezier(0.22, 1.00, 0.36, 1.00)",
            "omega": 14,
            "zeta": 0.85
        },
        {
            "id": "ease-in-out",
            "label": "Ease in-out",
            "timingMode": 0,
            "curve": "cubic-bezier(0.45, 0.00, 0.55, 1.00)",
            "omega": 14,
            "zeta": 0.85
        },
        {
            "id": "overshoot",
            "label": "Overshoot",
            "timingMode": 0,
            "curve": "cubic-bezier(0.34, 1.45, 0.64, 1.00)",
            "omega": 14,
            "zeta": 0.85
        },
        {
            "id": "spring-fluid",
            "label": "Spring fluid",
            "timingMode": 1,
            "curve": "spring:18,0.80",
            "omega": 18,
            "zeta": 0.80
        },
        {
            "id": "spring-lively",
            "label": "Spring lively",
            "timingMode": 1,
            "curve": "spring:24,0.55",
            "omega": 24,
            "zeta": 0.55
        }
    ]

    Variant {
        name: "CurveThumbnail: bezier and spring curve previews"
        surface: true

        Row {
            spacing: Design.Metrics.space16

            Repeater {
                model: story.curveSamples

                delegate: Column {
                    required property var modelData

                    spacing: Design.Metrics.space4

                    CurveThumbnail {
                        implicitWidth: 84
                        implicitHeight: 52
                        timingMode: parent.modelData.timingMode
                        curve: parent.modelData.curve
                        omega: parent.modelData.omega
                        zeta: parent.modelData.zeta
                        accessibleName: parent.modelData.label
                        curveColor: story.activeCurvePreset === parent.modelData.id ? Design.Theme.accent : Design.Theme.text
                        onClicked: story.activeCurvePreset = parent.modelData.id
                    }

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: parent.modelData.label
                        textFormat: Text.PlainText
                        color: story.activeCurvePreset === parent.modelData.id ? Design.Theme.accent : Design.Theme.muted
                        font.pixelSize: Design.Metrics.textCaption
                    }
                }
            }
        }
    }

    Variant {
        name: "CurveEditorPanel: bezier mode with duration and spring mode"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            Flow {
                width: 820
                spacing: Design.Metrics.space20

                CurveEditorPanel {
                    width: 390
                    title: "Bezier easing"
                    timingMode: 0
                    curve: "cubic-bezier(0.22, 1.00, 0.36, 1.00)"
                    duration: 220
                    showDuration: true
                    onCurveApplied: curve => {
                        story.resetNotice = "";
                        story.appliedMode = "bezier";
                        story.appliedCurve = curve;
                    }
                    onDurationApplied: duration => {
                        story.resetNotice = "";
                        story.appliedMode = "bezier";
                        story.appliedDuration = duration;
                    }
                    onSpringApplied: (omega, zeta) => {
                        story.resetNotice = "";
                        story.appliedMode = "spring";
                        story.appliedOmega = omega;
                        story.appliedZeta = zeta;
                    }
                    onResetRequested: story.resetNotice = "Reset bezier curve"
                }

                CurveEditorPanel {
                    width: 390
                    title: "Spring physics"
                    timingMode: 1
                    omega: 18
                    zeta: 0.72
                    showDuration: false
                    onCurveApplied: curve => {
                        story.resetNotice = "";
                        story.appliedMode = "bezier";
                        story.appliedCurve = curve;
                    }
                    onDurationApplied: duration => {
                        story.resetNotice = "";
                        story.appliedMode = "bezier";
                        story.appliedDuration = duration;
                    }
                    onSpringApplied: (omega, zeta) => {
                        story.resetNotice = "";
                        story.appliedMode = "spring";
                        story.appliedOmega = omega;
                        story.appliedZeta = zeta;
                    }
                    onResetRequested: story.resetNotice = "Reset spring curve"
                }
            }

            Label {
                text: story.lastAppliedSummary
                textFormat: Text.PlainText
                color: Design.Theme.muted
                font.family: Design.Metrics.fontMono
                font.pixelSize: Design.Metrics.textCaption
            }
        }
    }

    Variant {
        name: "ProfileDiffView: grouped changes with color swatches and revert actions"
        surface: true

        Column {
            spacing: Design.Metrics.space12

            ProfileDiffView {
                width: 560
                rows: story.diffRows
                revertable: true
                onRevertRequested: source => {
                    story.diffRows = story.diffRows.filter(item => item.source !== source);
                }
            }

            Design.PushButton {
                text: "Restore sample differences"
                visible: story.diffRows.length < story.initialDiffRows.length
                onClicked: story.diffRows = story.initialDiffRows.slice()
            }
        }
    }

    Variant {
        name: "ProfileDiffView: empty state"
        surface: true

        ProfileDiffView {
            width: 380
            rows: []
            emptyText: "Profile matches defaults"
        }
    }
}
