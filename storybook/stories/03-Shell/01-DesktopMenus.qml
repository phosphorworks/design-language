// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The menus of the desktop, of its icons and of an app in the launcher. DesktopSamples has the
// entries of each menu and the rule for each entry. All menus are the ContextMenu of the design.
Story {
    id: story

    component Desk: DesktopIcons {
        width: 552
        height: 474
        radius: Metrics.radiusSurface
        entries: []
        openMenu: "desktop"
    }

    // An icon with its menu beside it.
    component IconDesk: DesktopIcons {
        width: 480
        height: 474
        radius: Metrics.radiusSurface
        selected: entries.map(entry => entry.name)
        openMenu: "icon"
        menuAt: Qt.point(inset + 112, inset)
    }

    // The launcher with the menu of the current app. The menu opens at the pointer.
    component LauncherDesk: Item {
        id: desk

        property alias query: launcher.query
        property alias index: launcher.index
        property bool pinned: false
        property bool onDesktop: false

        width: launcher.width
        height: launcher.implicitHeight

        PanelFrame {
            LauncherPanel {
                id: launcher
            }
        }

        ContextMenu {
            anchors.fill: parent
            shown: true
            dismissOnOutsideClick: false
            accessibleName: "App"
            // A fixed value. The height of the launcher is not known yet when the menu measures itself.
            boundsHeight: 330
            anchorX: 150
            anchorY: Metrics.space8 + Metrics.fieldHeight + 2 * Metrics.gap + Metrics.controlHeight + Metrics.listRowHeight * (launcher.index + 0.7)
            items: DesktopSamples.launcher(desk.pinned, desk.onDesktop)
        }
    }

    Variant {
        name: "The menu of the desktop"

        Desk {}
    }

    Variant {
        name: "New. The last group is the content of the Templates folder."

        Desk {
            openSubmenu: "new"
        }
    }

    Variant {
        name: "View"

        Desk {
            openSubmenu: "view"
        }
    }

    Variant {
        name: "View, when the desktop folder is the home folder. The desktop shows no icons."

        Desk {
            openSubmenu: "view"
            settings: Object.assign({}, DesktopSamples.settings, {
                "available": false
            })
        }
    }

    Variant {
        name: "Sort by"

        Desk {
            openSubmenu: "sort"
        }
    }

    Variant {
        name: "A text file, with its apps"

        IconDesk {
            width: 648
            height: 560
            entries: [DesktopSamples.entries[1]]
            openSubmenu: "openWith"
        }
    }

    Variant {
        name: "A picture can be the wallpaper"

        IconDesk {
            height: 560
            entries: [DesktopSamples.entries[2]]
        }
    }

    Variant {
        name: "A folder"

        IconDesk {
            height: 560
            entries: [DesktopSamples.entries[0]]
        }
    }

    Variant {
        name: "Three icons"

        IconDesk {
            height: 560
            entries: DesktopSamples.entries.slice(0, 3)
        }
    }

    Variant {
        name: "A file and an app"

        IconDesk {
            height: 260
            entries: [DesktopSamples.entries[1], DesktopSamples.entries[3]]
        }
    }

    Variant {
        name: "An app"

        IconDesk {
            height: 400
            entries: [DesktopSamples.entries[3]]
        }
    }

    Variant {
        name: "An app that the user did not allow. It cannot start."

        IconDesk {
            height: 400
            entries: [
                {
                    "name": "New game",
                    "kind": "app",
                    "app": "music",
                    "blocked": true
                }
            ]
        }
    }

    Variant {
        name: "The trash"

        IconDesk {
            height: 200
            entries: [DesktopSamples.entries[5]]
        }
    }

    Variant {
        name: "The launcher: an app that is not pinned and not on the desktop"

        LauncherDesk {
            query: "m"
            index: 0
        }
    }

    Variant {
        name: "The launcher: a pinned app that is on the desktop"

        LauncherDesk {
            index: 1
            pinned: true
            onDesktop: true
        }
    }
}
