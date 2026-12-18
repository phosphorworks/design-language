// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Effects
import Phosphor.Design
import "." as Chrome

// Formal Phosphor server-side window chrome container.
// Supports floating, tiled, scrolling, maximized and CSD coexistence modes across schemes.
Item {
    id: root

    // Layout mode: "floating", "tiled", "scrolling", "maximized" or "csd".
    property string mode: "floating"
    property bool focused: true
    property bool urgent: false
    property bool modalDimmed: false
    property bool showTitleBar: mode !== "csd"
    property bool compact: Metrics.compact
    property bool glass: Theme.material === "glass"
    property bool shadowEnabled: mode === "floating" || mode === "csd"

    property string title: ""
    property string subtitle: ""
    property string icon: ""
    property string buttonSide: "right"
    property bool showButtons: true
    property bool showPinButton: false
    property bool showFloatButton: false
    property bool pinned: false
    property bool floatingActive: false

    property var tabs: []
    property int currentTab: 0
    property int overflowCount: 0
    property int dropHighlightIndex: -1

    property string demoButton: ""
    property string demoButtonState: ""

    default property alias content: bodySlot.data

    signal activated
    signal minimizeClicked
    signal maximizeClicked
    signal closeClicked
    signal pinToggled
    signal floatToggled
    signal tabSelected(int index)
    signal tabClosed(int index)

    readonly property real frameRadius: ChromeSpec.windowRadius(mode)
    readonly property real frameBorderWidth: ChromeSpec.borderWidth(mode, focused, urgent)
    readonly property color frameBorderColor: ChromeSpec.borderColor(mode, focused, urgent)
    readonly property real titleBarHeight: showTitleBar ? ChromeSpec.titleBarHeight(compact) : 0
    readonly property bool _showShadow: shadowEnabled && (mode === "floating" || mode === "csd")

    implicitWidth: 460
    implicitHeight: 300

    // Layered ambient and contact elevation for floating and CSD windows only.
    Rectangle {
        visible: root._showShadow && root.focused
        x: -10
        y: 2
        width: root.width + 20
        height: root.height + 22
        radius: root.frameRadius + 10
        color: Theme.tint(Theme.shade, ChromeSpec.shadowAlpha(true, 2))
    }

    Rectangle {
        visible: root._showShadow
        x: root.focused ? -5 : -3
        y: root.focused ? 3 : 2
        width: root.width + (root.focused ? 10 : 6)
        height: root.height + (root.focused ? 12 : 6)
        radius: root.frameRadius + (root.focused ? 5 : 3)
        color: Theme.tint(Theme.shade, ChromeSpec.shadowAlpha(root.focused, 1))
    }

    Rectangle {
        visible: root._showShadow
        x: -1
        y: 1
        width: root.width + 2
        height: root.height + 3
        radius: root.frameRadius + 1
        color: Theme.tint(Theme.shade, ChromeSpec.shadowAlpha(root.focused, 0))
    }

    // Subtle accent outer halo around focused floating windows when Theme.glow stays on.
    Rectangle {
        visible: Theme.glow && root.focused && !root.urgent && root.mode === "floating"
        anchors.fill: parent
        anchors.margins: -2
        radius: root.frameRadius + 2
        color: "transparent"
        border.width: 2
        border.color: Theme.tint(Theme.accent, Theme.dark ? 0.22 : 0.14)
    }

    // Main window surface.
    Rectangle {
        id: frame

        anchors.fill: parent
        radius: root.frameRadius
        color: ChromeSpec.bodyFill(root.glass)

        Chrome.TitleBar {
            id: bar

            visible: root.showTitleBar
            x: root.frameBorderWidth
            y: root.frameBorderWidth
            width: Math.max(0, frame.width - 2 * root.frameBorderWidth)
            height: root.titleBarHeight
            title: root.title
            subtitle: root.subtitle
            icon: root.icon
            focused: root.focused
            urgent: root.urgent
            compact: root.compact
            maximized: root.mode === "maximized"
            glass: root.glass
            topRadius: Math.max(0, root.frameRadius - root.frameBorderWidth)
            buttonSide: root.buttonSide
            showButtons: root.showButtons
            showPinButton: root.showPinButton
            showFloatButton: root.showFloatButton
            pinned: root.pinned
            floatingActive: root.floatingActive
            tabs: root.tabs
            currentTab: root.currentTab
            overflowCount: root.overflowCount
            dropHighlightIndex: root.dropHighlightIndex
            demoButton: root.demoButton
            demoButtonState: root.demoButtonState

            onActivated: root.activated()
            onMinimizeClicked: root.minimizeClicked()
            onMaximizeClicked: root.maximizeClicked()
            onCloseClicked: root.closeClicked()
            onPinToggled: root.pinToggled()
            onFloatToggled: root.floatToggled()
            onTabSelected: index => root.tabSelected(index)
            onTabClosed: index => root.tabClosed(index)
        }

        // Application content viewport below the titlebar.
        Item {
            id: body

            x: root.frameBorderWidth
            y: root.frameBorderWidth + (root.showTitleBar ? bar.height : 0)
            width: Math.max(0, frame.width - 2 * root.frameBorderWidth)
            height: Math.max(0, frame.height - y - root.frameBorderWidth)
            clip: true
            layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software && root.frameRadius > 0
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }

            TapHandler {
                onTapped: root.activated()
            }

            Item {
                id: bodySlot

                anchors.fill: parent
            }

            // Modal parent scrim dims background content while a modal sheet opens.
            Rectangle {
                anchors.fill: parent
                visible: root.modalDimmed
                color: Theme.shade
            }
        }

        Rectangle {
            id: bodyMask

            width: body.width
            height: body.height
            visible: false
            layer.enabled: body.layer.enabled
            topLeftRadius: root.showTitleBar ? 0 : Math.max(0, root.frameRadius - root.frameBorderWidth)
            topRightRadius: topLeftRadius
            bottomLeftRadius: Math.max(0, root.frameRadius - root.frameBorderWidth)
            bottomRightRadius: bottomLeftRadius
            color: Theme.text
        }

        // Crisp inner hairline rim for glass frames without a titlebar.
        Rectangle {
            visible: !root.showTitleBar && root.glass
            anchors.fill: parent
            anchors.margins: root.frameBorderWidth
            radius: Math.max(0, root.frameRadius - root.frameBorderWidth)
            color: "transparent"
            border.width: Metrics.lineWidth
            border.color: ChromeSpec.innerRimColor(root.focused, root.glass)
        }

        // Outer frame border painted above content so square clients never break the rim.
        Rectangle {
            anchors.fill: parent
            radius: root.frameRadius
            color: "transparent"
            border.width: root.frameBorderWidth
            border.color: root.frameBorderColor

            Behavior on border.color {
                Tint {}
            }
        }
    }
}
