// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The rows of the placement pages and of the pages that PlasmaZones and Mullion add. Each name, range and default is
// the one of the settings app, so that a decision about a setting uses the real setting. When a setting changes in
// the app, change it here.
QtObject {
    id: root

    readonly property var pages: ({
            "general": _general(),
            "snapping-general": _snappingGeneral(),
            "snapping-overlay": _snappingOverlay(),
            "snapping-selector": _snappingSelector(),
            "snapping-windows": _snappingWindows(),
            "tiling-general": _tilingGeneral(),
            "tiling-windows": _tilingWindows(),
            "scrolling-general": _scrollingGeneral(),
            "scrolling-columns": _scrollingColumns(),
            "scrolling-tabs": _scrollingTabs(),
            "scrolling-windows": _scrollingWindows(),
            "scrolling-selector": _scrollingSelector(),
            "workspaces/Behavior": _workspaces(),
            "gestures/Placement": _gestures(),
            "windows/Look": _windows(),
            "overlays/Look": _overlays(),
            "animations-general": _animations(),
            "shortcuts/Quick slots": _quickSlots(),
            "editor": _editor()
        })

    readonly property var _sticky: ["Treat as normal", "Restore only", "Ignore all"]
    readonly property var _modifiers: ["None", "Shift", "Ctrl", "Alt", "Meta"]
    readonly property var _scope: ["Tiled and snapped windows", "All normal windows", "All windows"]

    function _windowFilter(p: var, width: int, height: int): void {
        p.slider("Minimum window width", 0, 2000, 10, width, "px", {
            "off": true
        });
        p.slider("Minimum window height", 0, 2000, 10, height, "px", {
            "off": true
        });
    }

    function _general(): var {
        const p = SettingsSpec.page();
        p.section("On-Screen Display");
        p.toggle("Displays", true);
        p.toggle("Layout switch OSD", true);
        p.toggle("Desktop switch OSD", true);
        p.toggle("Keyboard navigation OSD", true);
        p.combo("Overlay style", ["Full zone highlight", "Compact preview"], 0);
        p.section("Rendering", {
            "module": "plasmazones",
            "source": "PlasmaZones"
        });
        p.note("info", "Rendering changes take effect the next time the daemon starts.");
        p.combo("Rendering device", ["Automatic", "AMD Radeon RX 7800 XT", "Intel UHD 770"], 0);
        p.section("Shader Effects");
        p.slider("Frame rate", 30, 144, 1, 60, "fps");
        p.section("Audio Spectrum");
        p.toggle("Audio spectrum", true, {
            "modified": true
        });
        p.slider("Spectrum bars", 16, 256, 2, 64, "");
        p.section("Audio Analysis");
        p.slider("Noise reduction", 0, 100, 1, 77, "%");
        p.slider("Extra smoothing", 0, 95, 1, 50, "%");
        p.toggle("Automatic gain", true);
        p.slider("Sensitivity", 10, 500, 1, 100, "%", {
            "disabled": true
        });
        p.slider("Lowest frequency", 20, 500, 1, 50, "Hz");
        p.slider("Highest frequency", 1000, 20000, 1, 10000, "Hz");
        p.combo("Channels", ["Stereo", "Mono (average)", "Mono (left)", "Mono (right)"], 0);
        p.toggle("Reverse bar order", false);
        p.toggle("Monstercat filter", false);
        p.toggle("Wave filter", false);
        p.field("Audio source", "auto");
        p.section("Layout assignment");
        p.toggle("Don't assign a layout by default", false);
        p.combo("Layout switches", ["Remember", "This session only"], 0);
        p.section("Window filtering");
        _windowFilter(p, 200, 150);
        p.section("Configuration");
        p.buttons("Backup", ["Export Settings"]);
        p.buttons("Restore", ["Import Settings"]);
        p.buttons("Reset", ["Reset to Defaults"]);
        return p.sections;
    }

    function _zoneSpan(p: var): void {
        p.section("Zone span", {
            "toggle": true
        });
        p.triggers("Span modifier", [["Ctrl"]]);
        p.toggle("Toggle mode", false);
        p.slider("Release grace period", 0, 1000, 10, 150, "ms", {
            "off": true
        });
        p.slider("Edge threshold", 5, 500, 1, 20, "px");
    }

    function _snappingHandling(p: var): void {
        p.section("Window handling");
        p.toggle("Re-snap on resolution change", true);
        p.toggle("Open new windows in the last-used zone", false);
        p.toggle("Auto-assign new windows for all layouts", false);
        p.combo("Overflow behavior", ["Leave on this screen", "Move to the next screen", "Move to the next desktop", "Move to the next screen, then desktop"], 0);
        p.toggle("Show the moved window", false, {
            "disabled": true
        });
        p.toggle("Restore size on unsnap", true);
        p.toggle("Restore windows to their previous zone", true);
        p.toggle("Restore unsnapped windows to their previous position and size", true);
        p.toggle("Keep floating windows above", false);
        p.toggle("Unfloat to a zone when there is no previous zone", false);
        p.combo("Sticky windows", _sticky, 0);
        p.section("Focus");
        p.toggle("Focus new windows", false);
        p.toggle("Focus follows mouse", false);
    }

    function _snappingGeneral(): var {
        const p = SettingsSpec.page();
        p.section("", {
            "variant": "message"
        });
        p.note("warning", "The daemon is not running. Changes apply when it starts.", "Start");
        p.section("Snapping");
        p.toggle("Show zones on every drag", false);
        p.triggers("Hold to show zones", [["Alt"]]);
        p.slider("Release grace period", 0, 1000, 10, 150, "ms", {
            "off": true,
            "changed": 300
        });
        p.toggle("Snap Assist", true);
        p.toggle("Always show after snapping", true);
        _zoneSpan(p);
        _snappingHandling(p);
        return p.sections;
    }

    function _snappingOverlay(): var {
        const p = SettingsSpec.page();
        p.section("Triggers");
        p.toggle("Activate on every drag", false);
        p.triggers("Hold to activate", [["Alt"]]);
        p.toggle("Toggle mode", false);
        p.slider("Release grace period", 0, 1000, 10, 150, "ms", {
            "off": true
        });
        _zoneSpan(p);
        p.section("Display");
        p.toggle("Show zones on all monitors", false);
        p.toggle("Filter by aspect ratio", true);
        return p.sections;
    }

    function _previewSize(p: var): void {
        p.section("Preview size", {
            "monitor": true
        });
        p.choice("Size", ["Auto", "Small", "Medium", "Large", "Custom"], "Auto");
        p.slider("Custom size", 80, 400, 10, 180, "px", {
            "disabled": true
        });
    }

    function _snappingSelector(): var {
        const p = SettingsSpec.page();
        p.section("Zone selector");
        p.toggle("Zone selector popup", true);
        p.section("Position and trigger", {
            "monitor": true
        });
        p.position("Position", 1);
        p.slider("Trigger distance", 10, 200, 10, 50, "px");
        p.section("Layout arrangement", {
            "monitor": true
        });
        p.combo("Arrangement", ["Grid", "Horizontal", "Vertical"], 0);
        p.slider("Grid columns", 1, 10, 1, 5, "");
        p.slider("Max visible rows", 1, 10, 1, 4, "");
        _previewSize(p);
        return p.sections;
    }

    function _scrollingSelector(): var {
        const p = SettingsSpec.page();
        p.section("Strip selector");
        p.toggle("Strip selector popup", true);
        p.section("Position and trigger", {
            "monitor": true
        });
        p.position("Position", 1);
        p.slider("Trigger distance", 10, 200, 10, 50, "px");
        _previewSize(p);
        return p.sections;
    }

    function _snappingWindows(): var {
        const p = SettingsSpec.page();
        p.section("Snap Assist", {
            "toggle": true
        });
        p.toggle("Always show after snapping", true);
        p.triggers("Hold to enable", [["Middle"]], {
            "disabled": true
        });
        p.slider("Release grace period", 0, 1000, 10, 150, "ms", {
            "off": true,
            "disabled": true
        });
        _snappingHandling(p);
        return p.sections;
    }

    function _tilingHandling(p: var): void {
        p.section("Window handling");
        p.combo("New window placement", ["After existing", "After focused", "As main window"], 0);
        p.toggle("Respect minimum size", true);
        p.toggle("Smart gaps", true);
        p.toggle("Restore untiled windows to their previous position and size", true);
        p.toggle("Keep floating windows above", false);
        p.combo("Sticky windows", _sticky, 0);
        p.combo("Drag behavior", ["Float on drag", "Reorder on drag"], 0);
        p.combo("Overflow behavior", ["Float excess", "Unlimited", "Move to the next screen", "Move to the next desktop", "Move to the next screen, then desktop"], 0);
        p.toggle("Show the moved window", false, {
            "disabled": true
        });
        p.section("Focus");
        p.toggle("Focus new windows", true);
        p.toggle("Focus follows mouse", false);
    }

    // The page has the picture, the algorithm and its parameters above these sections.
    function _tilingGeneral(): var {
        const p = SettingsSpec.page();
        _tilingHandling(p);
        return p.sections;
    }

    function _tilingWindows(): var {
        const p = SettingsSpec.page();
        p.section("Triggers");
        p.toggle("Always re-insert on drag", false);
        p.triggers("Hold to re-insert into stack", [["Alt"]]);
        p.toggle("Toggle mode", false);
        p.slider("Release grace period", 0, 1000, 10, 150, "ms", {
            "off": true
        });
        _tilingHandling(p);
        return p.sections;
    }

    function _defaultWidth(p: var): void {
        p.combo("Default width", ["Proportion of the strip", "Fixed width", "Window decides", "Preset width"], 0);
        p.slider("Proportion of the strip", 5, 100, 1, 50, "%");
    }

    function _stripDirection(p: var): void {
        p.section("Strip direction", {
            "monitor": true
        });
        p.combo("Direction", ["Match the screen shape", "Side to side", "Top to bottom"], 0);
    }

    function _scrollingHandling(p: var): void {
        p.section("Window handling");
        p.combo("New window placement", ["Right of the focused column", "Left of the focused column", "Start of the strip", "End of the strip", "Into the focused column"], 0);
        p.toggle("Group windows of the same application as tabs", false);
        p.toggle("Smart gaps", false);
        p.toggle("Respect minimum size", true);
        p.toggle("Center short columns", false);
        p.toggle("Restore columns on login", true);
        p.toggle("Restore floated windows to their previous position and size", true);
        p.toggle("Keep floating windows above", false);
        p.combo("Sticky windows", _sticky, 0);
        p.slider("Width adjustment step", 1, 50, 1, 10, "%");
        p.slider("Height adjustment step", 1, 50, 1, 10, "%");
        p.slider("View scroll step", 1, 50, 1, 25, "%");
        _stripDirection(p);
        p.section("Focus and view");
        p.combo("Center the focused column", ["Never", "Always", "On overflow"], 0);
        p.toggle("Center a lone column", false);
        p.toggle("Crop columns at the screen edge", true);
        p.toggle("Focus new windows", true);
        p.toggle("Focus follows mouse", false);
        p.slider("Limit how far the strip scrolls", 0, 100, 1, 100, "%", {
            "disabled": true
        });
        p.toggle("Scroll the strip with the mouse wheel", true);
        p.triggers("Scroll key for column focus", [["Meta"]]);
        p.triggers("Scroll key for the view", [["Meta", "Shift"]]);
        p.toggle("Invert wheel direction", false);
    }

    function _scrollingGeneral(): var {
        const p = SettingsSpec.page();
        p.section("Scrolling", {
            "monitor": true
        });
        _defaultWidth(p);
        p.section("Tabs");
        p.toggle("Show the tab indicator", true);
        p.combo("Style", ["Titled chips", "Segment bar"], 1);
        p.combo("Position", ["Left of the column", "Right of the column", "Above the column", "Below the column"], 0);
        _scrollingHandling(p);
        return p.sections;
    }

    function _scrollingColumns(): var {
        const p = SettingsSpec.page();
        p.section("New columns", {
            "monitor": true
        });
        _defaultWidth(p);
        p.combo("Open new columns as", ["Normal", "Tabbed"], 0);
        p.combo("Default height", ["Share the column evenly", "Fixed height", "Preset height", "Window decides"], 0);
        p.section("Width and height presets");
        p.chips("Column widths", ["33%", "50%", "67%", "75%", "100%"]);
        p.spin("Add a width", 1, 100, 5, 25, "%", {
            "action": "Add"
        });
        p.chips("Window heights", ["33%", "50%", "67%", "75%", "100%"]);
        p.spin("Add a height", 1, 100, 5, 25, "%", {
            "action": "Add"
        });
        return p.sections;
    }

    function _scrollingTabs(): var {
        const p = SettingsSpec.page();
        p.section("Tab indicator");
        p.toggle("Show the tab indicator", true);
        p.toggle("Hide it for a single window", false);
        p.combo("Style", ["Titled chips", "Segment bar"], 1);
        p.combo("Position", ["Left of the column", "Right of the column", "Above the column", "Below the column"], 0);
        p.buttons("Font", ["System font, Bold"], {
            "disabled": true
        });
        p.section("Size and spacing");
        p.toggle("Make room inside the column", false);
        p.slider("Gap", -64, 64, 1, 2, "px");
        p.slider("Thickness", 1, 64, 1, 4, "px");
        p.slider("Length", 5, 100, 5, 50, "%");
        p.slider("Gap between tabs", 0, 64, 1, 0, "px");
        p.toggle("Fully rounded tabs", false);
        p.slider("Corner radius", 0, 64, 1, 0, "px");
        p.section("Colors");
        p.color("Active tab");
        p.color("Inactive tabs");
        p.color("Urgent tab");
        return p.sections;
    }

    function _scrollingWindows(): var {
        const p = SettingsSpec.page();
        p.section("Triggers");
        p.toggle("Always re-insert on drag", false);
        p.triggers("Hold to re-insert into strip", [["Alt"]]);
        p.toggle("Toggle mode", false);
        p.slider("Release grace period", 0, 1000, 10, 150, "ms", {
            "off": true
        });
        p.toggle("Link columns on side drop", true);
        p.section("Edge auto-scroll", {
            "toggle": true
        });
        p.slider("Trigger width", 1, 300, 5, 30, "px");
        p.slider("Start delay", 0, 2000, 10, 100, "ms");
        p.slider("Maximum speed", 50, 10000, 50, 1500, "px/s");
        p.section("Drop indicator", {
            "toggle": true
        });
        p.color("Fill color");
        p.slider("Fill opacity", 0, 100, 1, 25, "%");
        p.color("Border color");
        p.slider("Border width", 0, 10, 1, 2, "px");
        p.slider("Corner radius", 0, 50, 1, 8, "px");
        _scrollingHandling(p);
        return p.sections;
    }

    function _workspaces(): var {
        const p = SettingsSpec.page();
        p.section("", {
            "variant": "limit"
        });
        p.note("warning", "Workspace limit reached. New workspaces cannot be added until one is removed.");
        p.section("Behavior");
        p.toggle("Workspace hint", true);
        p.toggle("Fullscreen windows get their own workspace", false);
        p.toggle("Borderless windows get their own workspace", false);
        p.toggle("Maximized windows get their own workspace", false);
        return p.sections;
    }

    function _gestures(): var {
        const p = SettingsSpec.page();
        p.section("", {
            "variant": "conflict"
        });
        p.note("warning", "Some bound 3-finger or 4-finger swipes or 3-finger pinches overlap KWin defaults for virtual desktops, Overview, and Zoom. Bound gestures override KWin on active screens.");
        p.section("General");
        p.toggle("Enable touchpad gestures", false, {
            "changed": true,
            "changedFor": "conflict"
        });
        p.toggle("Natural scroll panning", true);
        p.spin("Swipe distance threshold", 20, 400, 5, 80, "px");
        p.spin("Axis-lock deadzone", 2, 60, 1, 12, "px");
        p.slider("Pinch scale threshold", 8, 80, 1, 25, "%");
        p.slider("Pan sensitivity", 20, 400, 5, 100, "%");
        p.section("Scrolling mode");
        p.combo("3-finger swipe along strip", ["Unbound", "Pan scrolling strip (1:1)", "Step column focus", "Move active column"], 1);
        p.combo("3-finger swipe across strip", ["Unbound", "Focus window in column", "Cycle column tabs", "Consume or expel window"], 0);
        p.combo("4-finger swipe along strip", ["Unbound", "Move active column", "Swap active column", "Jump to first column", "Jump to last column"], 0);
        p.combo("3-finger pinch in", ["Unbound", "Cycle narrower column width", "Toggle full-width column", "Toggle float"], 0);
        p.combo("3-finger pinch out", ["Unbound", "Cycle wider column width", "Toggle full-width column", "Toggle float"], 0);
        p.section("Tiling mode");
        p.combo("3-finger directional swipe", ["Unbound", "Focus neighboring tile", "Swap with neighboring tile", "Rotate layout"], 0);
        p.combo("4-finger directional swipe", ["Unbound", "Swap with neighboring tile", "Cycle tiling algorithm", "Move window to master"], 0);
        p.combo("3-finger pinch in", ["Unbound", "Decrease master split ratio", "Toggle monocle layout", "Toggle float"], 0);
        p.combo("3-finger pinch out", ["Unbound", "Increase master split ratio", "Toggle monocle layout", "Toggle float"], 0);
        p.section("Snapping mode");
        p.combo("3-finger directional swipe", ["Unbound", "Focus adjacent zone", "Move window to adjacent zone", "Swap window with adjacent zone", "Expand across neighboring zones"], 0);
        p.combo("4-finger horizontal swipe", ["Unbound", "Cycle windows in active zone", "Switch zone layout"], 0);
        p.combo("3-finger pinch in", ["Unbound", "Toggle zone overlay", "Toggle float"], 0);
        p.combo("3-finger pinch out", ["Unbound", "Toggle zone overlay", "Toggle float"], 0);
        return p.sections;
    }

    function _windows(): var {
        const p = SettingsSpec.page();
        p.section("Borders", {
            "toggle": false
        });
        p.combo("Apply to", _scope, 0);
        p.slider("Border width", 0, 20, 1, 2, "px");
        p.slider("Corner radius", 0, 50, 1, 8, "px");
        p.color("Active border color");
        p.color("Inactive border color");
        p.section("Opacity and tint", {
            "toggle": false
        });
        p.combo("Apply to", _scope, 0);
        p.slider("Opacity", 10, 100, 1, 100, "%");
        p.slider("Tint strength", 0, 100, 1, 0, "%");
        p.color("Tint color");
        p.section("Decorations");
        p.toggle("Hide title bars", false);
        p.combo("Apply to", _scope, 0);
        p.slider("Focus fade duration", 0, 1000, 10, 160, "ms");
        p.section("Window filtering");
        p.toggle("Exclude transient windows", true);
        _windowFilter(p, 0, 0);
        p.section("Blur");
        p.choice("Blur quality", ["Low", "Balanced", "High"], "Balanced");
        p.section("Gaps", {
            "monitor": true
        });
        p.slider("Inner gap", 0, 200, 1, 8, "px");
        p.slider("Outer gap", 0, 200, 1, 8, "px");
        p.toggle("Per-side outer gaps", false);
        p.section("Performance");
        p.toggle("Animate only the active window", true);
        p.toggle("Stop while a window is fullscreen", true);
        p.toggle("Pause while you are away", true);
        p.slider("Idle after", 5, 3600, 5, 30, "s");
        return p.sections;
    }

    function _overlays(): var {
        const p = SettingsSpec.page();
        p.section("Colors");
        p.color("Highlight color");
        p.color("Inactive color");
        p.color("Border color");
        p.section("Opacity");
        p.slider("Active opacity", 0, 100, 1, 30, "%");
        p.slider("Inactive opacity", 0, 100, 1, 45, "%");
        p.section("Border");
        p.slider("Border width", 0, 10, 1, 1, "px");
        p.slider("Corner radius", 0, 50, 1, 14, "px");
        p.section("Zone labels");
        p.color("Label color");
        p.buttons("Font", ["System font, Bold"]);
        p.slider("Label scale", 25, 300, 5, 100, "%");
        p.section("Effects");
        p.toggle("Zone numbers", true);
        p.toggle("Flash on layout switch", true);
        return p.sections;
    }

    function _animations(): var {
        const p = SettingsSpec.page();
        p.section("Global animation defaults", {
            "toggle": true
        });
        p.combo("Timing mode", ["Easing", "Spring"], 0);
        p.curve("Curve", "Custom");
        p.slider("Duration", 50, 2000, 10, 320, "ms");
        p.section("Multiple windows");
        p.choice("Order", ["All at once", "One by one"], "One by one");
        p.slider("Stagger delay", 10, 200, 10, 40, "ms");
        p.slider("Minimum distance", 0, 200, 5, 0, "px", {
            "off": true
        });
        p.section("Window filtering");
        p.toggle("Exclude transient windows", false);
        p.toggle("Exclude notifications and OSDs", true);
        _windowFilter(p, 0, 0);
        return p.sections;
    }

    function _quickSlots(): var {
        const p = SettingsSpec.page();
        const layouts = ["None", "Wide left", "Columns", "Focus", "Grid"];
        const algorithms = ["None", "Binary Split", "Master + Stack", "Spiral"];
        const templates = ["None", "Thirds", "Halves"];
        const modes = [["Quick Snapping", layouts], ["Quick Tiling", algorithms], ["Quick Scrolling", templates]];
        for (const [name, items] of modes) {
            p.section(name.replace("Quick ", "") + " Quick Shortcuts");
            for (let slot = 1; slot <= 9; ++slot)
                p.combo(name + " " + slot, items, slot < items.length ? slot : 0, {
                    "keys": "Meta+Alt+" + slot
                });
        }
        p.section("Workspace shortcuts");
        p.shortcut("Focus workspace above", "Meta+Ctrl+Up");
        p.shortcut("Focus workspace below", "Meta+Ctrl+Down");
        p.shortcut("Move window to workspace above", "");
        p.shortcut("Move window to workspace below", "");
        p.shortcut("Move column to workspace above", "Meta+Ctrl+Alt+PgUp");
        p.shortcut("Move column to workspace below", "Meta+Ctrl+Alt+PgDown");
        p.shortcut("Move workspace up", "Meta+Ctrl+Shift+PgUp");
        p.shortcut("Move workspace down", "Meta+Ctrl+Shift+PgDown");
        p.shortcut("Move workspace to monitor on the left", "");
        p.shortcut("Move workspace to monitor on the right", "");
        p.section("Workspace quick shortcuts");
        const workspaces = ["None", "Code", "Web", "Chat", "Music"];
        for (let slot = 1; slot <= 9; ++slot) {
            p.combo("Quick Workspace " + slot, workspaces, slot < workspaces.length ? slot : 0);
            p.shortcut("Move window there", "");
            p.shortcut("Switch to position " + slot, "");
        }
        return p.sections;
    }

    // Mullion is the layout editor. The font and the scale of the labels are the values of the zone labels.
    function _editor(): var {
        const p = SettingsSpec.page();
        p.section("Grid");
        p.toggle("Grid snapping", true);
        p.slider("Grid interval X", 1, 50, 1, 10, "%", {
            "changed": 5
        });
        p.slider("Grid interval Y", 1, 50, 1, 10, "%");
        p.section("Snapping");
        p.toggle("Edge snapping", true);
        p.combo("Override modifier", _modifiers, 1);
        p.section("Fill on Drop", {
            "toggle": true
        });
        p.combo("Modifier key", _modifiers, 2);
        p.section("Background");
        p.slider("Background opacity", 0, 100, 1, 70, "%");
        p.section("Labels", {
            "source": "Overlays"
        });
        p.buttons("Font", ["System font, Bold"]);
        p.slider("Label scale", 25, 300, 5, 100, "%");
        p.section("Keyboard Shortcuts");
        p.shortcut("Duplicate zone", "Ctrl+D", {
            "changedKeys": "Ctrl+Shift+D"
        });
        p.shortcut("Split horizontally", "Ctrl+Shift+H");
        p.shortcut("Split vertically", "Ctrl+Alt+V");
        p.shortcut("Fill space", "Ctrl+Shift+F");
        p.buttons("Reset shortcuts", ["Reset to defaults"]);
        return p.sections;
    }
}
