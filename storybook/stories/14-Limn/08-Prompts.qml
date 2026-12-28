// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Inline notices, close-scope confirmation dialogs and status popovers in Limn.
// DialogCard distinguishes closing one pane from closing a multi-pane tab.
Story {
    Variant {
        name: "External change reload banner above the editor when a file changes on disk"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 640
            sidebarVisible: false
            bannerKind: "warning"
            bannerText: "renderer.cpp changed on disk outside Limn."
            bannerAction: "Reload file"
        }
    }

    Variant {
        name: "Binary file notice in place of text with hex view action"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 540
            sidebarVisible: false
            binaryNotice: true
            breadcrumbs: ["build", "glyph_atlas.bin"]
            filePath: "build/glyph_atlas.bin"
            language: "Binary"
            positionText: "2.4 MiB"
        }
    }

    Variant {
        name: "Unsaved changes DialogCard scoped to closing a single pane while sibling panes stay open"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 580
            mode: "splitGrid"
            showPaneHeaders: true
            sidebarVisible: false
            overlay: "unsavedPane"
        }
    }

    Variant {
        name: "Unsaved changes DialogCard scoped to closing an entire 3-pane tab"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 600
            mode: "splitGrid"
            showPaneHeaders: true
            sidebarVisible: false
            overlay: "unsavedTab"
        }
    }

    Variant {
        name: "Encoding and line-ending picker popover anchored above the status bar"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 600
            sidebarVisible: false
            overlay: "encodingPicker"
        }
    }
}
