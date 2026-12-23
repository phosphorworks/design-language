// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The overlay that shows the zones during a drag. The first tab is its look. The second tab
// gives one layout an effect of its own: a layout uses the effect of all layouts until the user
// changes it.
Column {
    id: root

    // The user pressed a link to a page.
    signal opened(string name)

    property string variant
    property string tab
    property var modules: ["placement", "plasmazones"]
    property var modes: ["snapping", "tiling", "scrolling"]

    readonly property bool layouts: tab === "Layouts"

    spacing: Metrics.gapSection

    // The picture of the overlay, above the group that changes it.
    PreviewFrame {
        width: Math.min(parent.width, Metrics.pageWidth)
        height: 132
        visible: !root.layouts

        Row {
            anchors.centerIn: parent
            spacing: Metrics.space6

            Repeater {
                model: 3

                Rectangle {
                    required property int index

                    width: index === 1 ? 150 : 96
                    height: 96
                    radius: Metrics.radiusControl
                    color: Theme.tint(Theme.accent, index === 1 ? 0.45 : 0.14)
                    border.width: 2
                    border.color: Theme.tint(Theme.accent, index === 1 ? 1 : 0.5)

                    Text {
                        anchors.centerIn: parent
                        text: parent.index + 1
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textTitle
                        font.weight: Metrics.weightStrong
                    }
                }
            }
        }
    }

    SettingsPage {
        onOpened: name => root.opened(name)
        width: parent.width
        page: "overlays"
        tab: "Look"
        variant: root.variant
        modules: root.modules
        modes: root.modes
        visible: !root.layouts
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.layouts
        text: "All layouts"

        SettingGroup {
            width: parent.width

            SettingRow {
                text: "Shader pack"

                ComboBox {
                    width: 180
                    model: ["No effect", "Soft glass", "Sonic ripple", "Neon grid"]
                    currentIndex: 1
                    Accessible.name: "Shader pack"
                }
            }
        }
    }

    SettingSection {
        width: Math.min(parent.width, Metrics.pageWidth)
        visible: root.layouts
        text: "Layouts"

        SettingGroup {
            width: parent.width

            Repeater {
                model: ["Columns", "Main and side", "Grid", "Wide center"]

                ExpandRow {
                    id: layout

                    required property int index
                    required property string modelData
                    readonly property bool own: index === 1

                    text: modelData
                    expanded: own

                    trailing: Text {
                        text: layout.own ? "Sonic ripple" : "Same as all layouts"
                        color: layout.own ? Theme.text : Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                        font.weight: Metrics.weightBody
                    }

                    SettingRow {
                        text: "Shader pack"
                        modified: true

                        ComboBox {
                            width: 180
                            model: ["No effect", "Soft glass", "Sonic ripple", "Neon grid"]
                            currentIndex: 2
                            Accessible.name: "Shader pack"
                        }
                    }

                    SettingRow {
                        text: "Preset"

                        ComboBox {
                            model: ["None", "Slow", "Wide"]
                            Accessible.name: "Preset"
                        }
                    }

                    ParamRow {
                        text: "Rings"

                        SpinBox {
                            from: 8
                            to: 48
                            value: 24
                            Accessible.name: "Rings"
                        }
                    }

                    ParamRow {
                        text: "Color"

                        ColorButton {
                            text: "Color"
                            color: Theme.accent
                        }
                    }
                }
            }
        }
    }
}
