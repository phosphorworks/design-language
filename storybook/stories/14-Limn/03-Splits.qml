// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Multi-pane splits and tab interactions in Limn. Panes show optional compact headers and
// maximize without losing the split tree. Drag overlays preview directional splits, tab promotion
// and compact flush top-edge tabs.
Story {
    Variant {
        name: "Three-pane grid split with compact pane headers showing split, maximize, promote, detach and close controls"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "splitGrid"
            activePane: 2
            showPaneHeaders: true
            sidebarVisible: true
            tabs: [
                {
                    "text": "renderer.cpp",
                    "chip": "3 panes",
                    "chipTone": "accent",
                    "status": "blocked"
                },
                {
                    "text": "architecture.md"
                },
                {
                    "text": "CMakeLists.txt"
                }
            ]
            filePath: "qml/Theme.qml"
            positionText: "Ln 7, Col 22"
            language: "QML"
        }
    }

    Variant {
        name: "Hidden pane headers with per-pane tab strips, pinned locks and dimmed inactive pane"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "splitH"
            activePane: 0
            showPaneHeaders: false
            sidebarVisible: false
        }
    }

    Variant {
        name: "Maximized single pane keeping the 3-pane split tree intact with a restore button"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "splitMaximized"
            sidebarVisible: false
            tabs: [
                {
                    "text": "renderer.cpp",
                    "chip": "3 panes",
                    "chipTone": "accent",
                    "status": "blocked"
                },
                {
                    "text": "architecture.md"
                }
            ]
        }
    }

    Variant {
        name: "Tab-to-pane directional drop target preview when dragging a file onto the right edge"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "splitH"
            activePane: 0
            showPaneHeaders: true
            sidebarVisible: false
            dropZone: "right"
        }
    }

    Variant {
        name: "Pane-to-tab-strip promotion highlight and cross-window detach affordance"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "splitH"
            activePane: 0
            showPaneHeaders: true
            promoteDrop: true
            sidebarVisible: false
        }
    }

    Variant {
        name: "Flush top-edge Fitts-friendly tab strip for compact window chrome"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 640
            mode: "editor"
            flushTabs: true
            sidebarVisible: false
            showMinimap: true
        }
    }
}
