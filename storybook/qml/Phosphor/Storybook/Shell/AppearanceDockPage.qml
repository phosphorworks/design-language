// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The "Dock and apps" page of Appearance. The bar and the dock show the same apps. Thus the apps
// that show and the marks of an app are one setting for the two. With the dock off, its other rows
// have no effect. `edited` tells the window that a value changed.
Column {
    id: root

    property bool dock: true

    // The user changed the switch of the dock. The owner sets `dock`.
    signal dockPicked(bool on)
    signal edited

    // A setting with a small number of options, which all show.
    component Choice: SettingRow {
        id: choice

        // Each option is [value, text].
        property var options: []
        property string value

        width: parent.width

        Segmented {
            label: choice.text
            options: choice.options.map(option => ({
                        "value": option[0],
                        "text": option[1]
                    }))
            value: choice.value
            opacity: enabled ? 1 : Theme.disabled
            onPicked: value => {
                choice.value = value;
                root.edited();
            }
        }
    }

    component Range: SettingRow {
        id: range

        property alias from: slider.from
        property alias to: slider.to
        property alias stepSize: slider.stepSize
        property alias value: slider.value
        property alias suffix: slider.suffix
        property alias format: slider.format

        width: parent.width

        Slider {
            id: slider

            width: 260
            snapMode: Slider.SnapAlways
            Accessible.name: range.text
            onMoved: root.edited()
        }
    }

    component Mark: SettingRow {
        id: mark

        width: parent.width

        Switch {
            checked: true
            Accessible.name: mark.text
            onToggled: root.edited()
        }
    }

    spacing: Metrics.gapLoose

    AppearanceCard {
        title: "Dock"

        SettingRow {
            width: parent.width
            text: "Show the dock"

            Switch {
                checked: root.dock
                Accessible.name: "Show the dock"
                onToggled: {
                    root.dockPicked(checked);
                    root.edited();
                }
            }
        }

        Choice {
            enabled: root.dock
            text: "Edge of the screen"
            options: [["bottom", "Bottom"], ["top", "Top"], ["left", "Left"], ["right", "Right"]]
            value: "bottom"
        }

        Range {
            enabled: root.dock
            text: "Size of the icons"
            from: 32
            to: 64
            stepSize: 4
            value: 40
            suffix: "px"
        }

        Range {
            enabled: root.dock
            text: "Size below the pointer"
            from: 100
            to: 200
            stepSize: 10
            value: 140
            format: value => value <= 100 ? "Off" : Math.round(value) + " %"
        }

        Choice {
            enabled: root.dock
            text: "Hide the dock"
            options: [["never", "Never"], ["dodge", "Behind a window"], ["always", "Always"]]
            value: "never"
        }
    }

    AppearanceCard {
        title: "Apps"

        Choice {
            text: "Apps that run"
            options: [["all", "All workspaces"], ["workspace", "This workspace"]]
            value: "all"
        }

        Choice {
            text: "Windows of one app"
            options: [["app", "One icon"], ["window", "An icon for each"]]
            value: "app"
        }

        Mark {
            text: "Name below the pointer"
        }

        Mark {
            text: "Dot for an app that runs"
        }

        Mark {
            text: "Pill for the app with the focus"
        }

        Mark {
            text: "Move when an app needs you"
        }

        Mark {
            text: "Lines between the groups"
        }

        // The badge and its number are one setting, because the number needs the badge.
        Choice {
            text: "New items"
            options: [["off", "Off"], ["badge", "Badge"], ["number", "Number"]]
            value: "number"
        }
    }
}
