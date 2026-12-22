// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "Main page"

        PanelFrame {
            QuickPanel {}
        }
    }

    Variant {
        name: "Wi-Fi"

        PanelFrame {
            QuickPanel {
                page: "wifi"
            }
        }
    }

    Variant {
        name: "Wi-Fi with search filter and an empty match"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {
                    page: "wifi"
                    wifiQuery: "stu"
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "wifi"
                    wifiQuery: "office"
                }
            }
        }
    }

    Variant {
        name: "Wi-Fi, a network asks for its password"

        PanelFrame {
            QuickPanel {
                page: "wifi"
                asking: "Studio"
            }
        }
    }

    Variant {
        name: "Wi-Fi, a network connects"

        PanelFrame {
            QuickPanel {
                page: "wifi"
                connecting: "Cafe guest"
            }
        }
    }

    Variant {
        name: "Wi-Fi off"

        PanelFrame {
            QuickPanel {
                page: "wifi"
                wifiOn: false
            }
        }
    }

    Variant {
        name: "Bluetooth"

        PanelFrame {
            QuickPanel {
                page: "bluetooth"
            }
        }
    }

    Variant {
        name: "Bluetooth with search filter and an empty match"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {
                    page: "bluetooth"
                    bluetoothQuery: "key"
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "bluetooth"
                    bluetoothQuery: "speaker"
                }
            }
        }
    }

    Variant {
        name: "Bluetooth, a device pairs"

        PanelFrame {
            QuickPanel {
                page: "bluetooth"
                pairing: "Phone"
            }
        }
    }

    Variant {
        name: "Sound, output"

        PanelFrame {
            QuickPanel {
                page: "sound"
            }
        }
    }

    Variant {
        name: "Sound, input"

        PanelFrame {
            QuickPanel {
                page: "sound"
                soundTab: "input"
            }
        }
    }

    Variant {
        name: "Sound, apps"

        PanelFrame {
            QuickPanel {
                page: "sound"
                soundTab: "apps"
            }
        }
    }

    Variant {
        name: "Main page, with a track that plays"

        PanelFrame {
            QuickPanel {
                track: "Halcyon, Orbital"
            }
        }
    }

    Variant {
        name: "A computer with no Bluetooth: the tile stays and it is dim"

        PanelFrame {
            QuickPanel {
                bluetoothState: "unavailable"
            }
        }
    }

    Variant {
        name: "Night light"

        PanelFrame {
            QuickPanel {
                page: "night"
            }
        }
    }

    Variant {
        name: "Night light, with the hours of the user"

        PanelFrame {
            QuickPanel {
                page: "night"
                nightSchedule: "hours"
            }
        }
    }

    Variant {
        name: "Night light off"

        PanelFrame {
            QuickPanel {
                page: "night"
                nightOn: false
            }
        }
    }

    Variant {
        name: "Power: the battery and the power mode"

        PanelFrame {
            QuickPanel {
                page: "power"
            }
        }
    }

    Variant {
        name: "Power, with a low battery. The full power is not available."

        PanelFrame {
            QuickPanel {
                page: "power"
                battery: 0.12
                powerMode: "saver"
            }
        }
    }

    Variant {
        name: "Power, while the battery charges"

        PanelFrame {
            QuickPanel {
                page: "power"
                battery: 0.64
                charging: true
            }
        }
    }

    Variant {
        name: "Power profiles with a thermal warning"

        PanelFrame {
            QuickPanel {
                page: "power"
                powerMode: "performance"
                powerDegraded: true
            }
        }
    }

    Variant {
        name: "Battery details: discharging, low battery and charging"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {
                    page: "battery"
                    battery: 0.82
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "battery"
                    battery: 0.14
                    powerMode: "balanced"
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "battery"
                    battery: 0.64
                    charging: true
                }
            }
        }
    }

    Variant {
        name: "Airplane mode: off, active and active with Bluetooth on"

        Row {
            spacing: Metrics.gapLoose

            PanelFrame {
                QuickPanel {
                    page: "airplane"
                    airplane: false
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "airplane"
                    airplane: true
                    airplaneBluetooth: false
                }
            }

            PanelFrame {
                QuickPanel {
                    page: "airplane"
                    airplane: true
                    airplaneBluetooth: true
                    airplaneRestore: true
                }
            }
        }
    }

    Variant {
        name: "Dark mode: Light, Dark and Follow system"

        PanelFrame {
            QuickPanel {
                page: "darkmode"
                colorMode: "system"
            }
        }
    }

    Variant {
        name: "Wallpaper quick page: current preview and Appearance links"

        PanelFrame {
            QuickPanel {
                page: "wallpaper"
            }
        }
    }
}
