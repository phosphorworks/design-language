// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Find, replace and workspace search in Limn. Inline controls toggle case, whole word
// and regular expressions, and the search sidebar groups matches across project files.
Story {
    Variant {
        name: "Inline find bar with case, whole-word and regex toggles and highlighted code matches"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            sidebarVisible: false
            showFind: true
            showReplace: false
            findCase: true
            findWord: false
            findRegex: false
            lines: LimnSamples.cppLinesFind
            positionText: "Ln 17, Col 15"
        }
    }

    Variant {
        name: "Expanded inline find and replace bar with current match focus and All button"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            sidebarVisible: false
            showFind: true
            showReplace: true
            findCase: true
            findWord: true
            findRegex: false
            lines: LimnSamples.cppLinesFind
            positionText: "Ln 17, Col 15"
        }
    }

    Variant {
        name: "Multi-file workspace search sidebar grouped by file with inline match highlights"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            sidebarVisible: true
            sidebarKind: "search"
            lines: LimnSamples.cppLinesFind
            positionText: "Ln 17, Col 15"
        }
    }
}
