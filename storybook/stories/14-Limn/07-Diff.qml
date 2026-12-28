// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Source control and Git diff views in Limn. Side-by-side and unified views use semantic
// tints for added and removed lines alongside the staged and unstaged changes sidebar.
Story {
    Variant {
        name: "Side-by-side Git diff with added and removed line tints, hunk actions and source control sidebar"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "diffSide"
            sidebarVisible: true
            sidebarKind: "git"
            filePath: "src/renderer.cpp"
            positionText: "Hunk 1 of 1"
        }
    }

    Variant {
        name: "Unified Git diff with old and new line numbers and source control sidebar"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "diffUnified"
            sidebarVisible: true
            sidebarKind: "git"
            filePath: "src/renderer.cpp"
            positionText: "Hunk 1 of 1"
        }
    }
}
