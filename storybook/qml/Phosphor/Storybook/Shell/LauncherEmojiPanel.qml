// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The emoji provider of the launcher. In the general launcher, emoji appear as ranked rows beside
// apps and windows. A colon prefix or the Emoji filter opens a grid with categories, recent items,
// skin tones and a detail footer.
Item {
    id: root

    // "all" shows mixed launcher rows. "emoji" opens the grid, categories and detail footer.
    property string provider: "emoji"
    property alias query: field.text
    property string category: "recent"
    property int current: 0
    property int tone: 0
    property bool copied: false
    property bool showToast: false

    signal picked(string glyph, string name)

    readonly property bool _colonQuery: query.trim().startsWith(":")
    readonly property bool _emojiMode: provider === "emoji" || _colonQuery
    readonly property string _searchTerm: {
        const trimmed = query.trim().toLowerCase();
        return trimmed.startsWith(":") ? trimmed.slice(1).trim() : trimmed;
    }
    readonly property bool _searching: _searchTerm !== ""
    readonly property real _innerWidth: width - 2 * Metrics.pad
    readonly property int _columns: 8
    readonly property real _cellWidth: Math.floor(_innerWidth / _columns)
    readonly property real _cellHeight: Metrics.listRowHeight
    readonly property list<string> _toneModifiers: ["", "\uD83C\uDFFB", "\uD83C\uDFFC", "\uD83C\uDFFD", "\uD83C\uDFFE", "\uD83C\uDFFF"]
    readonly property list<string> _toneNames: ["Default tone", "Light tone", "Medium-light tone", "Medium tone", "Medium-dark tone", "Dark tone"]

    readonly property var _providers: [
        {
            "id": "all",
            "text": "All"
        },
        {
            "id": "apps",
            "text": "Apps"
        },
        {
            "id": "windows",
            "text": "Windows"
        },
        {
            "id": "clipboard",
            "text": "Clipboard"
        },
        {
            "id": "emoji",
            "text": "Emoji"
        }
    ]

    readonly property var _categories: [
        {
            "id": "recent",
            "glyph": "🕒",
            "name": "Recent"
        },
        {
            "id": "smileys",
            "glyph": "😊",
            "name": "Smileys"
        },
        {
            "id": "people",
            "glyph": "👋",
            "name": "People"
        },
        {
            "id": "nature",
            "glyph": "🌿",
            "name": "Nature"
        },
        {
            "id": "food",
            "glyph": "🍕",
            "name": "Food"
        },
        {
            "id": "travel",
            "glyph": "🚀",
            "name": "Travel"
        },
        {
            "id": "activities",
            "glyph": "⚽",
            "name": "Activities"
        },
        {
            "id": "objects",
            "glyph": "💡",
            "name": "Objects"
        },
        {
            "id": "symbols",
            "glyph": "✨",
            "name": "Symbols"
        }
    ]

    readonly property var _catalog: [
        // Smileys
        {
            "glyph": "😊",
            "name": "Smiling face with smiling eyes",
            "code": ":blush:",
            "keywords": "smile · happy · warm",
            "category": "smileys",
            "recent": true,
            "tones": false
        },
        {
            "glyph": "😂",
            "name": "Face with tears of joy",
            "code": ":joy:",
            "keywords": "laugh · funny · tears",
            "category": "smileys",
            "recent": true,
            "tones": false
        },
        {
            "glyph": "🥰",
            "name": "Smiling face with hearts",
            "code": ":smiling_face_with_3_hearts:",
            "keywords": "love · adore · heart",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😎",
            "name": "Smiling face with sunglasses",
            "code": ":sunglasses:",
            "keywords": "cool · sun · bright",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "🤔",
            "name": "Thinking face",
            "code": ":thinking:",
            "keywords": "hmm · ponder · wonder",
            "category": "smileys",
            "recent": true,
            "tones": false
        },
        {
            "glyph": "😅",
            "name": "Grinning face with sweat",
            "code": ":sweat_smile:",
            "keywords": "relief · nervous · laugh",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "🥳",
            "name": "Partying face",
            "code": ":partying_face:",
            "keywords": "celebrate · party · hat",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😴",
            "name": "Sleeping face",
            "code": ":sleeping:",
            "keywords": "sleep · tired · zzz",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "🤩",
            "name": "Star-struck",
            "code": ":star_struck:",
            "keywords": "eyes · starry · amazed",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😌",
            "name": "Relieved face",
            "code": ":relieved:",
            "keywords": "calm · peaceful · exhale",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "🫠",
            "name": "Melting face",
            "code": ":melting_face:",
            "keywords": "heat · dissolve · awkward",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😮",
            "name": "Face with open mouth",
            "code": ":open_mouth:",
            "keywords": "surprise · wow · gasp",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😭",
            "name": "Loudly crying face",
            "code": ":sob:",
            "keywords": "cry · sad · tears",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😤",
            "name": "Face with steam from nose",
            "code": ":triumph:",
            "keywords": "focus · determined · huff",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😉",
            "name": "Winking face",
            "code": ":wink:",
            "keywords": "wink · playful · smile",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "😍",
            "name": "Smiling face with heart-eyes",
            "code": ":heart_eyes:",
            "keywords": "love · heart · adore",
            "category": "smileys",
            "tones": false
        },
        {
            "glyph": "🫶",
            "name": "Heart hands",
            "code": ":heart_hands:",
            "keywords": "love · heart · care",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "❤️",
            "name": "Red heart",
            "code": ":heart:",
            "keywords": "love · affection · red",
            "category": "symbols",
            "recent": true,
            "tones": false
        },
        // People
        {
            "glyph": "👋",
            "name": "Waving hand",
            "code": ":wave:",
            "keywords": "hello · goodbye · hand",
            "category": "people",
            "recent": true,
            "tones": true
        },
        {
            "glyph": "👍",
            "name": "Thumbs up",
            "code": ":thumbsup:",
            "keywords": "approve · yes · ok",
            "category": "people",
            "recent": true,
            "tones": true
        },
        {
            "glyph": "👏",
            "name": "Clapping hands",
            "code": ":clap:",
            "keywords": "applause · bravo · cheer",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🙏",
            "name": "Folded hands",
            "code": ":pray:",
            "keywords": "thanks · please · gratitude",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "👌",
            "name": "OK hand",
            "code": ":ok_hand:",
            "keywords": "fine · agree · gesture",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🤞",
            "name": "Crossed fingers",
            "code": ":crossed_fingers:",
            "keywords": "luck · hope · wish",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🙌",
            "name": "Raising hands",
            "code": ":raised_hands:",
            "keywords": "celebrate · hooray · win",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "💪",
            "name": "Flexed biceps",
            "code": ":muscle:",
            "keywords": "strong · power · effort",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🤙",
            "name": "Call me hand",
            "code": ":call_me_hand:",
            "keywords": "hang loose · phone · chill",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "✋",
            "name": "Raised hand",
            "code": ":raised_hand:",
            "keywords": "stop · palm · high five",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "👉",
            "name": "Backhand index pointing right",
            "code": ":point_right:",
            "keywords": "point · next · direction",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🤟",
            "name": "Love-you gesture",
            "code": ":love_you_gesture:",
            "keywords": "hand · sign · affection",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "👎",
            "name": "Thumbs down",
            "code": ":thumbsdown:",
            "keywords": "no · reject · dislike",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🤚",
            "name": "Raised back of hand",
            "code": ":raised_back_of_hand:",
            "keywords": "hand · pause · backhand",
            "category": "people",
            "tones": true
        },
        {
            "glyph": "🤜",
            "name": "Right-facing fist",
            "code": ":fist_left:",
            "keywords": "bump · fist · greet",
            "category": "people",
            "tones": true
        },
        // Nature & fire matches
        {
            "glyph": "🔥",
            "name": "Fire",
            "code": ":fire:",
            "keywords": "flame · hot · burn",
            "category": "nature",
            "recent": true,
            "tones": false
        },
        {
            "glyph": "🌿",
            "name": "Herb",
            "code": ":herb:",
            "keywords": "leaf · plant · green",
            "category": "nature",
            "tones": false
        },
        {
            "glyph": "🌙",
            "name": "Crescent moon",
            "code": ":crescent_moon:",
            "keywords": "night · sky · dark",
            "category": "nature",
            "tones": false
        },
        {
            "glyph": "🌊",
            "name": "Water wave",
            "code": ":ocean:",
            "keywords": "sea · surf · tide",
            "category": "nature",
            "tones": false
        },
        {
            "glyph": "🌋",
            "name": "Volcano",
            "code": ":volcano:",
            "keywords": "fire · lava · eruption",
            "category": "nature",
            "tones": false
        },
        {
            "glyph": "⚡",
            "name": "High voltage",
            "code": ":zap:",
            "keywords": "lightning · fast · electric",
            "category": "nature",
            "tones": false
        },
        {
            "glyph": "🌈",
            "name": "Rainbow",
            "code": ":rainbow:",
            "keywords": "color · sky · spectrum",
            "category": "nature",
            "tones": false
        },
        {
            "glyph": "🌸",
            "name": "Cherry blossom",
            "code": ":cherry_blossom:",
            "keywords": "flower · spring · pink",
            "category": "nature",
            "tones": false
        },
        // Food
        {
            "glyph": "🍕",
            "name": "Pizza",
            "code": ":pizza:",
            "keywords": "slice · cheese · dinner",
            "category": "food",
            "tones": false
        },
        {
            "glyph": "☕",
            "name": "Hot beverage",
            "code": ":coffee:",
            "keywords": "coffee · tea · mug",
            "category": "food",
            "tones": false
        },
        {
            "glyph": "🍜",
            "name": "Steaming bowl",
            "code": ":ramen:",
            "keywords": "noodles · soup · hot",
            "category": "food",
            "tones": false
        },
        // Travel & fire-related
        {
            "glyph": "🚀",
            "name": "Rocket",
            "code": ":rocket:",
            "keywords": "launch · space · ship",
            "category": "travel",
            "recent": true,
            "tones": false
        },
        {
            "glyph": "🚒",
            "name": "Fire engine",
            "code": ":fire_engine:",
            "keywords": "fire · truck · rescue",
            "category": "travel",
            "tones": false
        },
        {
            "glyph": "🏕️",
            "name": "Camping",
            "code": ":camping:",
            "keywords": "campfire · fire · tent",
            "category": "travel",
            "tones": false
        },
        // Activities & fire-related
        {
            "glyph": "🎆",
            "name": "Fireworks",
            "code": ":fireworks:",
            "keywords": "fire · celebration · spark",
            "category": "activities",
            "tones": false
        },
        {
            "glyph": "🎇",
            "name": "Sparkler",
            "code": ":sparkler:",
            "keywords": "fire · firework · light",
            "category": "activities",
            "tones": false
        },
        {
            "glyph": "🧨",
            "name": "Firecracker",
            "code": ":firecracker:",
            "keywords": "fire · explosive · spark",
            "category": "activities",
            "tones": false
        },
        {
            "glyph": "🎯",
            "name": "Bullseye",
            "code": ":dart:",
            "keywords": "target · goal · hit",
            "category": "activities",
            "tones": false
        },
        // Objects & fire-related
        {
            "glyph": "🧯",
            "name": "Fire extinguisher",
            "code": ":fire_extinguisher:",
            "keywords": "fire · safety · put out",
            "category": "objects",
            "tones": false
        },
        {
            "glyph": "🕯️",
            "name": "Candle",
            "code": ":candle:",
            "keywords": "fire · flame · wax",
            "category": "objects",
            "tones": false
        },
        {
            "glyph": "💡",
            "name": "Light bulb",
            "code": ":bulb:",
            "keywords": "idea · bright · lamp",
            "category": "objects",
            "tones": false
        },
        // Symbols & fire/heart-related
        {
            "glyph": "✨",
            "name": "Sparkles",
            "code": ":sparkles:",
            "keywords": "shine · star · clean",
            "category": "symbols",
            "tones": false
        },
        {
            "glyph": "❤️‍🔥",
            "name": "Heart on fire",
            "code": ":heart_on_fire:",
            "keywords": "fire · heart · passion",
            "category": "symbols",
            "tones": false
        },
        {
            "glyph": "💥",
            "name": "Collision",
            "code": ":boom:",
            "keywords": "fire · burst · bang",
            "category": "symbols",
            "tones": false
        },
        {
            "glyph": "💜",
            "name": "Purple heart",
            "code": ":purple_heart:",
            "keywords": "heart · love · purple",
            "category": "symbols",
            "tones": false
        },
        {
            "glyph": "💙",
            "name": "Blue heart",
            "code": ":blue_heart:",
            "keywords": "heart · love · blue",
            "category": "symbols",
            "tones": false
        },
        {
            "glyph": "💖",
            "name": "Sparkling heart",
            "code": ":sparkling_heart:",
            "keywords": "heart · shine · love",
            "category": "symbols",
            "tones": false
        },
        {
            "glyph": "🫀",
            "name": "Anatomical heart",
            "code": ":anatomical_heart:",
            "keywords": "heart · organ · pulse",
            "category": "symbols",
            "tones": false
        }
    ]

    readonly property var _apps: [
        {
            "icon": "globe",
            "name": "Firefox",
            "detail": "App"
        },
        {
            "icon": "terminal",
            "name": "Afterglow",
            "detail": "App"
        },
        {
            "icon": "folder",
            "name": "Files",
            "detail": "App"
        },
        {
            "icon": "tune",
            "name": "Facet",
            "detail": "App"
        }
    ]

    function _renderGlyph(entry: var, toneIndex: int): string {
        if (!entry)
            return "";
        if (!entry.tones || toneIndex <= 0 || toneIndex >= _toneModifiers.length)
            return entry.glyph;
        return entry.glyph + _toneModifiers[toneIndex];
    }

    function _scoreEmoji(entry: var, term: string): int {
        const name = entry.name.toLowerCase();
        const code = entry.code.toLowerCase();
        const kw = entry.keywords.toLowerCase();
        if (name === term || code === ":" + term + ":")
            return 100;
        if (name.startsWith(term) || code.startsWith(":" + term))
            return 80;
        if (name.includes(term) || code.includes(term))
            return 60;
        if (kw.includes(term))
            return 40;
        return 0;
    }

    readonly property var _recentItems: _catalog.filter(entry => entry.recent === true).slice(0, _columns)
    readonly property var _categoryItems: {
        if (category === "recent")
            return _catalog.filter(entry => entry.category === "smileys").slice(0, 16);
        return _catalog.filter(entry => entry.category === category).slice(0, 24);
    }
    readonly property var _searchItems: {
        if (!_searching)
            return [];
        const scored = [];
        for (const entry of _catalog) {
            const score = _scoreEmoji(entry, _searchTerm);
            if (score > 0)
                scored.push({
                    "entry": entry,
                    "score": score
                });
        }
        scored.sort((a, b) => b.score - a.score);
        return scored.map(item => item.entry).slice(0, 24);
    }

    // Flattened active list for emoji mode so keyboard selection and detail footer share one index.
    readonly property var _activeEmojiItems: {
        if (_searching)
            return _searchItems;
        if (category === "recent")
            return _recentItems.concat(_categoryItems);
        return _categoryItems;
    }
    readonly property var _selectedEmoji: _activeEmojiItems.length > 0 ? _activeEmojiItems[Math.max(0, Math.min(current, _activeEmojiItems.length - 1))] : null

    readonly property var _windows: [
        {
            "icon": "edit",
            "name": "Shell.qml",
            "detail": "Window"
        },
        {
            "icon": "globe",
            "name": "Phosphor design language",
            "detail": "Window"
        }
    ]

    readonly property var _clipboard: [
        {
            "icon": "copy",
            "name": "cmake --workflow --preset dev",
            "detail": "Text"
        },
        {
            "icon": "copy",
            "name": "https://phosphor.works",
            "detail": "Text"
        }
    ]

    // Rows when the launcher is not in emoji grid mode.
    readonly property var _mixedRows: {
        const term = _searchTerm;
        const rows = [];
        if (provider === "all" || provider === "apps") {
            for (const app of _apps) {
                if (term === "" || app.name.toLowerCase().includes(term))
                    rows.push({
                        "kind": "app",
                        "icon": app.icon,
                        "name": app.name,
                        "subtitle": "",
                        "detail": app.detail
                    });
            }
        }
        if (provider === "windows") {
            for (const win of _windows) {
                if (term === "" || win.name.toLowerCase().includes(term))
                    rows.push({
                        "kind": "window",
                        "icon": win.icon,
                        "name": win.name,
                        "subtitle": "",
                        "detail": win.detail
                    });
            }
        }
        if (provider === "clipboard") {
            for (const item of _clipboard) {
                if (term === "" || item.name.toLowerCase().includes(term))
                    rows.push({
                        "kind": "clipboard",
                        "icon": item.icon,
                        "name": item.name,
                        "subtitle": "",
                        "detail": item.detail
                    });
            }
        }
        if (provider === "all" && term !== "") {
            for (const emoji of _searchItems.slice(0, 4))
                rows.push({
                    "kind": "emoji",
                    "glyph": _renderGlyph(emoji, tone),
                    "name": emoji.name,
                    "subtitle": emoji.code,
                    "detail": "Emoji",
                    "entry": emoji
                });
        }
        return rows.slice(0, 6);
    }

    readonly property string _activeCategoryName: {
        const found = _categories.find(item => item.id === category);
        return found ? found.name : "";
    }

    function _moveCurrent(nextIndex: int) {
        if (nextIndex !== current) {
            current = nextIndex;
            copied = false;
        }
    }

    function _activateEmoji(entry: var) {
        if (!entry)
            return;
        copied = true;
        picked(_renderGlyph(entry, tone), entry.name);
    }

    function _activateCurrent() {
        if (_emojiMode) {
            _activateEmoji(_selectedEmoji);
            return;
        }
        if (current >= 0 && current < _mixedRows.length) {
            const row = _mixedRows[current];
            if (row.kind === "emoji")
                _activateEmoji(row.entry);
        }
    }

    readonly property real _innerRadius: Math.max(0, Metrics.radiusControl - Metrics.space2)

    width: 432
    height: implicitHeight
    implicitHeight: body.implicitHeight + Metrics.space8 + Metrics.pad

    Column {
        id: body

        x: Metrics.pad
        y: Metrics.space8
        width: root._innerWidth
        spacing: Metrics.gap

        SearchField {
            id: field

            width: parent.width
            placeholderText: root._emojiMode ? "Search emoji" : "Search"
            onTextEdited: {
                root.current = 0;
                root.copied = false;
            }
            Keys.onLeftPressed: event => {
                if (root._emojiMode && root._activeEmojiItems.length > 0) {
                    root._moveCurrent(Math.max(0, root.current - 1));
                    event.accepted = true;
                }
            }
            Keys.onRightPressed: event => {
                if (root._emojiMode && root._activeEmojiItems.length > 0) {
                    root._moveCurrent(Math.min(root._activeEmojiItems.length - 1, root.current + 1));
                    event.accepted = true;
                }
            }
            Keys.onDownPressed: event => {
                if (root._emojiMode && root._activeEmojiItems.length > 0) {
                    root._moveCurrent(Math.min(root._activeEmojiItems.length - 1, root.current + root._columns));
                    event.accepted = true;
                } else if (!root._emojiMode && root._mixedRows.length > 0) {
                    root._moveCurrent(Math.min(root._mixedRows.length - 1, root.current + 1));
                    event.accepted = true;
                }
            }
            Keys.onUpPressed: event => {
                if (root._emojiMode && root._activeEmojiItems.length > 0) {
                    root._moveCurrent(Math.max(0, root.current - root._columns));
                    event.accepted = true;
                } else if (!root._emojiMode && root._mixedRows.length > 0) {
                    root._moveCurrent(Math.max(0, root.current - 1));
                    event.accepted = true;
                }
            }
            Keys.onPressed: event => {
                if (event.key === Qt.Key_T && (event.modifiers & Qt.AltModifier) !== 0 && root._emojiMode && root._selectedEmoji && root._selectedEmoji.tones) {
                    root.tone = (root.tone + 1) % root._toneModifiers.length;
                    root.copied = false;
                    event.accepted = true;
                }
            }
            Keys.onReturnPressed: root._activateCurrent()
            Keys.onEnterPressed: root._activateCurrent()
        }

        // Provider filter strip, matching the provider registry of the launcher.
        Item {
            id: providerBar

            width: parent.width
            height: Metrics.controlHeight

            Rectangle {
                anchors.fill: parent
                radius: Metrics.radiusControl
                color: Theme.track
            }

            StretchIndicator {
                anchors.fill: parent
                inset: Metrics.space2
                radius: root._innerRadius
                target: providerRow.current
            }

            Row {
                id: providerRow

                property Item current: null

                x: Metrics.space2
                y: Metrics.space2
                width: parent.width - 2 * Metrics.space2
                height: parent.height - 2 * Metrics.space2

                Repeater {
                    model: root._providers

                    T.AbstractButton {
                        id: pill

                        required property var modelData
                        readonly property bool active: (root._emojiMode && modelData.id === "emoji") || (!root._emojiMode && modelData.id === root.provider)

                        width: providerRow.width / root._providers.length
                        height: providerRow.height
                        hoverEnabled: true
                        scale: down ? Metrics.pressScale : 1

                        Accessible.name: modelData.text
                        Accessible.selected: active

                        onActiveChanged: if (active)
                            providerRow.current = pill
                        Component.onCompleted: if (active)
                            providerRow.current = pill
                        onClicked: {
                            root.provider = modelData.id;
                            root.current = 0;
                            root.copied = false;
                            if (modelData.id !== "emoji" && root._colonQuery)
                                field.text = root._searchTerm;
                        }

                        Behavior on scale {
                            SnapSpring {
                                epsilon: 0.002
                            }
                        }

                        contentItem: Text {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: pill.modelData.text
                            color: pill.active ? Theme.ink : pill.hovered ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightStrong

                            Behavior on color {
                                Tint {}
                            }
                        }

                        background: Item {
                            FocusRing {
                                target: pill
                                around: Metrics.radiusInner
                            }
                        }
                    }
                }
            }
        }

        // Category strip in emoji browse mode. Hidden while typing a query so matches stay compact.
        Item {
            id: categoryBar

            visible: root._emojiMode && !root._searching
            width: parent.width
            height: visible ? Metrics.controlHeight + Metrics.space2 : 0

            StretchIndicator {
                anchors.fill: parent
                inset: Metrics.space2
                radius: root._innerRadius
                color: Theme.selected
                target: categoryRow.current
            }

            Row {
                id: categoryRow

                property Item current: null

                anchors.fill: parent

                Repeater {
                    model: root._categories

                    T.AbstractButton {
                        id: tab

                        required property var modelData
                        readonly property bool active: modelData.id === root.category

                        width: categoryRow.width / root._categories.length
                        height: categoryRow.height
                        hoverEnabled: true
                        scale: down ? Metrics.pressScaleSmall : 1

                        Accessible.name: modelData.name
                        Accessible.selected: active

                        onActiveChanged: if (active)
                            categoryRow.current = tab
                        Component.onCompleted: if (active)
                            categoryRow.current = tab
                        onClicked: {
                            root.category = modelData.id;
                            root.current = 0;
                            root.copied = false;
                        }

                        Behavior on scale {
                            SnapSpring {
                                epsilon: 0.002
                            }
                        }

                        contentItem: Text {
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: tab.modelData.glyph
                            renderType: Text.NativeRendering
                            opacity: tab.active ? 1 : tab.hovered ? 0.9 : 0.6
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textHeading

                            Behavior on opacity {
                                Fade {}
                            }
                        }

                        background: Rectangle {
                            anchors.fill: parent
                            anchors.margins: Metrics.space2
                            radius: root._innerRadius
                            color: tab.hovered && !tab.active ? Theme.hover : "transparent"

                            FocusRing {
                                target: tab
                                around: parent.radius
                            }
                        }
                    }
                }
            }
        }

        // Emoji grid body (browse or fuzzy search).
        Column {
            id: emojiBody

            visible: root._emojiMode
            width: parent.width
            spacing: Metrics.space4

            // Recent section shown above Smileys when the Recent tab is active.
            Text {
                visible: !root._searching && root.category === "recent" && root._recentItems.length > 0
                leftPadding: Metrics.space4
                height: visible ? Metrics.lineCaption + Metrics.space4 : 0
                verticalAlignment: Text.AlignBottom
                text: "Recent"
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }

            Grid {
                visible: !root._searching && root.category === "recent" && root._recentItems.length > 0
                width: parent.width
                columns: root._columns

                Repeater {
                    model: root._recentItems

                    EmojiCell {
                        required property int index
                        required property var modelData

                        entry: modelData
                        flatIndex: index
                    }
                }
            }

            // Category heading in browse mode.
            Text {
                visible: !root._searching && root._categoryItems.length > 0
                leftPadding: Metrics.space4
                topPadding: root.category === "recent" ? Metrics.space4 : 0
                height: visible ? Metrics.lineCaption + Metrics.space4 + topPadding : 0
                verticalAlignment: Text.AlignBottom
                text: root.category === "recent" ? "Smileys" : root._activeCategoryName
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textCaption
                font.weight: Metrics.weightStrong
            }

            Grid {
                visible: !root._searching && root._categoryItems.length > 0
                width: parent.width
                columns: root._columns

                Repeater {
                    model: root._categoryItems

                    EmojiCell {
                        required property int index
                        required property var modelData

                        entry: modelData
                        flatIndex: (root.category === "recent" ? root._recentItems.length : 0) + index
                    }
                }
            }

            // Ranked fuzzy search matches.
            Grid {
                visible: root._searching && root._searchItems.length > 0
                width: parent.width
                columns: root._columns

                Repeater {
                    model: root._searchItems

                    EmojiCell {
                        required property int index
                        required property var modelData

                        entry: modelData
                        flatIndex: index
                    }
                }
            }

            // Empty search result, matching Palette.
            Item {
                visible: root._searching && root._searchItems.length === 0
                width: parent.width
                height: visible ? Metrics.rowHeight : 0

                Icon {
                    anchors.centerIn: parent
                    name: "search"
                    size: Metrics.iconLarge
                    color: Theme.muted
                    opacity: 0.5
                }
            }
        }

        // Mixed launcher rows when browsing "All" without a colon prefix.
        Column {
            id: mixedBody

            visible: !root._emojiMode
            width: parent.width
            spacing: 0

            Repeater {
                model: root._mixedRows

                T.AbstractButton {
                    id: rowItem

                    required property int index
                    required property var modelData
                    readonly property bool isCurrent: index === root.current

                    width: mixedBody.width
                    height: Metrics.listRowHeight
                    hoverEnabled: true
                    onHoveredChanged: if (hovered)
                        root._moveCurrent(index)
                    onClicked: {
                        root._moveCurrent(index);
                        if (modelData.kind === "emoji")
                            root._activateEmoji(modelData.entry);
                    }

                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name
                    Accessible.selected: isCurrent

                    background: Rectangle {
                        radius: Metrics.radiusControl
                        color: rowItem.isCurrent ? Theme.selected : rowItem.hovered ? Theme.hover : "transparent"

                        Behavior on color {
                            Tint {}
                        }

                        FocusRing {
                            target: rowItem
                            around: parent.radius
                        }
                    }

                    contentItem: Item {
                        Icon {
                            id: appIcon

                            x: Metrics.padRow
                            anchors.verticalCenter: parent.verticalCenter
                            visible: rowItem.modelData.kind !== "emoji"
                            name: rowItem.modelData.icon ?? ""
                            size: Metrics.iconSize
                            color: rowItem.isCurrent ? Theme.accent : Theme.muted
                        }

                        Text {
                            id: emojiLead

                            x: Metrics.padRow
                            width: Metrics.iconSize
                            horizontalAlignment: Text.AlignHCenter
                            anchors.verticalCenter: parent.verticalCenter
                            visible: rowItem.modelData.kind === "emoji"
                            text: rowItem.modelData.glyph ?? ""
                            renderType: Text.NativeRendering
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textHeading
                        }

                        Row {
                            id: titleRow

                            anchors.left: appIcon.visible ? appIcon.right : emojiLead.right
                            anchors.leftMargin: Metrics.iconGap
                            anchors.right: rowTrail.left
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space8
                            clip: true

                            Text {
                                id: rowTitle

                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, titleRow.width)
                                text: rowItem.modelData.name
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textRow
                                font.weight: Metrics.weightStrong
                                elide: Text.ElideRight
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: (rowItem.modelData.subtitle ?? "") !== ""
                                width: Math.max(0, titleRow.width - rowTitle.width - Metrics.space8)
                                text: rowItem.modelData.subtitle ?? ""
                                color: Theme.muted
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textCaption
                                font.weight: Metrics.weightBody
                                elide: Text.ElideRight
                            }
                        }

                        Row {
                            id: rowTrail

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.padRow
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space8

                            Chip {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: rowItem.isCurrent && rowItem.modelData.kind === "emoji" && root.copied
                                text: "Copied"
                                iconName: "check"
                                tone: "success"
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: !(rowItem.isCurrent && rowItem.modelData.kind === "emoji" && root.copied)
                                text: rowItem.modelData.detail
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }

                            Keycap {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: rowItem.isCurrent && !root.copied
                                text: "↵"
                            }
                        }
                    }
                }
            }
        }

        // Detail footer for the selected emoji: large preview, CLDR name, shortcode, keywords,
        // optional skin-tone selector and keyboard hints.
        Column {
            id: footer

            visible: root._emojiMode && root._selectedEmoji !== null
            width: parent.width
            spacing: Metrics.space8

            Rectangle {
                width: parent.width
                height: Metrics.lineWidth
                color: Theme.line
            }

            Item {
                width: parent.width
                height: Math.max(previewTile.height, metaColumn.implicitHeight)

                Rectangle {
                    id: previewTile

                    width: Metrics.fieldHeight
                    height: Metrics.fieldHeight
                    anchors.verticalCenter: parent.verticalCenter
                    radius: Metrics.radiusControl
                    color: Theme.field

                    Text {
                        anchors.centerIn: parent
                        text: root._renderGlyph(root._selectedEmoji, root.tone)
                        renderType: Text.NativeRendering
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textTitle
                    }
                }

                Column {
                    id: metaColumn

                    anchors.left: previewTile.right
                    anchors.leftMargin: Metrics.space10
                    anchors.right: statusSlot.visible ? statusSlot.left : parent.right
                    anchors.rightMargin: statusSlot.visible ? Metrics.space8 : 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space2

                    Text {
                        width: parent.width
                        text: root._selectedEmoji ? root._selectedEmoji.name : ""
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textBody
                        font.weight: Metrics.weightStrong
                    }

                    Row {
                        width: parent.width
                        spacing: Metrics.space6

                        Text {
                            id: shortcodeLabel

                            text: root._selectedEmoji ? root._selectedEmoji.code : ""
                            color: Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }

                        Text {
                            width: Math.max(0, parent.width - shortcodeLabel.implicitWidth - Metrics.space6)
                            text: root._selectedEmoji ? root._selectedEmoji.keywords : ""
                            elide: Text.ElideRight
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }
                    }
                }

                Item {
                    id: statusSlot

                    visible: root.copied || (root._selectedEmoji !== null && !root._selectedEmoji.tones)
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.copied ? copiedChip.implicitWidth : compactHint.implicitWidth
                    height: root.copied ? copiedChip.implicitHeight : compactHint.implicitHeight

                    Chip {
                        id: copiedChip

                        visible: root.copied
                        text: "Copied"
                        iconName: "check"
                        tone: "success"
                    }

                    Row {
                        id: compactHint

                        visible: !root.copied && root._selectedEmoji !== null && !root._selectedEmoji.tones
                        spacing: Metrics.space4

                        Keycap {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "↵"
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Copy"
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }

            // Skin-tone strip for tone-capable emoji, paired with keyboard hints.
            Item {
                visible: root._selectedEmoji !== null && root._selectedEmoji.tones === true
                width: parent.width
                height: visible ? Metrics.targetMin + Metrics.space4 : 0

                Item {
                    id: toneStrip

                    width: toneRow.implicitWidth + Metrics.space4
                    height: parent.height
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.fill: parent
                        radius: Metrics.radiusControl
                        color: Theme.field
                    }

                    StretchIndicator {
                        anchors.fill: parent
                        inset: Metrics.space2
                        radius: root._innerRadius
                        color: Theme.selected
                        target: toneRow.current
                    }

                    Row {
                        id: toneRow

                        property Item current: null

                        anchors.centerIn: parent
                        spacing: Metrics.space2

                        Repeater {
                            model: root._toneModifiers.length

                            T.AbstractButton {
                                id: toneButton

                                required property int index
                                readonly property bool active: index === root.tone

                                width: Metrics.targetMin
                                height: Metrics.targetMin
                                hoverEnabled: true
                                scale: down ? Metrics.pressScaleSmall : 1

                                Accessible.name: root._toneNames[index]
                                Accessible.selected: active

                                onActiveChanged: if (active)
                                    toneRow.current = toneButton
                                Component.onCompleted: if (active)
                                    toneRow.current = toneButton
                                onClicked: {
                                    root.tone = index;
                                    root.copied = false;
                                }

                                Behavior on scale {
                                    SnapSpring {
                                        epsilon: 0.002
                                    }
                                }

                                contentItem: Text {
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: root._renderGlyph(root._selectedEmoji, toneButton.index)
                                    renderType: Text.NativeRendering
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textHeading
                                }

                                background: Rectangle {
                                    radius: root._innerRadius
                                    color: toneButton.hovered && !toneButton.active ? Theme.hover : "transparent"

                                    FocusRing {
                                        target: toneButton
                                        around: parent.radius
                                    }
                                }
                            }
                        }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.space8

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space4

                        Keycap {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Alt"
                        }

                        Keycap {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "T"
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Tone"
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }
                    }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space4

                        Keycap {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "↵"
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Copy"
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightBody
                        }
                    }
                }
            }
        }
    }

    // Optional transient toast shown when copying closes or confirms an emoji selection.
    Toast {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Metrics.space12
        shown: root.showToast
        duration: 0
        text: root._selectedEmoji ? root._renderGlyph(root._selectedEmoji, root.tone) + "  Copied " + root._selectedEmoji.name.toLowerCase() : ""
    }

    component EmojiCell: T.AbstractButton {
        id: cell

        required property var entry
        required property int flatIndex
        readonly property bool isCurrent: flatIndex === root.current

        width: root._cellWidth
        height: root._cellHeight
        hoverEnabled: true
        scale: down ? Metrics.pressScaleSmall : 1

        Accessible.role: Accessible.ListItem
        Accessible.name: entry.name
        Accessible.selected: isCurrent

        onHoveredChanged: if (hovered)
            root._moveCurrent(flatIndex)
        onClicked: {
            root._moveCurrent(flatIndex);
            root._activateEmoji(entry);
        }

        Behavior on scale {
            SnapSpring {
                epsilon: 0.002
            }
        }

        contentItem: Text {
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root._renderGlyph(cell.entry, root.tone)
            renderType: Text.NativeRendering
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textTitle
        }

        background: Rectangle {
            anchors.fill: parent
            anchors.margins: Metrics.space2
            radius: Metrics.radiusControl
            color: cell.isCurrent ? Theme.selected : cell.hovered ? Theme.hover : "transparent"

            Behavior on color {
                Tint {}
            }

            FocusRing {
                target: cell
                around: parent.radius
            }
        }
    }
}
