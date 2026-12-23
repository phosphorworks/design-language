// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// Shell appearance workspace for style, palettes, the dock and presets. Wallpaper browsing lives in the
// Wallpaper stories. The shell has this window until the settings app exists.
Story {
    Variant {
        name: "The place of these settings is not final"

        InlineMessage {
            width: 900
            text: "The shell has this window only until the settings app exists. Then the Style page of the settings app replaces it. See the story Shell in Settings."
        }
    }

    Variant {
        name: "Style page: color mode, accent swatches, surface material, density and motion"

        AppearanceWorkspacePanel {
            page: "style"
        }
    }

    Variant {
        name: "Style page with unsaved draft changes: Revert and Apply footer bar"

        AppearanceWorkspacePanel {
            page: "style"
            material: "solid"
            density: "compact"
            motionMode: "reduced"
            accent: "purple"
            dirty: true
        }
    }

    Variant {
        name: "Palettes page: filter chips, search field and palette library"

        AppearanceWorkspacePanel {
            page: "palettes"
        }
    }

    Variant {
        name: "Palettes page with a search query and no matches"

        AppearanceWorkspacePanel {
            page: "palettes"
            paletteQuery: "solar"
        }
    }

    Variant {
        name: "Dock and apps page: the dock, and the apps in the bar and in the dock"

        AppearanceWorkspacePanel {
            page: "dock"
        }
    }

    Variant {
        name: "Dock and apps page with the dock off: its other rows have no effect"

        AppearanceWorkspacePanel {
            page: "dock"
            dock: false
        }
    }

    Variant {
        name: "Presets page: complete shell look presets with mini desktop previews"

        AppearanceWorkspacePanel {
            page: "presets"
        }
    }

    Variant {
        name: "Compact width collapses the sidebar to icons"

        AppearanceWorkspacePanel {
            width: 680
            page: "palettes"
        }
    }
}
