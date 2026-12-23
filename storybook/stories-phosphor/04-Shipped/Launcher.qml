// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Launcher

// Shipped launcher, with its icons, result rows and emoji grid, from Phosphor.Launcher.
Story {
    id: story

    property string polarityOverride: ""
    property string lastAction: "Select a result or pick an emoji"

    function toolbarValues(): var {
        const scheme = polarityOverride !== "" ? polarityOverride : Session.globals.scheme;
        const light = scheme === "light" || (scheme === "system" && Qt.styleHints.colorScheme === Qt.ColorScheme.Light);
        const material = Session.globals.material === "solid" ? "solid" : "glass";
        const radius = Math.max(4, Math.min(24, Math.round(Session.globals.corners)));
        return {
            "colorMode": light ? "light" : "dark",
            "material": material,
            "density": Session.globals.density === "compact" ? "compact" : "comfortable",
            "radius": radius,
            "glow": Session.globals.glow === true,
            "uiFont": Session.globals.uiFont,
            "monoFont": Session.globals.monoFont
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
                "glyph": "💡"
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
            return pinnedApplications.some(app => app.id === appId);
        }

        function launchPinned(appId: string): bool {
            story.lastAction = "Launched pinned app " + appId;
            return true;
        }

        function togglePinned(appId: string): void {
            story.lastAction = "Toggled pin for " + appId;
        }
    }

    QtObject {
        id: mockMap

        readonly property var windows: [
            {
                "windowId": "win-term",
                "title": "Workspace build",
                "appId": "org.phosphor.afterglow.terminal"
            },
            {
                "windowId": "win-docs",
                "title": "Phosphor design language",
                "appId": "org.phosphor.browser"
            }
        ]

        function activateNavigationWindow(windowId: string): void {
            story.lastAction = "Activated window " + windowId;
        }
    }

    // The results of the full launcher. The real model also filters them itself.
    ListModel {
        id: mockLauncherResults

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
                "id": "shell-actions",
                "name": "Actions"
            }
        ]
        readonly property var entries: [
            {
                "title": "Afterglow",
                "resultId": "org.phosphor.afterglow",
                "iconName": "utilities-terminal",
                "providerId": "apps",
                "providerName": "Apps"
            },
            {
                "title": "Files",
                "resultId": "org.phosphor.files",
                "iconName": "folder",
                "providerId": "apps",
                "providerName": "Apps"
            },
            {
                "title": "Phosphor design language",
                "iconName": "internet-web-browser",
                "providerId": "windows",
                "providerName": "Windows"
            },
            {
                "title": "Lock the screen",
                "iconName": "object-locked",
                "providerId": "shell-actions",
                "providerName": "Actions"
            }
        ]

        function rebuild(): void {
            clear();
            const words = query.trim().toLowerCase();
            for (const entry of entries) {
                const wanted = providerFilter === "" || entry.providerId.endsWith(providerFilter);
                if (wanted && entry.title.toLowerCase().includes(words))
                    append(Object.assign({
                        "subtitle": "",
                        "primaryActionLabel": "Open",
                        "alternateActionLabel": "",
                        "hasAlternateAction": false,
                        "resultId": entry.title
                    }, entry));
            }
        }

        function activate(index: int, alternate: bool): bool {
            void alternate;
            if (index < 0 || index >= count)
                return false;
            story.lastAction = "Activated " + get(index).title;
            return true;
        }

        function alternateIsRepeatable(index: int): bool {
            void index;
            return false;
        }

        function cycleProviderFilter(delta: int): void {
            const ids = ["", ...providers.map(provider => provider.id)];
            const current = Math.max(0, ids.indexOf(providerFilter));
            providerFilter = ids[(current + delta + ids.length) % ids.length];
        }

        onQueryChanged: rebuild()
        onProviderFilterChanged: rebuild()
        Component.onCompleted: rebuild()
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
            resultId: "org.phosphor.afterglow"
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
            resultId: "org.phosphor.files"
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
                font.weight: Design.Metrics.weightBody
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
                subtitle: "GPU-accelerated workspace terminal"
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
                title: "Window entry"
                subtitle: "Desktop 2 · Background window"
                iconName: "internet-web-browser"
                primaryActionLabel: "Focus"
                alternateActionLabel: ""
                hasAlternateAction: false
                providerId: "windows"
                providerName: "Windows"
                onClicked: story.lastAction = "Clicked window result row"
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
        name: "Launcher: wide start page with the pinned apps and the windows"

        Launcher {
            width: 760
            height: 460
            results: mockLauncherResults
            catalog: mockCatalog
            map: mockMap
            wide: true
            onActivated: story.lastAction += " (the launcher asked to close)"
            onDismissed: story.lastAction = "Dismissed the launcher"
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
