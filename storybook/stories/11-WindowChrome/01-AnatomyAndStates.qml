// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Chrome as Chrome

// Interactive titlebar anatomy with toggleable Metrics dimension callouts,
// window button state matrix and focused, unfocused, urgent and modal window states.
Item {
    id: root

    property bool showCallouts: true
    property string densityOverride: "auto"
    property string materialOverride: "auto"
    property string buttonSide: "right"

    readonly property bool useCompact: densityOverride === "auto" ? Metrics.compact : densityOverride === "compact"
    readonly property bool useGlass: materialOverride === "auto" ? Theme.material === "glass" : materialOverride === "glass"
    readonly property string _unfocusedTitlePct: Math.round(Chrome.ChromeSpec.unfocusedTitleOpacity * 100) + "%"

    implicitHeight: content.height + 2 * Metrics.pageMargin

    // Reusable architectural callout pill with hairline border.
    component CalloutChip: Rectangle {
        property string label

        implicitWidth: txt.implicitWidth + Metrics.space10
        implicitHeight: 20
        radius: Metrics.radiusInner
        color: Theme.tint(Theme.accent, Theme.dark ? 0.2 : 0.14)
        border.width: Metrics.lineWidth
        border.color: Theme.tint(Theme.accent, 0.55)

        Text {
            id: txt

            anchors.centerIn: parent
            text: parent.label
            textFormat: Text.PlainText
            color: Theme.text
            font.family: Metrics.fontMono
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightStrongMono
        }
    }

    // Quiet state label placed outside window frames so titlebars remain clean.
    component StateStage: Column {
        id: stageWrap

        property string label
        default property alias stageContent: stageBox.data

        spacing: Metrics.space6

        Text {
            width: parent.width
            elide: Text.ElideRight
            text: stageWrap.label
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightStrong
        }

        Rectangle {
            id: stageBox

            width: parent.width
            height: 124
            radius: Metrics.radiusCard
            color: Theme.desktop
            border.width: Metrics.lineWidth
            border.color: Theme.line
            clip: true
        }
    }

    Column {
        id: content

        readonly property bool _narrow: width < 820

        x: Metrics.pageMargin
        y: Metrics.space12
        width: Math.max(240, Math.min(root.width - 2 * Metrics.pageMargin, 1060))
        spacing: Metrics.space12

        // Top controls for callouts, density, material and button placement.
        Flow {
            width: parent.width
            spacing: Metrics.space16

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Callouts"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Dimension callouts"
                    options: [
                        {
                            "value": true,
                            "text": "On"
                        },
                        {
                            "value": false,
                            "text": "Off"
                        }
                    ]
                    value: root.showCallouts
                    onPicked: value => root.showCallouts = value
                }
            }

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Density"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Titlebar density"
                    options: [
                        {
                            "value": "auto",
                            "text": "Auto"
                        },
                        {
                            "value": "comfortable",
                            "text": Chrome.ChromeSpec.titleBarComfortable + " px"
                        },
                        {
                            "value": "compact",
                            "text": Chrome.ChromeSpec.titleBarCompact + " px"
                        }
                    ]
                    value: root.densityOverride
                    onPicked: value => root.densityOverride = value
                }
            }

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Material"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Chrome material"
                    options: [
                        {
                            "value": "auto",
                            "text": "Auto"
                        },
                        {
                            "value": "glass",
                            "text": "Glass"
                        },
                        {
                            "value": "solid",
                            "text": "Solid"
                        }
                    ]
                    value: root.materialOverride
                    onPicked: value => root.materialOverride = value
                }
            }

            Row {
                spacing: Metrics.space8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Buttons"
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Segmented {
                    label: "Button side"
                    options: [
                        {
                            "value": "right",
                            "text": "Right"
                        },
                        {
                            "value": "left",
                            "text": "Left"
                        }
                    ]
                    value: root.buttonSide
                    onPicked: value => root.buttonSide = value
                }
            }
        }

        // Section 1: Titlebar blueprint with live Metrics callout overlay.
        Rectangle {
            width: parent.width
            height: root.showCallouts ? Math.max(176, calloutFlow.height + 148) : 144
            radius: Metrics.radiusSurface
            color: Theme.card
            border.width: Metrics.lineWidth
            border.color: Theme.line

            // Soft backdrop behind hero window so glass translucency reads clearly.
            Rectangle {
                id: heroBackdrop

                anchors.fill: parent
                anchors.margins: Metrics.space10
                radius: Metrics.radiusCard
                color: Theme.desktop
                clip: true

                Rectangle {
                    x: parent.width * 0.56
                    y: -parent.height * 0.45
                    width: parent.width * 0.52
                    height: width
                    radius: width / 2
                    color: Theme.tint(Theme.accent, Theme.dark ? 0.16 : 0.14)
                }

                Rectangle {
                    x: -parent.width * 0.08
                    y: parent.height * 0.22
                    width: parent.width * 0.34
                    height: width
                    radius: width / 2
                    color: Theme.tint(Theme.accent, Theme.dark ? 0.12 : 0.1)
                }

                // Top callout row wraps cleanly on narrow viewports above the hero window.
                Flow {
                    id: calloutFlow

                    readonly property real _naturalWidth: radiusChip.implicitWidth + rimChip.implicitWidth + iconChip.implicitWidth + buttonChip.implicitWidth + 3 * Metrics.space8

                    visible: root.showCallouts
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Metrics.space10
                    width: Math.max(120, Math.min(_naturalWidth, parent.width - 2 * Metrics.space16))
                    spacing: Metrics.space8

                    CalloutChip {
                        id: radiusChip
                        label: "radius " + Math.round(Chrome.ChromeSpec.floatingRadius) + " px"
                    }
                    CalloutChip {
                        id: rimChip
                        label: "rim " + Metrics.lineWidth + " px"
                    }
                    CalloutChip {
                        id: iconChip
                        label: "icon " + (root.useCompact ? 14 : Metrics.iconSmall) + " px + gap " + Metrics.iconGap + " px"
                    }
                    CalloutChip {
                        id: buttonChip
                        label: "buttons " + Chrome.ChromeSpec.buttonSize(root.useCompact) + " px / gap " + Chrome.ChromeSpec.buttonGap + " px"
                    }
                }

                // Left vertical height callout bracket beside the titlebar.
                Row {
                    visible: root.showCallouts && heroWindow.x >= 72
                    anchors.right: heroWindow.left
                    anchors.rightMargin: Metrics.space10
                    y: heroWindow.y
                    height: heroWindow.titleBarHeight
                    spacing: Metrics.space6

                    CalloutChip {
                        anchors.verticalCenter: parent.verticalCenter
                        label: Chrome.ChromeSpec.titleBarHeight(root.useCompact) + " px"
                    }

                    Item {
                        width: 8
                        height: parent.height

                        Rectangle {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            width: parent.width
                            height: Metrics.lineWidth
                            color: Theme.accent
                        }
                        Rectangle {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: Metrics.lineWidth
                            color: Theme.accent
                        }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.right: parent.right
                            width: parent.width
                            height: Metrics.lineWidth
                            color: Theme.accent
                        }
                    }
                }

                Chrome.WindowFrame {
                    id: heroWindow

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root.showCallouts ? calloutFlow.y + calloutFlow.height + Metrics.space10 : Metrics.space16
                    width: Math.max(180, Math.min(parent.width - 170, 740))
                    height: 104
                    mode: "floating"
                    focused: true
                    compact: root.useCompact
                    glass: root.useGlass
                    buttonSide: root.buttonSide
                    icon: "code"
                    title: "compositor.cpp"
                    subtitle: "Phosphor/src/core"

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space12
                        spacing: Metrics.space6

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Hover or press any titlebar action button to inspect live state layers."
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightStrong
                        }

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Titlebar " + Chrome.ChromeSpec.titleBarHeight(root.useCompact) + " px, target " + Chrome.ChromeSpec.buttonSize(root.useCompact) + " px, border " + Chrome.ChromeSpec.floatingBorderWidth + " px, stroke " + Metrics.iconStroke
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }

        // Section 2: Window button state matrix and Comfortable vs Compact comparison.
        Grid {
            width: parent.width
            columns: content._narrow ? 1 : 2
            columnSpacing: Metrics.space16
            rowSpacing: Metrics.space12

            readonly property real _leftW: content._narrow ? width : Math.max(0, (width - Metrics.space16) * 0.56)
            readonly property real _rightW: content._narrow ? width : Math.max(0, width - Metrics.space16 - _leftW)

            // Window button state matrix.
            Rectangle {
                width: parent._leftW
                height: 196
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: Metrics.lineWidth
                border.color: Theme.line
                clip: true

                Column {
                    anchors.fill: parent
                    anchors.margins: Metrics.space12
                    spacing: Metrics.space6

                    Row {
                        width: parent.width
                        spacing: Metrics.space10

                        Text {
                            id: buttonStatesHeading

                            text: "Window button states"
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textHeading
                            font.weight: Metrics.weightStrong
                        }

                        Text {
                            anchors.baseline: buttonStatesHeading.baseline
                            width: Math.max(0, parent.width - buttonStatesHeading.implicitWidth - Metrics.space10)
                            elide: Text.ElideRight
                            text: "Close uses danger tint only on hover or press"
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }

                    Row {
                        spacing: Metrics.space12

                        Item {
                            width: 78
                            height: 16
                        }

                        Repeater {
                            model: ["Min", "Max", "Rest", "Close", "Pin", "Float"]

                            Text {
                                required property string modelData

                                width: 32
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                            }
                        }
                    }

                    Repeater {
                        model: [
                            {
                                "label": "Rest (live)",
                                "focused": true,
                                "demo": ""
                            },
                            {
                                "label": "Hover",
                                "focused": true,
                                "demo": "hover"
                            },
                            {
                                "label": "Press",
                                "focused": true,
                                "demo": "press"
                            },
                            {
                                "label": "Unfocused",
                                "focused": false,
                                "demo": ""
                            }
                        ]

                        Row {
                            id: stateRow

                            required property var modelData

                            spacing: Metrics.space12

                            Text {
                                width: 78
                                anchors.verticalCenter: parent.verticalCenter
                                text: stateRow.modelData.label
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }

                            Repeater {
                                model: ["minimize", "maximize", "restore", "close", "pin", "float"]

                                Item {
                                    required property string modelData

                                    width: 32
                                    height: 28

                                    Chrome.WindowButton {
                                        anchors.centerIn: parent
                                        kind: modelData
                                        compact: root.useCompact
                                        focused: stateRow.modelData.focused
                                        active: modelData === "pin" && stateRow.modelData.demo === ""
                                        demoState: stateRow.modelData.demo
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Comfortable vs Compact density comparison.
            Rectangle {
                width: parent._rightW
                height: 196
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: Metrics.lineWidth
                border.color: Theme.line
                clip: true

                Column {
                    anchors.fill: parent
                    anchors.margins: Metrics.space12
                    spacing: Metrics.space10

                    Text {
                        text: "Density comparison"
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textHeading
                        font.weight: Metrics.weightStrong
                    }

                    Column {
                        width: parent.width
                        spacing: Metrics.space4

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Comfortable (" + Chrome.ChromeSpec.titleBarComfortable + " px bar, " + Chrome.ChromeSpec.buttonComfortable + " px buttons)"
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        Rectangle {
                            width: parent.width
                            height: Chrome.ChromeSpec.titleBarComfortable + 2
                            radius: Metrics.radiusControl
                            color: Theme.desktop
                            border.width: Metrics.lineWidth
                            border.color: Chrome.ChromeSpec.borderColor("floating", true, false)

                            Chrome.TitleBar {
                                anchors.fill: parent
                                anchors.margins: Metrics.lineWidth
                                compact: false
                                focused: true
                                glass: root.useGlass
                                buttonSide: root.buttonSide
                                topRadius: Math.max(0, Metrics.radiusControl - 1)
                                icon: "terminal"
                                title: "Afterglow"
                            }
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: Metrics.space4

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Compact (" + Chrome.ChromeSpec.titleBarCompact + " px bar, " + Chrome.ChromeSpec.buttonCompact + " px buttons)"
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        Rectangle {
                            width: parent.width
                            height: Chrome.ChromeSpec.titleBarCompact + 2
                            radius: Metrics.radiusControl
                            color: Theme.desktop
                            border.width: Metrics.lineWidth
                            border.color: Chrome.ChromeSpec.borderColor("floating", true, false)

                            Chrome.TitleBar {
                                anchors.fill: parent
                                anchors.margins: Metrics.lineWidth
                                compact: true
                                focused: true
                                glass: root.useGlass
                                buttonSide: root.buttonSide
                                topRadius: Math.max(0, Metrics.radiusControl - 1)
                                icon: "terminal"
                                title: "Afterglow"
                            }
                        }
                    }
                }
            }
        }

        // Section 3: Focused, Unfocused, Urgent and Modal window chrome states.
        Grid {
            width: parent.width
            columns: content._narrow ? 1 : 2
            columnSpacing: Metrics.space16
            rowSpacing: Metrics.space10

            readonly property real _cellW: content._narrow ? width : Math.max(0, (width - Metrics.space16) / 2)

            // 1. Focused floating.
            StateStage {
                width: parent._cellW
                label: "Focused floating"

                Chrome.WindowFrame {
                    anchors.fill: parent
                    anchors.margins: Metrics.space10
                    mode: "floating"
                    focused: true
                    compact: root.useCompact
                    glass: root.useGlass
                    buttonSide: root.buttonSide
                    icon: "terminal"
                    title: "Afterglow"
                    subtitle: "phosphor-works"

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space10
                        spacing: Metrics.space4

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Deep contact and ambient shadow with crisp accent rim."
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Full title contrast and elevated card header fill."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }

            // 2. Unfocused floating.
            StateStage {
                width: parent._cellW
                label: "Unfocused floating"

                Chrome.WindowFrame {
                    anchors.fill: parent
                    anchors.margins: Metrics.space10
                    mode: "floating"
                    focused: false
                    compact: root.useCompact
                    glass: root.useGlass
                    buttonSide: root.buttonSide
                    icon: "file"
                    title: "Release notes"
                    subtitle: "docs/chrome.md"

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space10
                        spacing: Metrics.space4

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Softer shadow, quiet border and " + root._unfocusedTitlePct + " title contrast."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Buttons step back until hovered so focus stays unambiguous."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }

            // 3. Urgent / Alert.
            StateStage {
                width: parent._cellW
                label: "Urgent"

                Chrome.WindowFrame {
                    anchors.fill: parent
                    anchors.margins: Metrics.space10
                    mode: "floating"
                    focused: false
                    urgent: true
                    compact: root.useCompact
                    glass: root.useGlass
                    buttonSide: root.buttonSide
                    icon: "bell"
                    title: "Build runner"
                    subtitle: "Job failed"

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space10
                        spacing: Metrics.space4

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Subtle danger titlebar wash, hairline rim and status dot."
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textBody
                            font.weight: Metrics.weightBody
                        }
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: "Draws attention calmly without text pills or harsh blocks."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }

            // 4. Modal parent + attached sheet.
            StateStage {
                width: parent._cellW
                label: "Modal sheet"

                Chrome.WindowFrame {
                    id: modalParent

                    anchors.fill: parent
                    anchors.margins: Metrics.space10
                    mode: "floating"
                    focused: false
                    modalDimmed: true
                    compact: root.useCompact
                    glass: root.useGlass
                    buttonSide: root.buttonSide
                    icon: "folder"
                    title: "Project workspace"

                    Column {
                        anchors.fill: parent
                        anchors.margins: Metrics.space10
                        spacing: Metrics.space6

                        Rectangle {
                            width: parent.width * 0.72
                            height: 8
                            radius: 4
                            color: Theme.field
                        }
                        Rectangle {
                            width: parent.width * 0.56
                            height: 8
                            radius: 4
                            color: Theme.field
                        }
                    }
                }

                // Focused modal child sheet elevated over the dimmed parent.
                Chrome.WindowFrame {
                    anchors.centerIn: modalParent
                    anchors.verticalCenterOffset: 6
                    width: Math.max(180, modalParent.width - 56)
                    height: 80
                    mode: "floating"
                    focused: true
                    compact: true
                    glass: root.useGlass
                    showButtons: false
                    icon: "save"
                    title: "Save changes?"

                    Row {
                        anchors.fill: parent
                        anchors.margins: Metrics.space8
                        spacing: Metrics.space8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, parent.width - discardBtn.implicitWidth - saveBtn.implicitWidth - 2 * Metrics.space8)
                            elide: Text.ElideRight
                            text: "Theme.shade dims the parent."
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }

                        PushButton {
                            id: discardBtn

                            anchors.verticalCenter: parent.verticalCenter
                            text: "Discard"
                        }

                        PushButton {
                            id: saveBtn

                            anchors.verticalCenter: parent.verticalCenter
                            highlighted: true
                            text: "Save"
                        }
                    }
                }
            }
        }
    }
}
