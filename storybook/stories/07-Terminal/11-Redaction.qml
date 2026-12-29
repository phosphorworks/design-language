// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The slim in-window Redaction bar of Afterglow. It holds a live window toggle, temporary PCRE2
// patterns with validation and a rule count summary. A button opens Privacy settings in Facet.
Story {
    id: story

    // Sample terminal lines with redacted spans matching presets, saved patterns and temporary rules.
    readonly property var redactedLines: [[["rose", "❯ "], ["text", "ssh "], ["text", "alex", undefined, "redacted"], ["text", "@"], ["text", "10.0.4.12", undefined, "redacted"]], [["muted", "Connected to "], ["cyan", "staging.internal", undefined, "redacted"], ["muted", " (ticket "], ["text", "PROJ-4821", undefined, "redacted"], ["muted", ")"]], [], [["rose", "❯ "], ["text", "env | grep TOKEN"]], [["muted", "API_TOKEN="], ["text", "sk-demo-9482a7c1", undefined, "redacted"]], [["muted", "OWNER_EMAIL="], ["text", "alex@example.org", undefined, "redacted"]], [], [["rose", "❯ "]]]

    Variant {
        name: "Active in window: live toggle on, rule summary, temporary pattern chips and Settings shortcut"

        TerminalWindow {
            implicitWidth: 780
            implicitHeight: 420
            focused: true
            redactionActive: true
            redactionBar: true
            redactionPresetCount: 5
            redactionSavedCount: 3
            redactionTemporaryPatterns: ["PROJ-\\d{4}", "staging\\.internal"]
            lines: story.redactedLines
        }
    }

    Variant {
        name: "Bar hidden while active: compact Redaction chip stays visible in the tab row"

        TerminalWindow {
            implicitWidth: 780
            implicitHeight: 360
            focused: true
            redactionActive: true
            redactionBar: false
            lines: story.redactedLines
        }
    }

    Variant {
        name: "Bar inactive: single-row layout with live toggle off and no temporary chips"

        TerminalRedactionBar {
            implicitWidth: 760
            active: false
            presetCount: 5
            savedCount: 3
            temporaryPatterns: []
        }
    }

    Variant {
        name: "Invalid temporary regular expression: danger border, Add disabled and inline error"

        TerminalRedactionBar {
            implicitWidth: 760
            active: true
            presetCount: 5
            savedCount: 3
            temporaryPatterns: ["PROJ-\\d{4}"]
            draft: "(?P<secret>[0-9"
            errorText: "Invalid regular expression at character 15: missing closing bracket. Fix the pattern to add it."
        }
    }

    Variant {
        name: "Compact width: rule summary shortens to total rule count without clipping"

        TerminalRedactionBar {
            implicitWidth: 580
            active: true
            presetCount: 5
            savedCount: 3
            temporaryPatterns: ["PROJ-\\d{4}"]
        }
    }

    Variant {
        name: "Surface split: in-window Redaction bar and persistent Facet Privacy settings"
        surface: true

        Spec {
            width: 820
            columns: [
                {
                    "title": "Surface",
                    "width": 170
                },
                {
                    "title": "Lifetime",
                    "width": 150
                },
                {
                    "title": "Controls",
                    "width": 500
                }
            ]
            rows: [["Redaction bar", "Current window", "Live on and off toggle, quick temporary PCRE2 input, removable chips, Clear all, rule count summary and Settings shortcut."], ["Facet Privacy", "Persistent config", "Privacy.enabled startup default, Block or Blur or Mask style, maskChar, five built-in presets, up to 256 saved patterns, titles and script docks."]]
        }
    }
}
