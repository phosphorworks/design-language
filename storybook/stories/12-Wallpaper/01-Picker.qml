// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell
import Phosphor.Storybook.Wallpaper

// The wallpaper picker, a panel of the shell body. Each variant is one state of the panel. The
// Desktop story of this group shows the panel on a screen, where the desktop is the preview.
Story {
    Variant {
        name: "The ribbon: the picture of the screen is open, and it has the check"

        PanelFrame {
            WallpaperPanel {}
        }
    }

    Variant {
        name: "A preview that the user did not apply. The screens show it, and Escape reverts it"

        PanelFrame {
            WallpaperPanel {
                current: WallpaperSamples.path(41)
                preview: WallpaperSamples.path(41)
            }
        }
    }

    Variant {
        name: "A preview while matugen runs: the picture shows, and the colors are not there yet"

        PanelFrame {
            WallpaperPanel {
                current: WallpaperSamples.path(41)
                preview: WallpaperSamples.path(41)
                retint: "waiting"
            }
        }
    }

    Variant {
        name: "matugen gave no colors. The user can apply the picture"

        PanelFrame {
            WallpaperPanel {
                current: WallpaperSamples.path(41)
                preview: WallpaperSamples.path(41)
                retint: "failed"
                retintError: "matugen is not installed. Install it to get colors from the picture."
            }
        }
    }

    Variant {
        name: "The library: 240 pictures, the fourth is current"

        PanelFrame {
            WallpaperPanel {
                view: "library"
                current: WallpaperSamples.path(3)
                preview: WallpaperSamples.path(3)
            }
        }
    }

    Variant {
        name: "The keyboard: the focus ring is on the current picture"

        PanelFrame {
            WallpaperPanel {
                view: "library"
                current: WallpaperSamples.path(7)
                preview: WallpaperSamples.path(7)
                keys: true
            }
        }
    }

    Variant {
        name: "One screen gets the picture. A video has the play mark"

        PanelFrame {
            WallpaperPanel {
                screen: "HDMI-A-1"
                assignments: ({
                        "DP-1": {
                            "path": WallpaperSamples.path(12),
                            "fit": "fill"
                        },
                        "HDMI-A-1": {
                            "path": WallpaperSamples.path(3),
                            "fit": "fit"
                        }
                    })
                current: WallpaperSamples.path(124)
                preview: WallpaperSamples.path(124)
            }
        }
    }

    Variant {
        name: "The thumbnails load"

        PanelFrame {
            WallpaperPanel {
                view: "library"
                ready: 7
            }
        }
    }

    Variant {
        name: "A search"

        PanelFrame {
            WallpaperPanel {
                query: "coast"
                current: WallpaperSamples.path(9)
                preview: WallpaperSamples.path(9)
            }
        }
    }

    Variant {
        name: "A search with no match"

        PanelFrame {
            WallpaperPanel {
                query: "zebra"
            }
        }
    }

    Variant {
        name: "A folder with no picture"

        PanelFrame {
            WallpaperPanel {
                view: "library"
                source: "Phone"
            }
        }
    }

    Variant {
        name: "No folder yet"

        PanelFrame {
            WallpaperPanel {
                candidates: []
                assignments: ({})
            }
        }
    }

    Variant {
        name: "Colors from the picture is off: the picker shows no colors"

        PanelFrame {
            WallpaperPanel {
                colors: false
            }
        }
    }

    Variant {
        name: "The options"

        PanelFrame {
            WallpaperPanel {
                page: "options"
                change: "grow"
            }
        }
    }

    Variant {
        name: "A small screen: the ribbon"

        PanelFrame {
            WallpaperPanel {
                width: 400
                current: WallpaperSamples.path(9)
                preview: WallpaperSamples.path(9)
            }
        }
    }

    Variant {
        name: "A small screen: the library"

        PanelFrame {
            WallpaperPanel {
                width: 400
                view: "library"
            }
        }
    }

    Variant {
        name: "A small screen: the options"

        PanelFrame {
            WallpaperPanel {
                width: 400
                page: "options"
            }
        }
    }

    Variant {
        name: "One screen: the picker has no screens to select"

        PanelFrame {
            WallpaperPanel {
                screens: [WallpaperSamples.screens[0]]
            }
        }
    }
}
