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
            "terminal-effects": _effects(),
            "terminal-sessions": _sessions(),
            "terminal-quick": _quick(),
            "editor": _mullion()
        })

    readonly property var _modifiers: ["Shift", "Ctrl", "Alt", "Meta"]
    readonly property var _fonts: ["As the desktop", "JetBrains Mono", "Fira Code", "Iosevka"]
    readonly property var _ask: ["Allow", "Ask", "Deny"]

    function _font(): var {
        const p = SettingsSpec.page();
        p.section("Font");
        p.list("Font", _fonts, 0, {
            "id": "A:Font.family",
            "changed": 1
        });
        p.slider("Size", 3, 96, 1, 3, "pt", {
            "off": "As the desktop",
            "id": "A:Font.size",
            "changed": 12
        });
        p.toggle("Ligatures", true, {
            "id": "A:Font.features"
        });
        p.more("Weight and shape", g => {
            g.slider("Weight of the text", 100, 900, 100, 400, "", {
                "id": "A:Font.weight"
            });
            g.slider("Weight of bold text", 100, 900, 100, 700, "", {
                "id": "A:Font.boldWeight"
            });
            g.slider("Width of a letter", 50, 200, 5, 100, "%", {
                "id": "A:Font.width"
            });
            g.slider("Slant of italic text", -90, 90, 1, -11, "°", {
                "id": "A:Font.italicSlant"
            });
        });
        p.more("Other fonts", g => {
            g.list("Bold text", ["As the text"].concat(_fonts.slice(1)), 0, {
                "id": "A:Font.boldFamily"
            });
            g.list("Italic text", ["As the text"].concat(_fonts.slice(1)), 0, {
                "id": "A:Font.italicFamily"
            });
            g.list("Bold italic text", ["As the text"].concat(_fonts.slice(1)), 0, {
                "id": "A:Font.boldItalicFamily"
            });
            g.buttons("Symbols", ["Add"], {
                "id": "A:Font.symbolMap"
            });
            g.buttons("Missing characters", ["Add"], {
                "id": "A:Font.fallbackFamilies"
            });
        });
        p.section("Drawing");
        p.slider("Height of a cell", 50, 300, 5, 100, "%", {
            "id": "A:Font.cellHeight"
        });
        p.slider("Width of a cell", 50, 300, 5, 100, "%", {
            "id": "A:Font.cellWidth"
        });
        p.list("Smooth edges", ["As the desktop", "Gray", "RGB", "BGR", "Off"], 0, {
            "id": "A:Font.antialiasing"
        });
        p.choice("Hinting", ["As the desktop", "Off", "Light", "Full"], "As the desktop", {
            "id": "A:Font.hinting"
        });
        p.slider("Weight of light text", 50, 300, 5, 100, "%", {
            "id": "A:Font.gamma"
        });
        p.numbers("Step of the text size", [["Step", 1, 12, 1, 1, "pt"]], {
            "id": "A:Font.sizeStep"
        });
        return p.sections;
    }

    function _colors(): var {
        const p = SettingsSpec.page();
        p.section("Theme");
        p.list("Theme", ["As the desktop", "Phosphor Dark", "Phosphor Light", "Ember"], 0, {
            "id": "A:Colors.theme",
            "changed": 3
        });
        p.choice("Dark mode", ["As the desktop", "As the theme", "On", "Off"], "As the theme", {
            "id": "A:Window.colorScheme"
        });
        p.slider("Smallest contrast", 1, 21, 0.5, 1, "", {
            "id": "A:Colors.minimumContrast",
            "off": "Off",
            "decimals": 1
        });
        p.toggle("Bright colors for bold text", false, {
            "id": "A:Colors.boldIsBright"
        });
        p.more("Own colors", g => {
            g.color("Text", undefined, {
                "id": "A:Colors.foreground"
            });
            g.color("Background", undefined, {
                "id": "A:Colors.background"
            });
            g.color("Cursor", undefined, {
                "id": "A:Colors.cursor"
            });
            g.color("Text below the cursor", undefined, {
                "id": "A:Colors.cursorText"
            });
            g.color("Selection", undefined, {
                "id": "A:Colors.selectionBackground"
            });
            g.color("Selected text", undefined, {
                "id": "A:Colors.selectionForeground"
            });
            g.color("Search result", undefined, {
                "id": "A:Colors.searchMatch"
            });
            g.color("Current search result", undefined, {
                "id": "A:Colors.searchCurrentMatch"
            });
            g.color("Text of a search result", undefined, {
                "id": "A:Colors.searchMatchText"
            });
            g.buttons("The 16 colors of programs", ["Change"], {
                "id": "A:Colors.palette"
            });
        });
        return p.sections;
    }

    function _window(): var {
        const p = SettingsSpec.page();
        p.section("Window");
        p.slider("Opacity of the background", 5, 100, 1, 100, "%", {
            "id": "A:Window.backgroundOpacity",
            "changed": 90
        });
        p.toggle("Blur", false, {
            "id": "A:Window.blur",
            "disabled": true
        });
        p.toggle("Title bar", true, {
            "id": "A:Window.decorations"
        });
        p.slider("Space around the text", 0, 200, 1, 6, "px", {
            "id": "A:Window.padding"
        });
        p.toggle("Equal space at opposite edges", false, {
            "id": "A:Window.balancePadding"
        });
        p.section("Tabs and panes");
        p.choice("Tab bar", ["Automatic", "Always", "Never"], "Automatic", {
            "id": "A:Window.tabBar"
        });
        p.slider("Height of the tab bar", 20, 64, 1, 38, "px", {
            "id": "A:Window.tabBarHeight"
        });
        p.toggle("Names of the panes", false, {
            "id": "A:Window.paneTitles"
        });
        p.slider("Frame of the active pane", 0, 20, 1, 2, "px", {
            "id": "A:Window.focusFrameWidth",
            "off": "Off"
        });
        p.slider("Fade of the other panes", 0, 100, 1, 0, "%", {
            "id": "A:Colors.unfocusedDim",
            "off": "As the theme"
        });
        p.more("Colors and popups", g => {
            g.color("Frame of the active pane", undefined, {
                "id": "A:Colors.focusFrame"
            });
            g.color("Line between panes", undefined, {
                "id": "A:Colors.divider"
            });
            g.choice("Corners of a popup", ["Round", "Square"], "Round", {
                "id": "A:Window.popupCorners"
            });
            g.color("Border of a popup", undefined, {
                "id": "A:Colors.popupBorder"
            });
            g.slider("Shade around a popup", 0, 100, 1, 35, "%", {
                "id": "A:Colors.popupDim",
                "off": "Off"
            });
        });
        p.section("Scrollbar");
        p.choice("Scrollbar", ["Automatic", "Always", "Never"], "Automatic", {
            "id": "A:Window.scrollbar"
        });
        p.slider("Width of the scrollbar", 4, 48, 1, 12, "px", {
            "id": "A:Window.scrollbarWidth"
        });
        p.slider("Delay before it goes away", 0, 60, 0.1, 1.2, "s", {
            "id": "A:Window.scrollbarHideDelay",
            "decimals": 1
        });
        p.section("New windows");
        p.choice("A new window opens", ["Normal", "Maximized", "Fullscreen"], "Normal", {
            "id": "A:Window.startMode"
        });
        p.numbers("Size", [["Columns", 10, 1000, 1, 100, "columns"], ["Rows", 4, 500, 1, 30, "rows"]], {
            "id": "A:Window.initialColumns A:Window.initialRows"
        });
        p.list("Folder", ["As the current pane", "Home", "Select a folder…"], 0, {
            "id": "A:Window.workingDirectory"
        });
        p.list("Profile", ["None", "Work", "Demo"], 0, {
            "id": "A:Window.profile",
            "action": "Edit profiles"
        });
        p.toggle("Windows come back after a login", false, {
            "id": "A:Window.restoreAfterLogout"
        });
        p.numbers("Lines that come back", [["Lines", 0, 1000000, 1000, 10000, "lines"]], {
            "id": "A:Window.restoreScrollback",
            "disabled": true
        });
        return p.sections;
    }

    function _behavior(): var {
        const p = SettingsSpec.page();
        p.section("Shell");
        p.list("Shell", ["From the account", "bash", "fish", "zsh", "Command…"], 0, {
            "id": "A:Terminal.shell"
        });
        p.numbers("History", [["Lines", 0, 1000000, 1000, 10000, "lines"]], {
            "id": "A:Terminal.scrollback"
        });
        p.toggle("Shell integration", true, {
            "id": "A:Terminal.shellIntegration"
        });
        p.toggle("SSH integration", true, {
            "id": "A:Terminal.sshIntegration"
        });
        p.choice("Terminal type on a new host", ["Install", "Use a known type"], "Install", {
            "id": "A:Terminal.sshTerminfo"
        });
        p.field("Name of the terminal type", "xterm-256color", "", {
            "id": "A:Terminal.term"
        });
        p.field("Pager", "less -R", "", {
            "id": "A:Terminal.pager"
        });
        p.section("Cursor and text");
        p.choice("Cursor", ["Block", "Line below", "Bar"], "Block", {
            "id": "A:Terminal.cursorShape"
        });
        p.toggle("Blinking cursor", true, {
            "id": "A:Terminal.cursorBlink"
        });
        p.more("Speed of the blinking", g => {
            g.slider("Cursor", 100, 5000, 10, 530, "ms", {
                "id": "A:Terminal.cursorBlinkInterval"
            });
            g.slider("Text", 100, 5000, 10, 500, "ms", {
                "id": "A:Terminal.textBlinkInterval"
            });
        });
        p.choice("Direction of the text", ["Off", "Automatic", "Left to right", "Right to left"], "Off", {
            "id": "A:Terminal.bidi"
        });
        p.toggle("Wide East Asian characters", false, {
            "id": "A:Terminal.ambiguousWide"
        });
        p.section("Scroll, copy and close");
        p.toggle("Scroll down after input", true, {
            "id": "A:Terminal.scrollOnInput"
        });
        p.toggle("Scroll down after new text", false, {
            "id": "A:Terminal.scrollOnOutput"
        });
        p.choice("Copy a selection", ["To the selection", "To the clipboard", "Off"], "To the selection", {
            "id": "A:Terminal.copyOnSelect"
        });
        p.toggle("Question before a program closes", true, {
            "id": "A:Terminal.confirmClose"
        });
        p.toggle("Question before a paste with more than one line", true, {
            "id": "A:Terminal.confirmUnsafePaste"
        });
        p.numbers("Notification after silence", [["Time", 1, 86400, 1, 10, "s"]], {
            "id": "A:Terminal.silenceSeconds"
        });
        p.section("Bell");
        p.list("Bell", ["As the desktop", "Mark the window", "Flash", "Mark and flash", "Off"], 1, {
            "id": "A:Terminal.bell"
        });
        p.path("Sound", "", "No sound", {
            "id": "A:Terminal.bellSound"
        });
        p.more("Flash and interval", g => {
            g.color("Color of the flash", undefined, {
                "id": "A:Colors.visualBell"
            });
            g.slider("Opacity of the flash", 0, 100, 1, 18, "%", {
                "id": "A:Colors.visualBellIntensity"
            });
            g.slider("Shortest time between two sounds", 0, 10000, 50, 250, "ms", {
                "id": "A:Terminal.bellSoundInterval"
            });
        });
        p.section("Variables", {
            "id": "A:Terminal.env"
        });
        p.item("EDITOR = nano");
        p.buttons("New variable", ["Add"], {
            "id": "A:Terminal.env"
        });
        return p.sections;
    }

    function _mouse(): var {
        const p = SettingsSpec.page();
        p.section("Mouse");
        p.choice("Right click", ["Menu", "Paste", "Copy or paste", "Extend"], "Menu", {
            "id": "A:Mouse.rightClick"
        });
        p.choice("Middle click pastes", ["The selection", "The clipboard", "Nothing"], "The selection", {
            "id": "A:Mouse.middleClick"
        });
        p.toggle("Click moves the cursor", true, {
            "id": "A:Mouse.clickMovesCursor"
        });
        p.toggle("Drag of the selected text", false, {
            "id": "A:Mouse.dragSelection"
        });
        p.toggle("Hidden pointer while you type", false, {
            "id": "A:Terminal.hideMouseWhileTyping",
            "module": "plasmazones"
        });
        p.choice("Right click on the output of a command", ["Opens the pager", "Selects it", "No action"], "Opens the pager", {
            "id": "A:Mouse.commandOutputClick"
        });
        p.triggers("Key for this click", [["Ctrl", "Shift"]], {
            "id": "A:Mouse.commandOutputModifier"
        });
        p.field("Characters that end a word", "`\"'│|:;,()[]{}<>", "", {
            "id": "A:Terminal.wordSeparators"
        });
        p.section("Scroll");
        p.slider("One step of the wheel", 1, 50, 1, 3, "lines", {
            "id": "A:Terminal.scrollLines"
        });
        p.slider("Speed on a touchpad", -1000, 1000, 10, 100, "%", {
            "id": "A:Mouse.touchScrollMultiplier"
        });
        p.slider("Glide after the fingers lift", 0, 100, 1, 96, "%", {
            "id": "A:Mouse.momentumScroll",
            "off": "Off"
        });
        p.section("Links");
        p.toggle("Web addresses", true, {
            "id": "A:Links.detectUrls"
        });
        p.toggle("File paths", true, {
            "id": "A:Links.detectPaths"
        });
        p.list("Key to open a link", ["Ctrl", "Shift", "Alt", "Meta", "None"], 0, {
            "id": "A:Links.modifier"
        });
        p.list("Links open in", ["As the desktop", "Firefox", "Command…"], 0, {
            "id": "A:Links.openWith"
        });
        p.list("Files open in", ["As the desktop", "Kate", "Command…"], 0, {
            "id": "A:Links.openFilesWith"
        });
        p.list("Search on the web", ["DuckDuckGo", "Startpage", "Own address…"], 0, {
            "id": "A:Links.searchUrl"
        });
        p.chips("Links that open directly", ["http", "https", "mailto", "ftp", "file"], {
            "id": "A:Links.schemes"
        });
        p.more("Hints", g => {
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
        p.choice("Read the clipboard", _ask, "Ask", {
            "id": "A:Terminal.clipboardRead"
        });
        p.choice("Write the clipboard", _ask, "Allow", {
            "id": "A:Terminal.clipboardWrite"
        });
        p.choice("Send a file to this computer", _ask, "Ask", {
            "id": "A:Terminal.downloads"
        });
        p.path("Folder for these files", "", "Downloads", {
            "id": "A:Terminal.downloadDirectory"
        });
        p.choice("Get a file from this computer", ["Ask", "Deny"], "Ask", {
            "id": "A:Terminal.uploads"
        });
        p.toggle("Commands on a different host", false, {
            "id": "A:Terminal.sshRemoteCommands"
        });
        p.toggle("A program reads the screen back", false, {
            "id": "A:Terminal.allowScreenReadback"
        });
        p.section("Images");
        p.toggle("Images in the terminal", true, {
            "id": "A:Media.enabled"
        });
        p.toggle("Images over SSH", true, {
            "id": "A:Media.sshForward"
        });
        p.toggle("Images from files", true, {
            "id": "A:Terminal.graphicsFileTransfer"
        });
        p.section("Notifications from programs", {
            "toggle": true,
            "id": "A:Notifications.enabled"
        });
        p.item("Build finished, from make");
        p.buttons("Notifications that do not show", ["Add"], {
            "id": "A:Notifications.filters"
        });
        p.section("Control by other programs", {
            "toggle": true,
            "id": "A:Control.enabled"
        });
        p.toggle("Text of the panes", false, {
            "id": "A:Control.allowReadText"
        });
        p.toggle("Text of the panes from a different computer", false, {
            "id": "A:Control.allowRemoteReadText"
        });
        p.toggle("Agents in your sessions", false, {
            "id": "A:Control.allowAdopt"
        });
        p.section("Private text", {
            "toggle": false,
            "id": "A:Privacy.enabled"
        });
        p.choice("Style", ["Block", "Blur", "Mask"], "Block", {
            "id": "A:Privacy.mode A:Privacy.maskChar"
        });
        p.chips("Kinds of text", ["User name", "Home", "Email", "IP", "Tokens"], {
            "id": "A:Privacy.presets"
        });
        p.buttons("Own patterns", ["Add"], {
            "id": "A:Privacy.patterns"
        });
        p.toggle("Private titles and tabs", true, {
            "id": "A:Privacy.redactTitles"
        });
        p.toggle("Private script docks", true, {
            "id": "A:Privacy.redactChrome"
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
        p.toggle("Text of the panes for scripts", true, {
            "id": "A:Scripts.allowReadText"
        });
        p.toggle("Agent sessions from scripts", false, {
            "id": "A:Scripts.allowAgentSessions"
        });
        p.buttons("Sources of packages", ["Edit"], {
            "id": "A:Scripts.packageIndexes"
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
        p.buttons("Parameters of the effects", ["Edit"], {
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
        p.more("Effects of the panes", g => {
            g.slider("Duration of open and close", 16, 5000, 10, 420, "ms", {
                "id": "A:Animation.paneEffectDuration"
            });
            g.slider("Duration of a change of the host", 16, 5000, 10, 1000, "ms", {
                "id": "A:Animation.contextDuration"
            });
        });
        return p.sections;
    }

    function _sessions(): var {
        const p = SettingsSpec.page();
        p.section("Sessions");
        p.choice("A session after its window closes", ["Ends", "Goes on"], "Ends", {
            "id": "A:Mux.onClose"
        });
        p.toggle("Name of the session in the title", true, {
            "id": "A:Mux.sessionInTitle"
        });
        p.section("Badge of an agent session");
        p.field("Text", "agent", "", {
            "id": "A:Mux.agentLabel"
        });
        p.color("Color", undefined, {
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
        p.choice("Edge of the screen", ["Top", "Bottom"], "Top", {
            "id": "A:QuickTerminal.position"
        });
        p.slider("Height", 10, 100, 1, 40, "%", {
            "id": "A:QuickTerminal.height"
        });
        p.list("Screen", ["Primary screen", "Screen of the pointer", "DP-1", "DP-2", "HDMI-A-1"], 0, {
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
        p.section("Moving a zone");
        p.toggle("Edges of the other zones attract", true, {
            "id": "P:Editor.Snapping.EdgeEnabled"
        });
        p.choice("Key to move freely", _modifiers, "Shift", {
            "id": "P:Editor.Snapping.OverrideModifier"
        });
        p.toggle("A zone fills the free space on a drop", true, {
            "id": "P:Editor.FillOnDrop.Enabled"
        });
        p.choice("Key to fill the free space", _modifiers, "Ctrl", {
            "id": "P:Editor.FillOnDrop.Modifier"
        });
        p.section("View");
        p.slider("Opacity of the background", 0, 100, 1, 70, "%", {
            "id": "P:Editor.Background.Opacity"
        });
        p.link("Font of the numbers", "Overlays", {
            "mode": "snapping"
        });
        p.link("Shortcuts of Mullion", "Shortcuts");
        return p.sections;
    }
}
