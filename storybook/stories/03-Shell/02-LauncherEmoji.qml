// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// The emoji provider of the launcher. Typing a colon prefix or picking the Emoji filter opens a
// grid with categories, recent items, skin tones and a detail footer. In the general list, emoji
// appear inline beside apps and windows.
Story {
    Variant {
        name: "Browse mode: recent row, category strip, grid and detail footer"

        PanelFrame {
            LauncherEmojiPanel {
                provider: "emoji"
                category: "recent"
                current: 7
            }
        }
    }

    Variant {
        name: "Tone-capable emoji: six skin tones appear in the footer"

        PanelFrame {
            LauncherEmojiPanel {
                provider: "emoji"
                category: "people"
                current: 1
                tone: 3
            }
        }
    }

    Variant {
        name: "Fuzzy search with a colon prefix: categories hide while typing"

        PanelFrame {
            LauncherEmojiPanel {
                provider: "all"
                query: ":fire"
                current: 0
            }
        }
    }

    Variant {
        name: "Inline results in the general launcher beside apps"

        PanelFrame {
            LauncherEmojiPanel {
                provider: "all"
                query: "fire"
                current: 1
            }
        }
    }

    Variant {
        name: "Copied state: a success chip confirms the clipboard write"

        PanelFrame {
            LauncherEmojiPanel {
                provider: "all"
                query: ":heart"
                current: 1
                copied: true
            }
        }
    }

    Variant {
        name: "No match"

        PanelFrame {
            LauncherEmojiPanel {
                provider: "all"
                query: ":qwerty"
            }
        }
    }
}
