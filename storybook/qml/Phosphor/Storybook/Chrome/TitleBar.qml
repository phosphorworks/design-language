// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import "." as Chrome

// Phosphor server-side titlebar: 36 px comfortable or 30 px compact, quiet inner hairline rim,
// single-window header or integrated column TabStrip, and monochrome Phosphor action buttons.
Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property string icon: ""
    property bool focused: true
    property bool urgent: false
    property bool compact: Metrics.compact
    property bool maximized: false
    property bool glass: Theme.material === "glass"
    property real topRadius: ChromeSpec.floatingRadius
    property string buttonSide: "right" // "right" or "left"
    property bool showButtons: true
    property bool showPinButton: false
    property bool showFloatButton: false
    property bool pinned: false
    property bool floatingActive: false

    // When two or more entries exist, the header renders an integrated TabStrip.
    property var tabs: []
    property int currentTab: 0
    property int overflowCount: 0
    property int dropHighlightIndex: -1

    // Optional button state override for static anatomy renders.
    property string demoButton: ""
    property string demoButtonState: ""

    signal activated
    signal minimizeClicked
    signal maximizeClicked
    signal closeClicked
    signal pinToggled
    signal floatToggled
    signal tabSelected(int index)
    signal tabClosed(int index)

    readonly property bool _tabbed: tabs && tabs.length >= 2
    readonly property bool _buttonsLeft: buttonSide === "left"
    readonly property real _contentInset: compact ? Metrics.space10 : Metrics.space12

    implicitWidth: 460
    implicitHeight: ChromeSpec.titleBarHeight(compact)

    // Base glass or solid header fill clipped cleanly to top corners.
    Rectangle {
        id: fillLayer

        anchors.fill: parent
        topLeftRadius: root.topRadius
        topRightRadius: root.topRadius
        bottomLeftRadius: 0
        bottomRightRadius: 0
        color: ChromeSpec.headerFill(root.focused, root.glass, root.urgent)

        Behavior on color {
            Tint {}
        }

        // Subtle luminous sheen gives glass chrome quiet atmospheric depth.
        Rectangle {
            anchors.fill: parent
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            visible: root.glass
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Theme.tint(root.focused ? Theme.accent : Theme.text, Theme.dark ? (root.focused ? 0.08 : 0.03) : (root.focused ? 0.07 : 0.03))
                }
                GradientStop {
                    position: 1.0
                    color: "transparent"
                }
            }
        }

        // Urgent wash highlights a window that requests immediate attention.
        Rectangle {
            anchors.fill: parent
            topLeftRadius: parent.topLeftRadius
            topRightRadius: parent.topRightRadius
            visible: root.urgent
            color: Theme.tint(Theme.danger, Theme.dark ? 0.14 : 0.1)
        }

        // Top inner hairline rim echoes Lambent glass surfaces.
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Math.max(0, root.topRadius * 0.45)
            anchors.rightMargin: Math.max(0, root.topRadius * 0.45)
            height: Metrics.lineWidth
            color: root.urgent ? Theme.tint(Theme.danger, 0.72) : ChromeSpec.innerRimColor(root.focused, root.glass)
        }

        // Bottom hairline separates header chrome from application content.
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: Metrics.lineWidth
            color: root.urgent ? Theme.tint(Theme.danger, 0.45) : ChromeSpec.separatorColor(root.focused)
        }

        TapHandler {
            onTapped: root.activated()
        }
    }

    // Window action buttons, aligned right by default or left when configured.
    Row {
        id: buttonRow

        visible: root.showButtons
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: root._buttonsLeft ? undefined : parent.right
        anchors.left: root._buttonsLeft ? parent.left : undefined
        anchors.rightMargin: ChromeSpec.buttonMargin
        anchors.leftMargin: ChromeSpec.buttonMargin
        spacing: ChromeSpec.buttonGap

        WindowButton {
            visible: root.showPinButton && !root._buttonsLeft
            kind: "pin"
            compact: root.compact
            focused: root.focused
            active: root.pinned
            demoState: root.demoButton === "pin" ? root.demoButtonState : ""
            onClicked: root.pinToggled()
        }

        WindowButton {
            visible: root.showFloatButton && !root._buttonsLeft
            kind: "float"
            compact: root.compact
            focused: root.focused
            active: root.floatingActive
            demoState: root.demoButton === "float" ? root.demoButtonState : ""
            onClicked: root.floatToggled()
        }

        WindowButton {
            visible: root._buttonsLeft
            kind: "close"
            compact: root.compact
            focused: root.focused
            demoState: root.demoButton === "close" ? root.demoButtonState : ""
            onClicked: root.closeClicked()
        }

        WindowButton {
            kind: "minimize"
            compact: root.compact
            focused: root.focused
            demoState: root.demoButton === "minimize" ? root.demoButtonState : ""
            onClicked: root.minimizeClicked()
        }

        WindowButton {
            kind: root.maximized ? "restore" : "maximize"
            compact: root.compact
            focused: root.focused
            demoState: (root.demoButton === "maximize" || root.demoButton === "restore") ? root.demoButtonState : ""
            onClicked: root.maximizeClicked()
        }

        WindowButton {
            visible: root.showFloatButton && root._buttonsLeft
            kind: "float"
            compact: root.compact
            focused: root.focused
            active: root.floatingActive
            demoState: root.demoButton === "float" ? root.demoButtonState : ""
            onClicked: root.floatToggled()
        }

        WindowButton {
            visible: root.showPinButton && root._buttonsLeft
            kind: "pin"
            compact: root.compact
            focused: root.focused
            active: root.pinned
            demoState: root.demoButton === "pin" ? root.demoButtonState : ""
            onClicked: root.pinToggled()
        }

        WindowButton {
            visible: !root._buttonsLeft
            kind: "close"
            compact: root.compact
            focused: root.focused
            demoState: root.demoButton === "close" ? root.demoButtonState : ""
            onClicked: root.closeClicked()
        }
    }

    // Integrated TabStrip replaces single-window title when a column holds tabbed windows.
    Chrome.TabStrip {
        id: strip

        visible: root._tabbed
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: root._buttonsLeft && root.showButtons ? buttonRow.right : parent.left
        anchors.leftMargin: root._buttonsLeft && root.showButtons ? Metrics.space8 : ChromeSpec.buttonMargin
        anchors.right: !root._buttonsLeft && root.showButtons ? buttonRow.left : parent.right
        anchors.rightMargin: Metrics.space8
        height: root.height - Metrics.space6
        tabs: root.tabs
        currentIndex: root.currentTab
        focused: root.focused
        compact: root.compact
        overflowCount: root.overflowCount
        dropHighlightIndex: root.dropHighlightIndex
        onTabSelected: index => root.tabSelected(index)
        onTabClosed: index => root.tabClosed(index)
    }

    // Single-window title area: optional urgent dot, app icon, title and optional subtitle.
    Item {
        id: titleRegion

        visible: !root._tabbed
        clip: true
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: root._buttonsLeft && root.showButtons ? buttonRow.right : parent.left
        anchors.leftMargin: root._buttonsLeft && root.showButtons ? Metrics.space10 : root._contentInset
        anchors.right: !root._buttonsLeft && root.showButtons ? buttonRow.left : parent.right
        anchors.rightMargin: Metrics.space8

        Row {
            id: leadingMarks

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space6

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.urgent
                width: Metrics.space6
                height: Metrics.space6
                radius: width / 2
                color: Theme.danger
            }

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.icon !== ""
                name: root.icon
                size: root.compact ? 14 : Metrics.iconSmall
                color: root.urgent ? Theme.danger : (root.focused ? Theme.text : Theme.muted)
                opacity: root.focused || root.urgent ? 1 : ChromeSpec.unfocusedTitleOpacity
            }
        }

        Row {
            id: titleRow

            readonly property bool _showSubtitle: root.subtitle !== "" && width - Math.min(titleText.implicitWidth, width) > 56

            anchors.left: leadingMarks.width > 0 ? leadingMarks.right : parent.left
            anchors.leftMargin: leadingMarks.width > 0 ? Metrics.iconGap : 0
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8
            clip: true

            Text {
                id: titleText

                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, Math.min(implicitWidth, titleRow._showSubtitle ? Math.max(40, titleRow.width - Math.min(subtitleText.implicitWidth, titleRow.width * 0.42) - Metrics.space8) : titleRow.width))
                text: root.title
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.focused ? Theme.text : Theme.muted
                opacity: root.focused ? 1 : ChromeSpec.unfocusedTitleOpacity
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
                font.weight: Metrics.weightStrong

                Behavior on color {
                    Tint {}
                }
            }

            Text {
                id: subtitleText

                visible: titleRow._showSubtitle
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, titleRow.width - titleText.width - Metrics.space8)
                text: root.subtitle
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.muted
                opacity: root.focused ? 0.85 : 0.55
                font.family: Metrics.fontMono
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightBody
            }
        }
    }
}
