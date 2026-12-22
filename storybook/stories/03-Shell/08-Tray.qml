// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "Apps, one needs the user"

        PanelFrame {
            TrayPanel {}
        }
    }

    Variant {
        name: "The menu of an app"

        PanelFrame {
            TrayPanel {
                open: "Nextcloud"
            }
        }
    }

    Variant {
        name: "A submenu"

        PanelFrame {
            TrayPanel {
                open: "Nextcloud"
                submenu: "Pause syncing"
            }
        }
    }

    Variant {
        name: "Menu with checkable, disabled and submenu entries"

        PanelFrame {
            TrayPanel {
                open: "OBS Studio"
            }
        }
    }

    Variant {
        name: "Submenu with radio choices"

        PanelFrame {
            TrayPanel {
                open: "OBS Studio"
                submenu: "Profile"
            }
        }
    }

    Variant {
        name: "More apps than the grid shows"

        PanelFrame {
            TrayPanel {
                apps: [
                    {
                        "icon": "cloud",
                        "name": "Nextcloud",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "phone",
                        "name": "KDE Connect",
                        "attention": true,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "record",
                        "name": "OBS Studio",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "key",
                        "name": "KeePassXC",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "sync",
                        "name": "Syncthing",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "download",
                        "name": "qBittorrent",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "game",
                        "name": "Steam",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "chat",
                        "name": "Discord",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "disk",
                        "name": "Backups",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "send",
                        "name": "Mail",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "restart",
                        "name": "Updates",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "lock",
                        "name": "VPN",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    }
                ]
            }
        }
    }

    Variant {
        name: "The full grid"

        PanelFrame {
            TrayPanel {
                expanded: true
                apps: [
                    {
                        "icon": "cloud",
                        "name": "Nextcloud",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "phone",
                        "name": "KDE Connect",
                        "attention": true,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "record",
                        "name": "OBS Studio",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "key",
                        "name": "KeePassXC",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "sync",
                        "name": "Syncthing",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "download",
                        "name": "qBittorrent",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "game",
                        "name": "Steam",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "chat",
                        "name": "Discord",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "disk",
                        "name": "Backups",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "send",
                        "name": "Mail",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "restart",
                        "name": "Updates",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    },
                    {
                        "icon": "lock",
                        "name": "VPN",
                        "attention": false,
                        "pinned": false,
                        "menu": [["power", "Quit"]]
                    }
                ]
            }
        }
    }

    Variant {
        name: "Two apps"

        PanelFrame {
            TrayPanel {
                apps: [
                    {
                        "icon": "cloud",
                        "name": "Nextcloud",
                        "attention": false,
                        "pinned": true,
                        "menu": []
                    },
                    {
                        "icon": "key",
                        "name": "KeePassXC",
                        "attention": false,
                        "pinned": false,
                        "menu": []
                    }
                ]
            }
        }
    }

    Variant {
        name: "No apps"

        PanelFrame {
            TrayPanel {
                apps: []
            }
        }
    }

    Variant {
        name: "The menu of an app loads"

        PanelFrame {
            TrayPanel {
                open: "Syncthing"
                menuState: "loading"
            }
        }
    }

    Variant {
        name: "The app did not send its menu"

        PanelFrame {
            TrayPanel {
                open: "Syncthing"
                menuState: "failed"
            }
        }
    }

    Variant {
        name: "An app with no action: only the switch for the bar"

        PanelFrame {
            TrayPanel {
                open: "Syncthing"
                menuState: "empty"
            }
        }
    }
}
