// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Storybook

Story {
    Variant {
        name: "Check boxes"

        Column {
            spacing: 10

            CheckBox {
                text: "Show zones on all screens"
                checked: true
            }
            CheckBox {
                text: "Restore size on unsnap"
            }
            CheckBox {
                text: "Some windows"
                checkState: Qt.PartiallyChecked
                tristate: true
            }
        }
    }

    Variant {
        name: "Radio buttons"

        Column {
            spacing: 10

            RadioButton {
                text: "Block"
                checked: true
            }
            RadioButton {
                text: "Beam"
            }
            RadioButton {
                text: "Underline"
            }
        }
    }

    Variant {
        name: "On a shell surface"
        surface: true

        Column {
            spacing: 10

            CheckBox {
                text: "Assigned only"
            }
            CheckBox {
                text: "Assigned only"
                checked: true
            }
            RadioButton {
                text: "Block"
            }
            RadioButton {
                text: "Block"
                checked: true
            }
        }
    }

    Variant {
        name: "Held"

        Column {
            spacing: 10

            CheckBox {
                text: "Show zones on all screens"
                down: true
            }
            RadioButton {
                text: "Block"
                checked: true
                down: true
            }
        }
    }

    Variant {
        name: "The keyboard focus. Tab moves it to the next one."

        Column {
            spacing: 10

            CheckBox {
                id: focused

                text: "Show zones on all screens"

                Timer {
                    interval: 100
                    running: true
                    onTriggered: focused.forceActiveFocus(Qt.TabFocusReason)
                }
            }
            CheckBox {
                text: "Restore size on unsnap"
                checked: true
            }
            RadioButton {
                text: "Block"
                checked: true
            }
        }
    }

    Variant {
        name: "Disabled"

        Column {
            spacing: 10
            enabled: false

            CheckBox {
                text: "Show zones on all screens"
                checked: true
            }
            CheckBox {
                text: "Restore size on unsnap"
            }
            CheckBox {
                text: "Some windows"
                checkState: Qt.PartiallyChecked
                tristate: true
            }
            RadioButton {
                text: "Block"
                checked: true
            }
            RadioButton {
                text: "Beam"
            }
        }
    }

    Variant {
        name: "Combo box"

        ComboBox {
            width: 190
            model: ["Main and stack", "Spiral", "Columns", "Monocle", "Dwindle", "Grid"]
        }
    }
}
