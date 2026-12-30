// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "All screens"

        ScreenBar {
            screens: ["DP-1", "HDMI-A-1", "eDP-1"]
            currentScreen: ""
            onScreenPicked: screenId => {
                currentScreen = screenId;
            }
        }
    }

    Variant {
        name: "A screen with overrides and the reset button"

        ScreenBar {
            screens: [
                {
                    "id": "DP-1",
                    "label": "DP-1 (2560x1440)"
                },
                {
                    "id": "HDMI-A-1",
                    "label": "HDMI-A-1 (1920x1080)"
                },
                {
                    "id": "eDP-1",
                    "label": "Built-in display"
                }
            ]
            currentScreen: "DP-1"
            currentScreenModified: true
            onScreenPicked: screenId => {
                currentScreen = screenId;
                currentScreenModified = screenId === "DP-1";
            }
            onResetScreenRequested: {
                currentScreenModified = false;
            }
        }
    }

    Variant {
        name: "Single screen mode without the all-screens option"

        ScreenBar {
            onlyScreen: true
            screens: [
                {
                    "id": "DP-1",
                    "label": "DP-1"
                },
                {
                    "id": "HDMI-A-1",
                    "label": "HDMI-A-1"
                }
            ]
            currentScreen: "HDMI-A-1"
            onScreenPicked: screenId => {
                currentScreen = screenId;
            }
        }
    }

    Variant {
        name: "No screens in single screen mode"

        ScreenBar {
            onlyScreen: true
            screens: []
        }
    }

    Variant {
        name: "In the heading of a setting section"

        SettingSection {
            width: 560
            text: "Gaps"

            trailing: ScreenBar {
                id: sectionBar

                screens: ["DP-1", "HDMI-A-1"]
                currentScreen: "DP-1"
                currentScreenModified: true
                onScreenPicked: screenId => {
                    currentScreen = screenId;
                    currentScreenModified = screenId === "DP-1";
                }
                onResetScreenRequested: {
                    currentScreenModified = false;
                }
            }

            SettingGroup {
                width: parent.width

                SettingRow {
                    text: "Between windows"
                    modified: sectionBar.currentScreenModified
                    onReset: sectionBar.currentScreenModified = false

                    SpinBox {
                        from: 0
                        to: 48
                        value: sectionBar.currentScreenModified ? 12 : 8
                        suffix: "px"
                        Accessible.name: "Between windows"
                    }
                }

                SettingRow {
                    text: "At the screen edge"

                    SpinBox {
                        from: 0
                        to: 48
                        value: 8
                        suffix: "px"
                        Accessible.name: "At the screen edge"
                    }
                }
            }
        }
    }
}
