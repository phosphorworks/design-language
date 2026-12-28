// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Limn code editor window. It combines the project file tree, open file tabs,
// breadcrumbs, syntax-highlighted code with Git gutter markers, a minimap and a status bar.
Story {
    Variant {
        name: "Full editor window with project file tree, modified tab dot, breadcrumbs, Git gutter and status bar"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            showMinimap: true
            errorCount: 1
            warningCount: 2
        }
    }

    Variant {
        name: "Code symbol outline sidebar with a clean code canvas and no minimap"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            sidebarKind: "symbols"
            showMinimap: false
        }
    }

    Variant {
        name: "Single-file editing with the sidebar hidden and full horizontal width for code"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            sidebarVisible: false
            showMinimap: true
        }
    }
}
