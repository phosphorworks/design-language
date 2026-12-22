// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// System status indicators in the bar: visibility and order settings, overflow list and quick
// context menus for individual indicators.
Story {
    Variant {
        name: "Status icon settings: bar preview, icon limit and per-icon visibility"

        PanelFrame {
            StatusIconsPanel {
                page: "settings"
            }
        }
    }

    Variant {
        name: "Settings with tight icon limit: extra indicators move to overflow"

        PanelFrame {
            StatusIconsPanel {
                page: "settings"
                maxVisible: 2
                showBatteryPercentage: false
            }
        }
    }

    Variant {
        name: "Settings with a service error notice"

        PanelFrame {
            StatusIconsPanel {
                page: "settings"
                errorText: "Could not save icon order. Try again."
            }
        }
    }

    Variant {
        name: "Overflow menu: indicators that do not fit in the bar"

        PanelFrame {
            StatusIconsPanel {
                page: "overflow"
                maxVisible: 3
            }
        }
    }

    Variant {
        name: "Overflow menu when all visible indicators fit in the bar"

        PanelFrame {
            StatusIconsPanel {
                page: "overflow"
                maxVisible: 6
            }
        }
    }

    Variant {
        name: "Audio indicator menu: volume slider, mute toggle and output devices"

        PanelFrame {
            StatusIconsPanel {
                page: "audio"
                hasBack: true
            }
        }
    }

    Variant {
        name: "Battery indicator menu: charge meter and Power saver action"

        PanelFrame {
            StatusIconsPanel {
                page: "battery"
            }
        }
    }

    Variant {
        name: "Power profile indicator menu: radio profile selector"

        PanelFrame {
            StatusIconsPanel {
                page: "power"
            }
        }
    }

    Variant {
        name: "Wi-Fi indicator menu: quick toggle and network list link"

        PanelFrame {
            StatusIconsPanel {
                page: "wifi"
            }
        }
    }
}
