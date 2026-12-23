// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The dialogs that make or name an item: an algorithm, a profile with its parent, and a preset.
// `variant` selects one.
Item {
    id: root

    property string variant: "algorithm"

    implicitWidth: loader.width
    implicitHeight: loader.height

    Loader {
        id: loader

        sourceComponent: root.variant === "parent" ? parentDialog : root.variant === "preset" ? presetDialog : root.variant === "rename" ? renameDialog : root.variant === "set-parent" ? setParentDialog : algorithmDialog
    }

    component StartFrom: PickerStrip {
        width: parent.width
        label: "Choose a starting point"

        delegate: Rectangle {
            width: 88
            height: 54
            radius: Metrics.radiusInner
            color: Theme.field

            LayoutPreview {
                anchors.fill: parent
                anchors.margins: Metrics.space2
                windowColor: parent.parent.selected ? Theme.tint(Theme.accent, 0.45) : Theme.track
                windows: parent.parent.modelData.windows.map(w => ({
                            "x": w[0],
                            "y": w[1],
                            "w": w[2],
                            "h": w[3]
                        }))
            }
        }
    }

    component NameRow: SettingRow {
        property string value

        TextField {
            height: Metrics.controlHeight
            width: 240
            text: parent.parent.value
            Accessible.name: parent.parent.text
        }
    }

    Component {
        id: algorithmDialog

        DialogCard {
            width: 560
            title: "New Algorithm"
            acceptText: "Create Algorithm"

            StartFrom {
                current: 1
                model: [
                    {
                        "text": "Blank",
                        "windows": []
                    },
                    {
                        "text": "Master + Stack",
                        "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
                    },
                    {
                        "text": "Grid",
                        "windows": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
                    },
                    {
                        "text": "Binary Split",
                        "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.25, 0.5], [0.75, 0.5, 0.25, 0.5]]
                    },
                    {
                        "text": "Deck",
                        "windows": [[0, 0, 0.8, 1], [0.8, 0, 0.1, 1], [0.9, 0, 0.1, 1]]
                    }
                ]
            }

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Algorithm Name"
                    value: "My Master + Stack"
                }
            }

            SettingSection {
                text: "Capabilities"

                SettingGroup {
                    width: parent.width

                    Repeater {
                        model: ["Master count", "Split ratio", "Overlapping zones", "Persistent memory", "Script state", "Single window", "Follows focus"]

                        SettingRow {
                            id: capability

                            required property int index
                            required property string modelData

                            text: modelData

                            Switch {
                                checked: capability.index < 2
                                Accessible.name: capability.modelData
                            }
                        }
                    }
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Open in text editor after creation"

                    Switch {
                        checked: true
                        Accessible.name: "Open in text editor after creation"
                    }
                }
            }
        }
    }

    Component {
        id: parentDialog

        DialogCard {
            title: "Save current settings"
            acceptText: "Save"

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Profile name"
                    value: "Streaming"
                }

                NameRow {
                    text: "Description"
                    value: "One large screen"
                }

                SettingRow {
                    text: "Inherit from"

                    ComboBox {
                        width: 240
                        model: ["Defaults", "Work", "Gaming"]
                        currentIndex: 1
                        Accessible.name: "Inherit from"
                    }
                }
            }
        }
    }

    Component {
        id: presetDialog

        DialogCard {
            title: "Save Preset"
            acceptText: "Save"

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Preset name"
                    value: "Soft halo copy"
                }
            }
        }
    }

    Component {
        id: renameDialog

        DialogCard {
            title: "Rename Profile"
            acceptText: "Rename"

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Profile name"
                    value: "Gaming"
                }

                NameRow {
                    text: "Description"
                    value: "No gaps, one screen"
                }
            }
        }
    }

    Component {
        id: setParentDialog

        DialogCard {
            title: "Set Parent Profile"
            text: "Only settings that differ from the parent are stored in this profile."
            acceptText: "Set parent"

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Inherit from"

                    ComboBox {
                        width: 240
                        model: ["Defaults", "Work", "Laptop only"]
                        currentIndex: 1
                        Accessible.name: "Parent profile"
                    }
                }
            }
        }
    }
}
