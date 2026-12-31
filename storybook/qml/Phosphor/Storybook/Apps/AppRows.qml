// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The rows of the pages below Apps: the terminal and Mullion. SettingsSpec builds them, and SettingsModel collects
// them. `id` has the keys of the configuration of the app.
QtObject {
    readonly property var pages: ({
            "terminal-font": _font(),
            "terminal-colors": _colors(),
            "terminal-window": _window(),
            "terminal-behavior": _behavior(),
            "terminal-mouse": _mouse(),
            "terminal-permissions": _permissions(),
            "terminal-privacy": _privacy(),
            "terminal-effects": _effects(),
            "terminal-sessions": _sessions(),
            "terminal-quick": _quick(),
            "editor": _mullion()
        })

    readonly property var _modifiers: ["Shift", "Ctrl", "Alt", "Meta"]
    readonly property var _fonts: ["Follow desktop", "JetBrains Mono", "Fira Code", "Iosevka"]
    readonly property var _ask: ["Allow", "Ask", "Deny"]

    function _font(): var {
        const p = SettingsSpec.page();
        p.section("Font");
        p.list("Family", _fonts, 0, {
            "id": "A:Font.family",
            "changed": 1
        });
        p.slider("Size", 3, 96, 1, 3, "pt", {
            "off": "Follow desktop",
            "id": "A:Font.size",
            "changed": 12
        });
        // The two codes of the switch are in its list too. Without the switch, the row stays only for other codes.
        p.toggle("Ligatures", true, {
            "id": "A:Font.features",
            "changed": false,
            "changedFor": ["ligatures-off", "feature-left"]
        });
        p.chips("Font features", ["calt", "liga"], {
            "id": "A:Font.features",
            "wraps": true,
            "unless": ["ligatures-off", "features", "feature-left", "feature-problem"]
        });
        p.chips("Font features", ["calt", "liga"], {
            "id": "A:Font.features",
            "wraps": true,
            "variant": "features",
            "changed": ["calt", "liga", "ss01", "cv01=2"],
            "changedFor": "features"
        });
        p.chips("Font features", ["calt", "liga"], {
            "id": "A:Font.features",
            "wraps": true,
            "variant": "feature-left",
            "changed": ["ss01"],
            "changedFor": "feature-left"
        });
        p.chips("Font features", ["calt", "liga"], {
            "id": "A:Font.features",
            "wraps": true,
            "variant": "feature-problem",
            "adding": "stylistic",
            "problem": "Use a code such as ss01 or cv01=2"
        });
        p.more("Weight and shape", g => {
            g.slider("Text weight", 100, 900, 100, 400, "", {
                "id": "A:Font.weight"
            });
            g.slider("Bold text weight", 100, 900, 100, 700, "", {
                "id": "A:Font.boldWeight"
            });
            g.slider("Letter width", 50, 200, 5, 100, "%", {
                "id": "A:Font.width"
            });
            g.slider("Italic slant", -90, 90, 1, -11, "°", {
                "id": "A:Font.italicSlant"
            });
        });
        p.more("Other fonts", g => {
            g.list("Bold text", ["Same as text"].concat(_fonts.slice(1)), 0, {
                "id": "A:Font.boldFamily"
            });
            g.list("Italic text", ["Same as text"].concat(_fonts.slice(1)), 0, {
                "id": "A:Font.italicFamily"
            });
            g.list("Bold italic text", ["Same as text"].concat(_fonts.slice(1)), 0, {
                "id": "A:Font.boldItalicFamily"
            });
            g.buttons("Symbol fonts", ["Add"], {
                "id": "A:Font.symbolMap"
            });
            g.buttons("Fallback fonts", ["Add"], {
                "id": "A:Font.fallbackFamilies"
            });
        });
        p.section("Rendering");
        p.slider("Cell height", 50, 300, 5, 100, "%", {
            "id": "A:Font.cellHeight"
        });
        p.slider("Cell width", 50, 300, 5, 100, "%", {
            "id": "A:Font.cellWidth"
        });
        p.list("Font smoothing", ["Follow desktop", "Grayscale", "RGB", "BGR", "Off"], 0, {
            "id": "A:Font.antialiasing"
        });
        p.choice("Hinting", ["Follow desktop", "Off", "Light", "Full"], "Follow desktop", {
            "id": "A:Font.hinting"
        });
        p.slider("Text gamma", 50, 300, 5, 100, "%", {
            "id": "A:Font.gamma"
        });
        p.numbers("Text size step", [["Step", 1, 12, 1, 1, "pt"]], {
            "id": "A:Font.sizeStep"
        });
        return p.sections;
    }

    function _colors(): var {
        const p = SettingsSpec.page();
        p.section("Appearance");
        p.list("Theme", ["Follow desktop", "Phosphor Dark", "Phosphor Light", "Ember"], 0, {
            "id": "A:Colors.theme",
            "changed": 3
        });
        p.choice("Dark mode", ["Follow desktop", "Follow theme", "On", "Off"], "Follow theme", {
            "id": "A:Window.colorScheme"
        });
        p.slider("Minimum contrast", 1, 21, 0.5, 1, "", {
            "id": "A:Colors.minimumContrast",
            "off": "Off",
            "decimals": 1
        });
        p.toggle("Bright colors for bold text", false, {
            "id": "A:Colors.boldIsBright"
        });
        p.more("Custom colors", g => {
            g.color("Text", "text", {
                "id": "A:Colors.foreground"
            });
            g.color("Background", "surface", {
                "id": "A:Colors.background"
            });
            g.color("Cursor", "text", {
                "id": "A:Colors.cursor"
            });
            g.color("Text under cursor", "surface", {
                "id": "A:Colors.cursorText"
            });
            g.color("Selection", "selected", {
                "id": "A:Colors.selectionBackground"
            });
            g.color("Selected text", "text", {
                "id": "A:Colors.selectionForeground"
            });
            g.color("Search result", "warning", {
                "id": "A:Colors.searchMatch"
            });
            g.color("Current search result", "accent", {
                "id": "A:Colors.searchCurrentMatch"
            });
            g.color("Search result text", "surface", {
                "id": "A:Colors.searchMatchText"
            });
            g.buttons("16-color palette", ["Change"], {
                "id": "A:Colors.palette"
            });
        });
        return p.sections;
    }

    function _window(): var {
        const p = SettingsSpec.page();
        p.section("Window");
        p.slider("Background opacity", 5, 100, 1, 100, "%", {
            "id": "A:Window.backgroundOpacity",
            "changed": 90
        });
        p.toggle("Background blur", false, {
            "id": "A:Window.blur",
            "disabled": true
        });
        p.toggle("Title bar", true, {
            "id": "A:Window.decorations"
        });
        p.slider("Padding", 0, 200, 1, 6, "px", {
            "id": "A:Window.padding"
        });
        p.toggle("Balanced padding", false, {
            "id": "A:Window.balancePadding"
        });
        p.section("Tabs and panes");
        p.choice("Tab bar", ["Automatic", "Always", "Never"], "Automatic", {
            "id": "A:Window.tabBar"
        });
        p.slider("Tab bar height", 20, 64, 1, 38, "px", {
            "id": "A:Window.tabBarHeight"
        });
        p.toggle("Pane titles", false, {
            "id": "A:Window.paneTitles"
        });
        p.slider("Active pane frame width", 0, 20, 1, 2, "px", {
            "id": "A:Window.focusFrameWidth",
            "off": "Off"
        });
        // The setting is -1, or a fade from 0 to 1. At -1, the terminal fades by 25%, or by less where the text needs
        // the contrast.
        p.slider("Inactive pane dimming", -1, 100, 1, -1, "%", {
            "id": "A:Colors.unfocusedDim",
            "off": "Automatic",
            "zero": "Off"
        });
        p.more("Colors and popups", g => {
            g.color("Active pane frame color", "accent", {
                "id": "A:Colors.focusFrame"
            });
            g.color("Pane divider", "line", {
                "id": "A:Colors.divider"
            });
            g.choice("Popup corners", ["Round", "Square"], "Round", {
                "id": "A:Window.popupCorners"
            });
            g.color("Popup border", "line", {
                "id": "A:Colors.popupBorder"
            });
            g.slider("Popup background dimming", 0, 100, 1, 35, "%", {
                "id": "A:Colors.popupDim",
                "off": "Off"
            });
        });
        p.section("Scrollbar");
        p.choice("Visibility", ["Automatic", "Always", "Never"], "Automatic", {
            "id": "A:Window.scrollbar"
        });
        p.slider("Width", 4, 48, 1, 12, "px", {
            "id": "A:Window.scrollbarWidth"
        });
        p.slider("Hide delay", 0, 60, 0.1, 1.2, "s", {
            "id": "A:Window.scrollbarHideDelay",
            "decimals": 1
        });
        p.section("New windows");
        p.choice("Open as", ["Normal", "Maximized", "Fullscreen"], "Normal", {
            "id": "A:Window.startMode"
        });
        p.numbers("Size", [["Columns", 10, 1000, 1, 100, "columns"], ["Rows", 4, 500, 1, 30, "rows"]], {
            "id": "A:Window.initialColumns A:Window.initialRows"
        });
        p.list("Starting folder", ["Same as current pane", "Home", "Select folder…"], 0, {
            "id": "A:Window.workingDirectory"
        });
        p.list("Profile", ["None", "Work", "Demo"], 0, {
            "id": "A:Window.profile",
            "action": "Edit profiles"
        });
        p.toggle("Restore windows after login", false, {
            "id": "A:Window.restoreAfterLogout"
        });
        p.numbers("Restored scrollback", [["Lines", 0, 1000000, 1000, 10000, "lines"]], {
            "id": "A:Window.restoreScrollback",
            "disabled": true
        });
        return p.sections;
    }

    function _behavior(): var {
        const p = SettingsSpec.page();
        p.section("Shell");
        p.list("Program", ["Account default", "bash", "fish", "zsh", "Other program…"], 0, {
            "id": "A:Terminal.shell"
        });
        p.numbers("Scrollback", [["Lines", 0, 1000000, 1000, 10000, "lines"]], {
            "id": "A:Terminal.scrollback"
        });
        p.toggle("Shell integration", true, {
            "id": "A:Terminal.shellIntegration"
        });
        p.toggle("SSH integration", true, {
            "id": "A:Terminal.sshIntegration"
        });
        p.choice("Terminal type on new hosts", ["Install", "Use known type"], "Install", {
            "id": "A:Terminal.sshTerminfo"
        });
        p.field("Terminal type", "xterm-256color", "", {
            "id": "A:Terminal.term"
        });
        p.field("Pager", "less -R", "", {
            "id": "A:Terminal.pager"
        });
        p.section("Cursor and text");
        p.choice("Cursor shape", ["Block", "Underline", "Bar"], "Block", {
            "id": "A:Terminal.cursorShape"
        });
        p.toggle("Blinking cursor", true, {
            "id": "A:Terminal.cursorBlink"
        });
        p.more("Blink speed", g => {
            g.slider("Cursor", 100, 5000, 10, 530, "ms", {
                "id": "A:Terminal.cursorBlinkInterval"
            });
            g.slider("Text", 100, 5000, 10, 500, "ms", {
                "id": "A:Terminal.textBlinkInterval"
            });
        });
        p.choice("Bidirectional text", ["Off", "Automatic", "Left to right", "Right to left"], "Off", {
            "id": "A:Terminal.bidi"
        });
        p.toggle("Wide East Asian characters", false, {
            "id": "A:Terminal.ambiguousWide"
        });
        p.section("Scroll, copy and close");
        p.toggle("Scroll to bottom on input", true, {
            "id": "A:Terminal.scrollOnInput"
        });
        p.toggle("Scroll to bottom on output", false, {
            "id": "A:Terminal.scrollOnOutput"
        });
        p.choice("Copy on select", ["To primary selection", "To clipboard", "Off"], "To primary selection", {
            "id": "A:Terminal.copyOnSelect"
        });
        p.toggle("Confirm before closing a running program", true, {
            "id": "A:Terminal.confirmClose"
        });
        p.toggle("Confirm multi-line paste", true, {
            "id": "A:Terminal.confirmUnsafePaste"
        });
        p.numbers("Notification after silence", [["Time", 1, 86400, 1, 10, "s"]], {
            "id": "A:Terminal.silenceSeconds"
        });
        p.section("Bell");
        p.list("Style", ["Follow desktop", "Mark window", "Flash", "Mark and flash", "Off"], 1, {
            "id": "A:Terminal.bell"
        });
        p.path("Sound file", "", "No sound", {
            "id": "A:Terminal.bellSound"
        });
        p.more("Flash and sound options", g => {
            g.color("Flash color", "text", {
                "id": "A:Colors.visualBell"
            });
            g.slider("Flash opacity", 0, 100, 1, 18, "%", {
                "id": "A:Colors.visualBellIntensity"
            });
            g.slider("Minimum time between sounds", 0, 10000, 50, 250, "ms", {
                "id": "A:Terminal.bellSoundInterval"
            });
        });
        p.section("Environment variables", {
            "id": "A:Terminal.env"
        });
        p.item("EDITOR = nano");
        p.buttons("Add variable", ["Add"], {
            "id": "A:Terminal.env"
        });
        return p.sections;
    }

    function _mouse(): var {
        const p = SettingsSpec.page();
        p.section("Mouse");
        p.choice("Right-click action", ["Menu", "Paste", "Copy or paste", "Extend selection"], "Menu", {
            "id": "A:Mouse.rightClick"
        });
        p.choice("Middle-click paste", ["Primary selection", "Clipboard", "Off"], "Primary selection", {
            "id": "A:Mouse.middleClick"
        });
        p.toggle("Click to move cursor", true, {
            "id": "A:Mouse.clickMovesCursor"
        });
        p.toggle("Drag selected text", false, {
            "id": "A:Mouse.dragSelection"
        });
        p.toggle("Hide pointer while typing", false, {
            "id": "A:Terminal.hideMouseWhileTyping",
            "module": "plasmazones"
        });
        p.choice("Right-click on command output", ["Open in pager", "Select", "Do nothing"], "Open in pager", {
            "id": "A:Mouse.commandOutputClick"
        });
        p.triggers("Key for command output click", [["Ctrl", "Shift"]], {
            "id": "A:Mouse.commandOutputModifier"
        });
        p.field("Word separators", "`\"'│|:;,()[]{}<>", "", {
            "id": "A:Terminal.wordSeparators"
        });
        p.section("Scroll");
        p.slider("Lines per wheel step", 1, 50, 1, 3, "lines", {
            "id": "A:Terminal.scrollLines"
        });
        p.slider("Touchpad scroll speed", -1000, 1000, 10, 100, "%", {
            "id": "A:Mouse.touchScrollMultiplier"
        });
        p.slider("Scroll momentum", 0, 100, 1, 96, "%", {
            "id": "A:Mouse.momentumScroll",
            "off": "Off"
        });
        p.section("Links");
        p.toggle("Detect web addresses", true, {
            "id": "A:Links.detectUrls"
        });
        p.toggle("Detect file paths", true, {
            "id": "A:Links.detectPaths"
        });
        p.list("Key to open links", ["Ctrl", "Shift", "Alt", "Meta", "None"], 0, {
            "id": "A:Links.modifier"
        });
        p.list("Open links in", ["Follow desktop", "Firefox", "Command…"], 0, {
            "id": "A:Links.openWith"
        });
        p.list("Open files in", ["Follow desktop", "Kate", "Command…"], 0, {
            "id": "A:Links.openFilesWith"
        });
        p.list("Web search engine", ["DuckDuckGo", "Startpage", "Custom address…"], 0, {
            "id": "A:Links.searchUrl"
        });
        p.chips("Link types to open directly", ["http", "https", "mailto", "ftp", "file"], {
            "id": "A:Links.schemes"
        });
        p.more("Link hints", g => {
            g.field("Letters", "asdfjklghqweruiopzxcvbnmty", "", {
                "id": "A:Hints.alphabet"
            });
            g.buttons("Patterns", ["Edit"], {
                "id": "A:Hints.patterns"
            });
        });
        return p.sections;
    }

    function _permissions(): var {
        const p = SettingsSpec.page();
        p.section("Programs in the terminal");
        p.choice("Read clipboard", _ask, "Ask", {
            "id": "A:Terminal.clipboardRead"
        });
        p.choice("Write clipboard", _ask, "Allow", {
            "id": "A:Terminal.clipboardWrite"
        });
        p.choice("Download files to this computer", _ask, "Ask", {
            "id": "A:Terminal.downloads"
        });
        p.path("Download folder", "", "Downloads", {
            "id": "A:Terminal.downloadDirectory"
        });
        p.choice("Upload files from this computer", ["Ask", "Deny"], "Ask", {
            "id": "A:Terminal.uploads"
        });
        p.toggle("Remote hosts can run script commands", false, {
            "id": "A:Terminal.sshRemoteCommands"
        });
        p.toggle("Read screen contents", false, {
            "id": "A:Terminal.allowScreenReadback"
        });
        p.section("Images");
        p.toggle("Media socket", true, {
            "id": "A:Media.enabled"
        });
        p.toggle("Media socket over SSH", true, {
            "id": "A:Media.sshForward"
        });
        p.toggle("Images from files", true, {
            "id": "A:Terminal.graphicsFileTransfer"
        });
        p.section("Program notifications", {
            "toggle": true,
            "id": "A:Notifications.enabled"
        });
        p.item("Build finished, from make");
        p.buttons("Blocked notifications", ["Add"], {
            "id": "A:Notifications.filters"
        });
        p.section("Control by other programs", {
            "toggle": true,
            "id": "A:Control.enabled"
        });
        p.toggle("Read pane text", false, {
            "id": "A:Control.allowReadText"
        });
        p.toggle("Other computers can read pane text", false, {
            "id": "A:Control.allowRemoteReadText"
        });
        p.toggle("Agents can join sessions", false, {
            "id": "A:Control.allowAdopt"
        });
        p.section("Scripts", {
            "toggle": true,
            "id": "A:Scripts.enabled"
        });
        p.toggle("Agent Fleet", true, {
            "id": "A:Scripts.packages A:Scripts.config"
        });
        p.toggle("Git status", false, {
            "id": "A:Scripts.packages A:Scripts.config"
        });
        p.toggle("Scripts can read pane text", true, {
            "id": "A:Scripts.allowReadText"
        });
        p.toggle("Scripts can start agent sessions", false, {
            "id": "A:Scripts.allowAgentSessions"
        });
        p.buttons("Package sources", ["Edit"], {
            "id": "A:Scripts.packageIndexes"
        });
        return p.sections;
    }

    // Persistent privacy redaction settings for Afterglow. FcPrivacyPage puts a live style preview
    // above these rows and the custom regular expression list (Privacy.patterns, up to 256) below them.
    function _privacy(): var {
        const p = SettingsSpec.page();
        p.section("Redaction");
        p.toggle("Start windows with redaction", false, {
            "id": "A:Privacy.enabled",
            "changed": true,
            "changedFor": "mask"
        });
        p.choice("Style", ["Block", "Blur", "Mask"], "Block", {
            "id": "A:Privacy.mode",
            "changed": "Mask",
            "changedFor": "mask"
        });
        p.field("Mask character", "•", "•", {
            "id": "A:Privacy.maskChar",
            "width": 64,
            "mono": true,
            "needs": "mask",
            "changed": "*",
            "changedFor": "mask"
        });
        p.section("Built-in rules", {
            "id": "A:Privacy.presets"
        });
        p.toggle("User name", true);
        p.toggle("Home folder", true);
        p.toggle("Email addresses", true);
        p.toggle("IP addresses", true);
        p.toggle("Tokens and keys", true);
        p.section("Scope");
        p.toggle("Window titles and tabs", true, {
            "id": "A:Privacy.redactTitles"
        });
        p.toggle("Script docks", true, {
            "id": "A:Privacy.redactChrome"
        });
        p.section("Custom patterns", {
            "id": "A:Privacy.patterns"
        });
        return p.sections;
    }

    function _effects(): var {
        const p = SettingsSpec.page();
        const none = ["None", "Bloom", "Scanlines", "Film grain"];
        p.section("Effects");
        p.list("Panes", none, 0, {
            "id": "A:Shaders.pane",
            "changed": 1
        });
        p.list("Text", none, 0, {
            "id": "A:Shaders.text"
        });
        p.list("Background", none, 0, {
            "id": "A:Shaders.background"
        });
        p.list("Cursor", ["None", "Cursor trail"], 0, {
            "id": "A:Shaders.cursor"
        });
        p.list("Window", none, 0, {
            "id": "A:Shaders.window"
        });
        p.buttons("Effect parameters", ["Edit"], {
            "id": "A:Shaders.params"
        });
        p.section("Transitions");
        p.list("Tabs", ["None", "Phosphor tabs"], 1, {
            "id": "A:Shaders.tabTransition"
        });
        p.list("Panes", ["None", "Phosphor panes"], 1, {
            "id": "A:Shaders.paneEffects"
        });
        p.list("Overview", ["None", "Phosphor overview"], 1, {
            "id": "A:Shaders.overview"
        });
        p.list("Overlays", ["None", "Overlay fade"], 1, {
            "id": "A:Shaders.overlayTransition"
        });
        p.section("Motion");
        const motion = (text, keys, curve, ms, on) => p.more(text, g => {
                if (on !== undefined)
                    g.toggle("Animation", true, {
                        "id": on
                    });
                g.curve("Curve", curve, {
                    "id": keys + "Curve"
                });
                // A spring has no duration.
                if (curve !== "Spring")
                    g.slider("Duration", 16, 5000, 10, ms, "ms", {
                        "id": keys + "Duration"
                    });
            });
        motion("Cursor", "A:Animation.cursor", "Spring", 150, "A:Animation.cursor");
        motion("Scroll", "A:Animation.scroll", "Spring", 150, "A:Animation.scroll");
        motion("Panes", "A:Animation.split", "Spring", 250, "A:Animation.splits");
        motion("Tabs", "A:Animation.tab", "Spring", 400);
        motion("Overview", "A:Animation.overview", "Spring", 450);
        motion("Overlays", "A:Animation.overlay", "Standard", 180);
        motion("Bell", "A:Animation.bell", "Spring", 150);
        p.more("Pane effects", g => {
            g.slider("Open and close duration", 16, 5000, 10, 420, "ms", {
                "id": "A:Animation.paneEffectDuration"
            });
            g.slider("Host change duration", 16, 5000, 10, 1000, "ms", {
                "id": "A:Animation.contextDuration"
            });
        });
        return p.sections;
    }

    function _sessions(): var {
        const p = SettingsSpec.page();
        p.section("Sessions");
        p.choice("When a window closes", ["End session", "Keep session running"], "End session", {
            "id": "A:Mux.onClose"
        });
        p.toggle("Session name in title", true, {
            "id": "A:Mux.sessionInTitle"
        });
        p.section("Agent session badge");
        p.field("Text", "agent", "", {
            "id": "A:Mux.agentLabel"
        });
        p.color("Color", "purple", {
            "id": "A:Mux.agentColor"
        });
        return p.sections;
    }

    function _quick(): var {
        const p = SettingsSpec.page();
        p.section("Quick terminal");
        p.link("Shortcut", "Shortcuts", {
            "id": "A:QuickTerminal.shortcut"
        });
        p.choice("Screen edge", ["Top", "Bottom"], "Top", {
            "id": "A:QuickTerminal.position"
        });
        p.slider("Height", 10, 100, 1, 40, "%", {
            "id": "A:QuickTerminal.height"
        });
        p.list("Screen", ["Primary screen", "Current screen", "DP-1", "DP-2", "HDMI-A-1"], 0, {
            "id": "A:QuickTerminal.screen"
        });
        p.list("Profile", ["None", "Work", "Demo"], 0, {
            "id": "A:QuickTerminal.profile"
        });
        p.toggle("Animation", true, {
            "id": "A:QuickTerminal.animate"
        });
        // The slider for the duration shows only for a curve that is not a spring.
        p.curve("Curve", "Spring", {
            "id": "A:QuickTerminal.curve A:QuickTerminal.duration"
        });
        return p.sections;
    }

    function _mullion(): var {
        const p = SettingsSpec.page();
        p.section("Grid", {
            "toggle": true,
            "id": "P:Editor.Snapping.GridEnabled"
        });
        p.slider("Horizontal step", 1, 50, 1, 10, "%", {
            "id": "P:Editor.Snapping.IntervalX",
            "changed": 5
        });
        p.slider("Vertical step", 1, 50, 1, 10, "%", {
            "id": "P:Editor.Snapping.IntervalY"
        });
        p.section("Moving zones");
        p.toggle("Snap to zone edges", true, {
            "id": "P:Editor.Snapping.EdgeEnabled"
        });
        p.choice("Key to bypass snapping", _modifiers, "Shift", {
            "id": "P:Editor.Snapping.OverrideModifier"
        });
        p.toggle("Fill free space on drop", true, {
            "id": "P:Editor.FillOnDrop.Enabled"
        });
        p.choice("Key to fill free space", _modifiers, "Ctrl", {
            "id": "P:Editor.FillOnDrop.Modifier"
        });
        p.section("View");
        p.slider("Background opacity", 0, 100, 1, 70, "%", {
            "id": "P:Editor.Background.Opacity"
        });
        p.link("Zone number font", "Overlays", {
            "mode": "snapping"
        });
        p.link("Mullion shortcuts", "Shortcuts");
        return p.sections;
    }
}
