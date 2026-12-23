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
        label: "Start from"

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
            title: "New algorithm"
            acceptText: "Create"

            StartFrom {
                current: 1
                model: [
                    {
                        "text": "Blank",
                        "windows": []
                    },
                    {
                        "text": "Main and stack",
                        "windows": [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
                    },
                    {
                        "text": "Grid",
                        "windows": [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]]
                    },
                    {
                        "text": "Binary split",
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
                    text: "Name"
                    value: "My main and stack"
                }
            }

            SettingSection {
                text: "Capabilities"

                SettingGroup {
                    width: parent.width

                    Repeater {
                        model: ["Windows in the main area", "Size of the main area", "Zones on top of each other", "Memory between sessions", "State of the script", "Lone window", "Follows the focus"]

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
                    text: "Open in the text editor"

                    Switch {
                        checked: true
                        Accessible.name: "Open in the text editor"
                    }
                }
            }
        }
    }

    Component {
        id: parentDialog

        DialogCard {
            title: "New profile"
            acceptText: "Save"

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Name"
                    value: "Streaming"
                }

                NameRow {
                    text: "Description"
                    value: "One large screen"
                }

                SettingRow {
                    text: "Parent"

                    ComboBox {
                        width: 240
                        model: ["Defaults", "Work", "Gaming"]
                        currentIndex: 1
                        Accessible.name: "Parent"
                    }
                }
            }
        }
    }

    Component {
        id: presetDialog

        DialogCard {
            title: "New preset"
            acceptText: "Save"

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Name"
                    value: "Soft halo copy"
                }
            }
        }
    }

    Component {
        id: renameDialog

        DialogCard {
            title: "New name"
            acceptText: "Rename"

            SettingGroup {
                width: parent.width

                NameRow {
                    text: "Name"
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
            title: "Parent of the profile"
            text: "The profile keeps only the settings that differ from its parent."
            acceptText: "Apply"

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Parent"

                    ComboBox {
                        width: 240
                        model: ["Defaults", "Work", "Laptop only"]
                        currentIndex: 1
                        Accessible.name: "Parent"
                    }
                }
            }
        }
    }
}
