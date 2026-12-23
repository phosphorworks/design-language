// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The rows of the pages that Phosphor adds. Each name, range and default is the one of the settings module of
// Phosphor. One page of that module can be on many pages here, because Facet sorts its pages by subject.
// A comment above a function names the rows that are only a plan.
QtObject {
    id: root

    readonly property var pages: ({
            "screens/Size and position": outputs("DP-1"),
            "screens/Color and HDR": _color(),
            "keyboard": _keyboard(),
            "pointer/Mouse": _mouse(),
            "pointer/Touchpad": _touchpad(),
            "pointer/Tablet and touch": _tablet(),
            "pointer/Look and focus": _pointer(),
            "gestures/Swipes and corners": _gestures(),
            "windows/Title bars": _titleBars(),
            "windows/Effects": _effects(),
            "windows/Privacy": _privacy(),
            "style/Fonts and icons": _fonts(),
            "workspaces/Behavior": _workspaces(),
            "accessibility": _accessibility(),
            "session-power/Idle and lock": _session(),
            "session-power/Startup": _startup(),
            "session-power/Environment": _environment(),
            "compatibility/XWayland and GPU": _compatibility(),
            "compatibility/Plugins": _plugins(),
            "compatibility/Configuration": _configuration()
        })

    readonly property var _refresh: ["Off", "Fullscreen", "On-demand", "Always on"]
    readonly property var _inherited: ["Inherit global", "On", "Off"]
    readonly property var cornerActions: ["None", "Toggle overview", "Next workspace", "Previous workspace", "Lock session", "Close active window"]
    readonly property var _swipe: ["None", "Switch workspace", "Toggle overview", "Pan scrolling strip"]
    readonly property var _barAction: ["None", "Maximize", "Shade / roll up", "Minimize", "Close", "Pin on all workspaces", "Lower window", "Toggle fullscreen"]

    // The page has the map and the profiles above these sections.
    function outputs(name: string): var {
        const p = SettingsSpec.page();
        p.section(name);
        p.toggle("Enable output", true);
        p.toggle("Primary", true);
        p.combo("Resolution and refresh rate", ["2560 x 1440 @ 144 Hz", "2560 x 1440 @ 120 Hz", "1920 x 1080 @ 144 Hz"], 0);
        p.numbers("Custom display mode", [["Width", 320, 16384, 16, 2560, "W"], ["Height", 200, 16384, 16, 1440, "H"], ["Refresh rate", 1, 1000, 1, 60, "Hz"]], {
            "action": "Add mode"
        });
        p.slider("Scale", 50, 300, 25, 125, "%");
        p.combo("Transform", ["Normal", "90°", "180°", "270°", "Flipped", "Flipped 90°", "Flipped 180°", "Flipped 270°"], 0);
        p.numbers("Position", [["Horizontal", -65536, 65536, 10, 1920, "X"], ["Vertical", -65536, 65536, 10, 0, "Y"]]);
        p.combo("Mirroring", ["Independent (no mirror)", "Mirror HDMI-A-1", "Mirror DP-2"], 0);
        p.combo("Per-output VRR", ["Inherit global"].concat(_refresh), 0);
        p.combo("Per-output direct scanout", _inherited, 0);
        p.combo("Per-output idle VFR", _inherited, 0);
        p.buttons("Saved configuration", ["Save to config"]);
        p.section("Display policy");
        p.combo("Variable refresh rate", _refresh, 0);
        p.toggle("Allow tearing", false);
        p.section("New monitors");
        p.combo("New monitor placement", ["Right of existing", "Left of existing", "Above existing", "Below existing", "Mirror primary"], 0);
        p.combo("New monitor scale", ["Automatic", "100%", "125%", "150%", "175%", "200%"], 0);
        p.combo("New monitor VRR", ["Inherit global"].concat(_refresh), 0);
        p.combo("New monitor HDR", _inherited, 0);
        p.section("Saved output configurations");
        p.item("DP-1, scale 1.25, transform normal");
        p.item("HDMI-A-1, scale 1, transform 90");
        return p.sections;
    }

    // The color profile and the bit depth are a plan. The app does not have them now.
    function _color(): var {
        const p = SettingsSpec.page();
        p.section("Display policy");
        p.toggle("HDR output", false);
        p.spin("SDR brightness in HDR", 80, 600, 10, 200, "nits");
        p.section("DP-1");
        p.toggle("Per-output HDR", false);
        p.spin("Per-output SDR brightness", 80, 600, 10, 200, "nits");
        p.toggle("Allow night light on DP-1", true);
        p.choice("Bit depth", ["Auto", "8 bit", "10 bit"], "Auto");
        p.section("Color profile");
        p.choice("Color accuracy", ["Standard", "Wide gamut", "ICC profile"], "Standard");
        p.field("ICC profile file", "", "/usr/share/color/icc/display.icc", {
            "disabled": true
        });
        p.buttons("Pick a profile file", ["Browse"], {
            "disabled": true
        });
        return p.sections;
    }

    function _keyboard(): var {
        const p = SettingsSpec.page();
        p.section("Keyboard");
        p.field("XKB layout", "us");
        p.field("XKB variant", "");
        p.field("XKB options", "");
        p.field("XKB model", "", "pc105");
        p.field("XKB rules", "", "evdev");
        p.combo("Layout toggle shortcut", ["None", "Alt + Shift", "Ctrl + Shift", "Super + Space", "Caps Lock"], 0);
        p.combo("Compose key", ["None", "Right Alt", "Right Super", "Menu", "Right Ctrl", "Caps Lock"], 0);
        p.toggle("Enable NumLock on startup", false);
        p.toggle("Per-window keyboard layout", false);
        p.spin("Repeat rate", 0, 200, 5, 25, "/s");
        p.spin("Repeat delay", 100, 5000, 25, 600, "ms");
        return p.sections;
    }

    function _mouse(): var {
        const p = SettingsSpec.page();
        p.section("Mouse");
        p.slider("Pointer speed", -100, 100, 5, 0, "%");
        p.combo("Acceleration profile", ["Adaptive", "Flat"], 0);
        p.toggle("Natural scrolling", false);
        p.toggle("Left-handed buttons", false);
        p.toggle("Middle-button emulation", false);
        p.slider("Scroll speed multiplier", 10, 1000, 10, 100, "%");
        p.section("Trackpoint");
        p.slider("Trackpoint speed", -100, 100, 5, 0, "%");
        p.toggle("Trackpoint natural scrolling", false);
        p.section("Per-device overrides");
        p.combo("Connected devices", ["Sample Mouse", "Sample Touchpad"], 0, {
            "action": "Override"
        });
        p.entry("Add device override", "Device name", "Add");
        p.toggle("Sample Trackball, natural scroll", true);
        return p.sections;
    }

    function _touchpad(): var {
        const p = SettingsSpec.page();
        p.section("Touchpad");
        p.toggle("Tap to click", true);
        p.toggle("Tap and drag", true);
        p.toggle("Tap drag lock", false);
        p.toggle("Natural scrolling", false);
        p.toggle("Disable while typing", true);
        p.combo("Scroll method", ["Two fingers", "Edge", "On button down", "None"], 0);
        p.combo("Click method", ["Button areas", "Clickfinger", "None"], 0);
        p.slider("Touchpad speed", -100, 100, 5, 0, "%");
        p.combo("Touchpad events", ["Always enabled", "Disable with external mouse", "Disabled"], 0);
        return p.sections;
    }

    function _tablet(): var {
        const p = SettingsSpec.page();
        p.section("Tablet");
        p.field("Tablet target output", "", "All outputs");
        p.combo("Tablet rotation", ["0 degrees", "90 degrees", "180 degrees", "270 degrees"], 0);
        p.toggle("Tablet left-handed mode", false);
        p.toggle("Tablet relative mode", false);
        p.spin("Tablet area: left edge", 0, 90, 5, 0, "%");
        p.spin("Tablet area: top edge", 0, 90, 5, 0, "%");
        p.spin("Tablet area: width", 10, 100, 5, 100, "%");
        p.spin("Tablet area: height", 10, 100, 5, 100, "%");
        p.slider("Tablet pressure gamma", 25, 400, 5, 100, "%");
        p.section("Touch");
        p.field("Touchscreen target output", "", "Automatic");
        return p.sections;
    }

    // The section Directional focus is a plan. The app does not have it now.
    function _pointer(): var {
        const p = SettingsSpec.page();
        p.section("Cursor appearance");
        p.combo("Cursor theme", ["Phosphor", "Breeze", "Adwaita"], 0);
        p.spin("Cursor size", 16, 96, 4, 24, "px");
        p.section("Visibility and rendering");
        p.toggle("Hide cursor while typing", false);
        p.spin("Hide after inactivity", 0, 600000, 500, 0, "ms");
        p.combo("Cursor rendering policy", ["Automatic (hardware when available)", "Force software cursor"], 0);
        p.toggle("Shake pointer to find", false);
        p.section("Window focus and pointer");
        p.combo("Focus policy", ["Click to focus", "Follow mouse", "Sloppy focus"], 0);
        p.toggle("Raise on click", true);
        p.toggle("Raise on focus", false);
        p.toggle("Warp pointer to focused window", false);
        p.spin("Focus-follows-mouse delay", 0, 2000, 25, 0, "ms");
        p.toggle("Middle-click paste", true);
        p.combo("Focus-stealing prevention", ["None", "Low", "Medium", "High", "Extreme"], 1);
        p.section("Directional focus");
        p.toggle("Accept edge focus handoff from terminal panes", true);
        return p.sections;
    }

    // The page has the screen edges and the hot corners above these sections.
    function _gestures(): var {
        const p = SettingsSpec.page();
        p.section("Touchpad swipes");
        p.combo("3-finger horizontal swipe", _swipe, 3);
        p.combo("3-finger vertical swipe", _swipe, 0);
        p.combo("4-finger horizontal swipe", _swipe, 1);
        p.combo("4-finger vertical swipe", _swipe, 2);
        p.slider("Swipe activation distance", 40, 400, 10, 120, "px");
        p.toggle("Invert horizontal swipe", false);
        p.toggle("Invert vertical swipe", false);
        p.section("Actions for more gestures");
        p.item("Pinch in, 4 fingers, Toggle overview");
        p.combo("Gesture", ["Pinch in", "Pinch out", "Swipe left", "Swipe right", "Swipe up", "Swipe down"], 0);
        p.spin("Number of fingers", 2, 5, 1, 4, "");
        p.combo("Action", ["Toggle overview", "Close focused window", "Toggle maximize", "Next workspace"], 0, {
            "action": "Add"
        });
        return p.sections;
    }

    // The page has the pictures of the decoration themes above these sections.
    function _titleBars(): var {
        const p = SettingsSpec.page();
        p.section("Decoration theme");
        p.toggle("Follow active color palette", true);
        p.entry("Extra decoration theme folder", "/path/to/decorations", "Add");
        p.section("Window decorations");
        p.combo("Decoration mode", ["Server-side", "Client-side", "Auto"], 0);
        p.toggle("Enable server-side decorations", true);
        p.toggle("Compact titlebars", false);
        p.spin("Titlebar height", 0, 128, 2, 36, "px");
        p.spin("Active border width", 0, 32, 1, 1, "px");
        p.spin("Inactive border width", 0, 32, 1, 1, "px");
        p.spin("Corner radius", 0, 64, 1, 14, "px");
        p.section("Titlebar buttons and actions");
        p.chips("Buttons at the left", []);
        p.chips("Buttons at the right", ["Minimize", "Maximize", "Close"]);
        p.combo("Add titlebar button", ["Minimize", "Maximize", "Close", "Pin", "Shade"], 3, {
            "first": ["Left", "Right"],
            "action": "Add"
        });
        p.combo("Double-click titlebar", _barAction, 1);
        p.combo("Middle-click titlebar", _barAction, 6);
        p.combo("Scroll up on titlebar", _barAction, 0);
        p.combo("Scroll down on titlebar", _barAction, 0);
        p.section("Window behavior");
        p.combo("Floating window placement", ["Cascade", "Smart (minimal overlap)", "Centered", "Under pointer"], 0);
        p.slider("Invisible resize border", 0, 32, 1, 8, "px");
        p.slider("Snap resistance", 0, 64, 2, 12, "px", {
            "off": true
        });
        p.slider("Dim unfocused windows", 0, 85, 5, 0, "%", {
            "off": true
        });
        p.spin("Dimming transition duration", 0, 2000, 20, 160, "ms");
        p.section("Titlebar and border colors");
        p.color("Active titlebar color");
        p.color("Inactive titlebar color");
        p.color("Active border color");
        p.color("Inactive border color");
        p.section("Shadows and surface packs");
        p.toggle("Window shadows", true);
        p.spin("Shadow radius", 0, 128, 2, 16, "px");
        p.spin("Shadow horizontal offset", -64, 64, 1, 0, "px");
        p.spin("Shadow vertical offset", -64, 64, 1, 4, "px");
        p.color("Shadow color");
        p.field("Border pack", "border");
        p.field("Shadow pack", "shadow");
        p.entry("Surface pack folder", "/path/to/surface-packs", "Add path");
        return p.sections;
    }

    function _effects(): var {
        const p = SettingsSpec.page();
        p.section("Blur");
        p.toggle("Backdrop blur", true);
        p.spin("Blur radius", 0, 64, 1, 12, "px");
        p.slider("Blur strength", 0, 100, 5, 100, "%");
        p.slider("Blur noise", 0, 25, 1, 0, "%");
        p.slider("Blur brightness", 20, 200, 5, 100, "%");
        p.slider("Blur contrast", 20, 200, 5, 100, "%");
        p.slider("Blur saturation", 0, 200, 5, 100, "%");
        p.toggle("Analytical shadows", true);
        p.section("Motion and physics");
        p.toggle("Wobbly windows", false);
        p.slider("Wobbly spring stiffness", 2, 40, 1, 15, "%");
        p.slider("Wobbly spring drag", 50, 98, 1, 80, "%");
        p.spin("Layout transition duration", 0, 2000, 20, 200, "ms");
        p.spin("Workspace switch duration", 0, 2000, 20, 250, "ms");
        p.spin("Window animation duration", 0, 2000, 20, 160, "ms");
        return p.sections;
    }

    // Phosphor has the first section now. The other sections are not in the app.
    function _privacy(): var {
        const p = SettingsSpec.page();
        p.section("Screencast privacy");
        p.item("org.keepassxc.KeePassXC");
        p.item("signal");
        p.entry("App ID", "org.example.App", "Block");
        p.section("Screen capture redaction");
        p.toggle("Redact private windows during screen capture", true);
        p.choice("Redaction appearance", ["Solid mask", "Blur", "Hide window"], "Solid mask");
        p.field("Private tags", "private, secrets");
        p.toggle("Show an indicator when screen capture starts", true);
        return p.sections;
    }

    function _fonts(): var {
        const p = SettingsSpec.page();
        p.section("Fonts");
        p.combo("Interface font", ["Inter", "Noto Sans", "IBM Plex Sans"], 0);
        p.spin("Interface size", 6, 36, 1, 10, "pt");
        p.combo("Fixed-width font", ["JetBrains Mono", "Fira Code", "Iosevka"], 0);
        p.spin("Fixed-width size", 6, 36, 1, 10, "pt");
        p.combo("Subpixel rendering", ["RGB", "BGR", "Grayscale", "Off"], 0);
        p.combo("Hinting", ["None", "Slight", "Medium", "Full"], 1);
        p.section("Icons and portal");
        p.combo("Icon theme", ["Breeze Dark", "Papirus Dark", "Adwaita"], 0);
        p.combo("Portal color scheme", ["Follow dark mode", "Dark", "Light"], 0);
        return p.sections;
    }

    function _workspaces(): var {
        const p = SettingsSpec.page();
        p.section("Workspaces", {
            "module": "phosphor",
            "source": "Phosphor"
        });
        p.toggle("Make a workspace when the last one has a window", true);
        p.spin("Number of workspaces", 1, 32, 1, 4, "", {
            "disabled": true
        });
        p.toggle("Each screen has its own workspaces", false);
        p.choice("After the last workspace", ["Stop", "Go to the first"], "Stop");
        return p.sections;
    }

    function _accessibility(): var {
        const p = SettingsSpec.page();
        p.section("Screen zoom");
        p.slider("Zoom factor", 100, 1600, 25, 100, "%");
        p.buttons("Live zoom", ["Reset live zoom"]);
        p.slider("Zoom step", 5, 400, 5, 25, "%");
        p.combo("Zoom tracking mode", ["Centered", "Proportional", "Push"], 0);
        p.toggle("Follow pointer", true);
        p.section("Color filters and motion");
        p.toggle("Invert colors", false);
        p.toggle("Grayscale filter", false);
        p.toggle("Reduced motion", false);
        return p.sections;
    }

    function _session(): var {
        const p = SettingsSpec.page();
        p.section("Screen lock and sleep");
        p.field("Lock command", "lambentctl call lock.lock", "", {
            "action": "Lock now"
        });
        p.toggle("Lock before sleep", true);
        p.section("Idle timeouts");
        p.spin("Lock after idle", 0, 86400, 30, 300, "s");
        p.spin("Turn screens off after idle", 0, 86400, 30, 600, "s");
        return p.sections;
    }

    function _startup(): var {
        const p = SettingsSpec.page();
        p.section("Startup commands");
        p.toggle("Launch XDG autostart entries", true);
        p.section("Run once on startup");
        p.item("lambent");
        p.item("wl-paste --watch cliphist store");
        p.entry("Command", "lambent", "Add");
        p.section("Run on start and reload");
        p.entry("Command", "kanshictl reload", "Add");
        return p.sections;
    }

    function _environment(): var {
        const p = SettingsSpec.page();
        p.section("Session environment");
        p.item("MOZ_ENABLE_WAYLAND = 1");
        p.item("SDL_VIDEODRIVER = wayland");
        p.field("Name", "", "QT_SCALE_FACTOR");
        p.entry("Value", "1", "Set");
        return p.sections;
    }

    function _compatibility(): var {
        const p = SettingsSpec.page();
        p.section("XWayland compatibility");
        p.note("info", "Restart the Phosphor session to start or stop XWayland.");
        p.toggle("Enable rootless XWayland", true);
        p.combo("X11 scaling mode", ["App-scaled (HiDPI)", "Compositor-scaled", "Unscaled (zero-scaling)"], 0);
        p.section("GPU and rendering compatibility");
        p.combo("Primary GPU device", ["Automatic", "AMD Radeon RX 7800 XT", "Intel UHD 770"], 0);
        p.toggle("Direct scanout", true);
        p.toggle("Explicit GPU synchronization", true);
        p.toggle("Variable frame rate when idle", false);
        return p.sections;
    }

    // The section Luau API v2 hooks is a plan. The app calls each hook and has no switch for it now.
    function _plugins(): var {
        const p = SettingsSpec.page();
        p.section("Luau plugin host");
        p.toggle("Enable Luau plugins", true);
        p.spin("Watchdog timeout", 10, 5000, 10, 100, "ms");
        p.spin("Memory limit", 1, 256, 4, 16, "MiB");
        p.section("Search paths");
        p.item("/usr/share/phosphor/plugins");
        p.entry("Plugin folder", "/path/to/phosphor/plugins", "Add");
        p.section("Disabled plugins and live status");
        p.toggle("Window tags", true);
        p.toggle("Focus history", false);
        p.entry("Plugin ID", "plugin-id", "Disable");
        p.buttons("Live plugins", ["Reload plugins"]);
        p.section("Luau API v2 hooks");
        p.toggle("Output profile and tag hooks", true);
        p.toggle("Tab group and scratchpad hooks", true);
        p.toggle("Window rule match hook", true);
        return p.sections;
    }

    // The JSON Schema row is a plan. The app gives the schema only over IPC now.
    function _configuration(): var {
        const p = SettingsSpec.page();
        p.section("Configuration management");
        p.toggle("Live file-watcher reload", true);
        p.buttons("Validate configuration", ["Validate"]);
        p.buttons("Import or export JSON", ["Export...", "Import..."]);
        p.buttons("JSON Schema", ["Export"]);
        return p.sections;
    }
}
