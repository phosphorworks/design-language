// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Diagnostics and bottom tool drawer in Limn. Error, warning and info marks appear
// in the gutter, underline tokens with squiggles, show hover quick fixes and open below.
Story {
    Variant {
        name: "Inline diagnostic gutter icons, squiggle underlines, hover quick-fix card and Problems drawer"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 720
            lines: LimnSamples.cppLinesDiagnostics
            showDiagnosticHover: true
            showBottomDrawer: true
            bottomDrawerTab: "problems"
            errorCount: 1
            warningCount: 1
            positionText: "Ln 16, Col 22"
        }
    }

    Variant {
        name: "Bottom drawer showing the Output tab with compiler diagnostics"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            lines: LimnSamples.cppLinesDiagnostics
            showBottomDrawer: true
            bottomDrawerTab: "output"
            errorCount: 1
            warningCount: 1
            positionText: "Ln 16, Col 22"
        }
    }

    Variant {
        name: "Bottom drawer showing the integrated Terminal tab"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            lines: LimnSamples.cppLines
            showBottomDrawer: true
            bottomDrawerTab: "terminal"
        }
    }
}
