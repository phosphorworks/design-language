// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// Persistent privacy redaction settings for Afterglow in Facet. Every Privacy setting lives on
// this page so the in-window Redaction bar stays compact and focused on temporary rules.
Story {
    Variant {
        name: "Default: Block style, Mask character disabled, built-in rules on and saved custom patterns"

        FacetSettings {
            page: "terminal-privacy"
            whole: true
        }
    }

    Variant {
        name: "Blur style: Blur preview active and Mask character disabled"

        FacetSettings {
            page: "terminal-privacy"
            variant: "blur"
            whole: true
        }
    }

    Variant {
        name: "Mask style: Mask character enabled with a custom character, and a change to apply"

        FacetSettings {
            page: "terminal-privacy"
            variant: "mask"
            dirty: true
            whole: true
        }
    }

    Variant {
        name: "Invalid regular expression: danger border, Add button disabled and inline error message"

        FacetSettings {
            page: "terminal-privacy"
            variant: "invalid"
            whole: true
        }
    }

    Variant {
        name: "Privacy configuration keys and limits"
        surface: true

        Spec {
            width: 960
            columns: [
                {
                    "title": "Key",
                    "width": 190,
                    "mono": true
                },
                {
                    "title": "Default",
                    "width": 170,
                    "mono": true
                },
                {
                    "title": "Choices or limit",
                    "width": 220
                },
                {
                    "title": "Facet control",
                    "width": 380
                }
            ]
            rows: [["Privacy.enabled", "false", "Boolean, window scope", "Switch for starting new windows with redaction active."], ["Privacy.mode", "\"block\"", "block, blur, mask", "Segmented control with a live terminal preview above the rows."], ["Privacy.maskChar", "\"•\"", "One visible character", "Compact mono field, enabled only while Style is Mask."], ["Privacy.presets", "All 5 presets", "username, home, email, ip, tokens", "Five switches inside the Built-in rules section."], ["Privacy.patterns", "[]", "Up to 256 PCRE2 patterns", "Editable mono list with count chip, Add row and inline error message. Add disables at 256 patterns."], ["Privacy.redactTitles", "true", "Boolean, window scope", "Switch for window titles, tab labels, split titles and popups."], ["Privacy.redactChrome", "true", "Boolean, window scope", "Switch for script dock cells while redaction is active."]]
        }
    }
}
