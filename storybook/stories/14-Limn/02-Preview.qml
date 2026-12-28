// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Limn Markdown and Mermaid render view. It shows side-by-side editing beside live rendered
// diagrams, full render view mode with a document outline and a narrow single-pane viewport.
Story {
    Variant {
        name: "Side-by-side Markdown and Mermaid source beside live rendered diagram preview"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 720
            mode: "previewSplit"
            sidebarVisible: false
            tabs: LimnSamples.previewTabs
            filePath: "docs/architecture.md"
            positionText: "Ln 15, Col 24"
            language: "Markdown"
        }
    }

    Variant {
        name: "Full render view mode for Markdown and Mermaid with document outline sidebar"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 720
            mode: "reader"
            sidebarVisible: true
            sidebarKind: "outline"
            tabBarVisible: false
            filePath: "docs/architecture.md"
            positionText: "Section 2 of 4"
            language: "Markdown"
        }
    }

    Variant {
        name: "Narrow window with the sidebar hidden and a single-pane Markdown and Mermaid render view"

        LimnWindow {
            implicitWidth: 520
            implicitHeight: 720
            mode: "reader"
            sidebarVisible: false
            tabBarVisible: false
            compactWindow: true
            filePath: "docs/architecture.md"
            positionText: "4 min read"
            language: "Markdown"
        }
    }
}
