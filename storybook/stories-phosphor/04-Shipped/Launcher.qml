// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Launcher

// Shipped launcher icons, result rows and emoji grid from Phosphor.Launcher.
// This story omits the root Launcher surface at pin 98dec8bd because its homeColumns RowLayout warns on rearrange.
Story {
    id: story

    property string polarityOverride: ""
    property string lastAction: "Select a result or pick an emoji"

    function toolbarValues(): var {
        const scheme = polarityOverride !== "" ? polarityOverride : Session.globals.scheme;
        const light = scheme === "light" || (scheme === "system" && Qt.styleHints.colorScheme === Qt.ColorScheme.Light);
        const material = light ? "light" : (Session.globals.material === "solid" ? "solid" : "glass");
        const radius = Math.max(4, Math.min(24, Math.round(Session.globals.corners)));
        return {
            "material": material,
            "density": Session.globals.density === "compact" ? "compact" : "comfortable",
            "radius": radius,
            "glow": Session.globals.glow === true
        };
    }

    function syncFromToolbar(): void {
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, toolbarValues()));
    }

    function resetToToolbar(): void {
        polarityOverride = "";
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, {
            "palette": "spectrum",
            "focusStop": -1,
            "visualizer": "ribbon"
        }, toolbarValues()));
    }

    Component.onCompleted: resetToToolbar()

    Connections {
        target: Session

        function onGlobalsChanged(): void {
            story.syncFromToolbar();
        }
    }

    ThemeSync {}

    QtObject {
        id: mockEmojiProvider

        property int tone: 0
        readonly property var categories: [
            {
                "id": "recent",
                "name": "Recent",
                "glyph": "🕒"
            },
            {
                "id": "smileys",
                "name": "Smileys",
                "glyph": "😀"
            },
            {
                "id": "nature",
                "name": "Nature",
                "glyph": "🌿"
            },
            {
                "id": "objects",
                "name": "Objects",
                "glyph": "⚙"
            }
        ]
        readonly property var recentItems: [
            {
                "id": "rocket",
                "glyph": "🚀",
                "name": "rocket",
                "supportsSkinTone": false
            },
            {
                "id": "sparkles",
                "glyph": "✨",
                "name": "sparkles",
                "supportsSkinTone": false
            },
            {
                "id": "thumbs_up",
                "glyph": "👍",
                "name": "thumbs up",
                "supportsSkinTone": true
            },
            {
                "id": "direct_hit",
                "glyph": "🎯",
                "name": "direct hit",
                "supportsSkinTone": false
            }
        ]
        readonly property var smileysItems: [
            {
                "id": "grinning_face",
                "glyph": "😀",
                "name": "grinning face",
                "supportsSkinTone": false
            },
            {
                "id": "smiling_face",
                "glyph": "😄",
                "name": "smiling face",
                "supportsSkinTone": false
            },
            {
                "id": "sunglasses",
                "glyph": "😎",
                "name": "smiling face with sunglasses",
                "supportsSkinTone": false
            },
            {
                "id": "thinking_face",
                "glyph": "🤔",
                "name": "thinking face",
                "supportsSkinTone": false
            },
            {
                "id": "thumbs_up",
                "glyph": "👍",
                "name": "thumbs up",
                "supportsSkinTone": true
            },
            {
                "id": "raising_hands",
                "glyph": "🙌",
                "name": "raising hands",
                "supportsSkinTone": true
            },
            {
                "id": "waving_hand",
                "glyph": "👋",
                "name": "waving hand",
                "supportsSkinTone": true
            },
            {
                "id": "fire",
                "glyph": "🔥",
                "name": "fire",
                "supportsSkinTone": false
            }
        ]
        readonly property var natureItems: [
            {
                "id": "herb",
                "glyph": "🌿",
                "name": "herb",
                "supportsSkinTone": false
            },
            {
                "id": "crescent_moon",
                "glyph": "🌙",
                "name": "crescent moon",
                "supportsSkinTone": false
            },
            {
                "id": "water_wave",
                "glyph": "🌊",
                "name": "water wave",
                "supportsSkinTone": false
            },
            {
                "id": "star",
                "glyph": "⭐",
                "name": "star",
                "supportsSkinTone": false
            }
        ]
        readonly property var objectsItems: [
            {
                "id": "laptop",
                "glyph": "💻",
                "name": "laptop",
                "supportsSkinTone": false
            },
            {
                "id": "wrench",
                "glyph": "🔧",
                "name": "wrench",
                "supportsSkinTone": false
            },
            {
                "id": "package",
                "glyph": "📦",
                "name": "package",
                "supportsSkinTone": false
            },
            {
                "id": "compass",
                "glyph": "🧭",
                "name": "compass",
                "supportsSkinTone": false
            }
        ]
        readonly property var searchItems: smileysItems

        function _findEmoji(emojiId: string): var {
            const groups = [recentItems, smileysItems, natureItems, objectsItems];
            for (let g = 0; g < groups.length; ++g) {
                for (let i = 0; i < groups[g].length; ++i) {
                    if (groups[g][i].id === emojiId)
                        return groups[g][i];
                }
            }
            return null;
        }

        function itemsForCategory(categoryId: string): var {
            if (categoryId === "nature")
                return natureItems;
            if (categoryId === "objects")
                return objectsItems;
            return smileysItems;
        }

        function glyphWithTone(emojiId: string, selectedTone: int): string {
            void selectedTone;
            const entry = _findEmoji(emojiId);
            return entry ? entry.glyph : emojiId;
        }

        function copyEmoji(emojiId: string): bool {
            const entry = _findEmoji(emojiId);
            story.lastAction = entry ? "Copied " + entry.glyph + " (" + entry.name + ")" : "Copied " + emojiId;
            return true;
        }

        function cycleTone(): void {
            tone = (tone + 1) % 6;
            story.lastAction = "Skin tone set to index " + tone;
        }
    }

    QtObject {
        id: mockCatalog

        readonly property var pinnedApplications: [
            {
                "id": "org.phosphor.afterglow",
                "name": "Afterglow",
                "iconName": "utilities-terminal"
            },
            {
                "id": "org.phosphor.browser",
                "name": "Browser",
                "iconName": "internet-web-browser"
            },
            {
                "id": "org.phosphor.files",
                "name": "Files",
                "iconName": "folder"
            },
            {
                "id": "org.phosphor.settings",
                "name": "Settings",
                "iconName": "preferences-system"
            }
        ]

        function isPinned(appId: string): bool {
            return appId === "app-afterglow";
        }

        function launchPinned(appId: string): void {
            story.lastAction = "Launched pinned app " + appId;
        }

        function togglePinned(appId: string): void {
            story.lastAction = "Toggled pin for " + appId;
        }
    }

    ListModel {
        id: mockResults

        property string query: ""
        property string providerFilter: ""
        property bool active: true
        property QtObject emojiProvider: mockEmojiProvider
        readonly property var providers: [
            {
                "id": "apps",
                "name": "Apps"
            },
            {
                "id": "windows",
                "name": "Windows"
            },
            {
                "id": "calc",
                "name": "Calculator"
            },
            {
                "id": "emoji",
                "name": "Emoji"
            }
        ]

        function activate(index: int, alternate: bool): void {
            if (index < 0 || index >= count)
                return;
            const entry = get(index);
            story.lastAction = (alternate ? "Alternate action on " : "Activated ") + entry.title;
        }

        function alternateIsRepeatable(index: int): bool {
            void index;
            return false;
        }

        function cycleProviderFilter(delta: int): void {
            const ids = ["", "apps", "windows", "calc", "emoji"];
            const current = Math.max(0, ids.indexOf(providerFilter));
            providerFilter = ids[(current + delta + ids.length) % ids.length];
        }

        ListElement {
            title: "Afterglow Terminal"
            subtitle: "GPU-accelerated workspace terminal"
            iconName: "utilities-terminal"
            primaryActionLabel: "Open"
            alternateActionLabel: "New window"
            hasAlternateAction: true
            resultId: "app-afterglow"
            providerId: "apps"
            providerName: "Apps"
        }

        ListElement {
            title: "Phosphor Storybook"
            subtitle: "Desktop 1 · Focused window"
            iconName: "internet-web-browser"
            primaryActionLabel: "Focus"
            alternateActionLabel: "Close"
            hasAlternateAction: true
            resultId: "win-storybook"
            providerId: "windows"
            providerName: "Windows"
        }

        ListElement {
            title: "1920 * 1080 = 2,073,600"
            subtitle: "Calculator result"
            iconName: "accessories-calculator"
            primaryActionLabel: "Copy"
            alternateActionLabel: ""
            hasAlternateAction: false
            resultId: "calc-1"
            providerId: "calc"
            providerName: "Calculator"
        }

        ListElement {
            title: "Project Assets"
            subtitle: "/home/user/Projects"
            iconName: "folder"
            primaryActionLabel: "Open"
            alternateActionLabel: ""
            hasAlternateAction: false
            resultId: "app-files"
            providerId: "apps"
            providerName: "Apps"
        }
    }

    Variant {
        name: "ThemeSync controls and live status readout"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            ShellButton {
                iconName: Appearance.light ? "weather-clear" : "weather-clear-night"
                text: Appearance.light ? "Light" : "Dark"
                onClicked: {
                    story.polarityOverride = Appearance.light ? "dark" : "light";
                    story.syncFromToolbar();
                }
            }

            ShellButton {
                text: "Reset"
                flat: true
                onClicked: story.resetToToolbar()
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: story.lastAction
                color: Appearance.muted
                font.family: Tokens.font_family_mono
                font.pixelSize: Tokens.font_size_label_s
            }
        }
    }

    Variant {
        name: "LauncherAppIcon and LauncherResultRow states"
        surface: true

        Column {
            width: 560
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_l

                LauncherAppIcon {
                    width: 32
                    height: 32
                    iconName: "utilities-terminal"
                }

                LauncherAppIcon {
                    width: 32
                    height: 32
                    iconName: "firefox"
                }

                LauncherAppIcon {
                    width: 32
                    height: 32
                    iconName: "dolphin"
                }

                LauncherAppIcon {
                    width: 32
                    height: 32
                    iconName: "unknown-window-id"
                    isWindow: true
                }
            }

            LauncherResultRow {
                width: parent.width
                index: 0
                title: "Afterglow Terminal"
                subtitle: "Selected result with alternate action"
                iconName: "utilities-terminal"
                primaryActionLabel: "Open"
                alternateActionLabel: "New window"
                hasAlternateAction: true
                providerId: "apps"
                providerName: "Apps"
                current: true
                onClicked: story.lastAction = "Clicked selected result row"
            }

            LauncherResultRow {
                width: parent.width
                index: 1
                title: "Compact window entry"
                subtitle: "Desktop 2 · Background window"
                iconName: "internet-web-browser"
                primaryActionLabel: "Focus"
                alternateActionLabel: ""
                hasAlternateAction: false
                providerId: "windows"
                providerName: "Windows"
                compact: true
                onClicked: story.lastAction = "Clicked compact result row"
            }
        }
    }

    Variant {
        name: "Launcher result list: interactive LauncherResultRow stack with provider filters"

        ShellSurface {
            width: 620
            height: resultColumn.implicitHeight + Tokens.spacing_xl * 2
            accented: true

            Column {
                id: resultColumn

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Tokens.spacing_xl
                spacing: Tokens.spacing_m

                Row {
                    spacing: Tokens.spacing_s

                    ShellButton {
                        text: "All"
                        highlighted: mockResults.providerFilter === ""
                        onClicked: mockResults.providerFilter = ""
                    }

                    Repeater {
                        model: mockResults.providers

                        ShellButton {
                            required property var modelData

                            text: modelData.name
                            highlighted: mockResults.providerFilter === modelData.id
                            onClicked: mockResults.providerFilter = modelData.id
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: Tokens.spacing_xxs

                    Repeater {
                        model: mockResults

                        LauncherResultRow {
                            id: stackedRow

                            required providerId
                            required providerName
                            required resultId

                            visible: mockResults.providerFilter === "" || mockResults.providerFilter === providerId
                            width: parent.width
                            height: visible ? implicitHeight : 0
                            current: stackedRow.index === 0
                            catalog: mockCatalog
                            onClicked: mockResults.activate(stackedRow.index, false)
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "LauncherEmojiGrid: category browser, recent row and tone selector"

        ShellSurface {
            width: 560
            height: 320
            accented: true

            LauncherEmojiGrid {
                anchors.fill: parent
                anchors.margins: Tokens.spacing_l
                provider: mockEmojiProvider
                columns: 8
                onEmojiActivated: (glyph, name, keepOpen) => {
                    void keepOpen;
                    story.lastAction = "Picked emoji " + glyph + " (" + name + ")";
                }
            }
        }
    }
}
