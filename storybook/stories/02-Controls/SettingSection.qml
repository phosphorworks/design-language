// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "A section with a name"

        SettingSection {
            width: 560
            text: "Gaps"

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Between windows"

                    SpinBox {
                        value: 8
                        suffix: "px"
                        Accessible.name: "Between windows"
                    }
                }

                SettingRow {
                    text: "At the screen edge"

                    SpinBox {
                        value: 12
                        suffix: "px"
                        Accessible.name: "At the screen edge"
                    }
                }
            }
        }
    }

    Variant {
        name: "A switch turns the section off"

        SettingSection {
            width: 560
            text: "Focus follows the pointer"
            active: follow.checked

            trailing: Switch {
                id: follow

                Accessible.name: "Focus follows the pointer"
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Delay"

                    SpinBox {
                        to: 1000
                        stepSize: 50
                        value: 150
                        suffix: "ms"
                        Accessible.name: "Delay"
                    }
                }

                SettingRow {
                    text: "Raise the window"

                    Switch {
                        checked: true
                        Accessible.name: "Raise the window"
                    }
                }
            }
        }
    }

    Variant {
        name: "A section that a different app adds to the page"

        SettingSection {
            width: 560
            text: "KWin"
            source: "PlasmaZones"

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Replace KWin workspace shortcuts"

                    Switch {
                        checked: true
                        Accessible.name: "Replace KWin workspace shortcuts"
                    }
                }
            }
        }
    }

    Variant {
        name: "A planned section"

        SettingSection {
            width: 560
            text: "Color profiles"
            planned: true

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "ICC profile"

                    ComboBox {
                        model: ["sRGB", "Display P3"]
                        Accessible.name: "ICC profile"
                    }
                }

                SettingRow {
                    text: "Wide color gamut"

                    Switch {
                        Accessible.name: "Wide color gamut"
                    }
                }
            }
        }
    }

    Variant {
        name: "A planned section with a source and a switch"

        SettingSection {
            width: 560
            text: "Per-app shaders"
            source: "PlasmaZones"
            planned: true

            trailing: Switch {
                checked: true
                Accessible.name: "Per-app shaders"
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Shader pack"

                    ComboBox {
                        model: ["Aurora", "Ember"]
                        Accessible.name: "Shader pack"
                    }
                }
            }
        }
    }
}
