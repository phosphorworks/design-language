// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The rows of the pages below Window management. SettingsSpec builds them, and SettingsModel collects them. `id` has
// the keys of the configuration of the owner: P is the window placement and C is Phosphor.
QtObject {
    readonly property var pages: ({
            "general/Placement": _general(),
            "general/Windows to leave alone": _exclusions(),
            "screens/Size and position": _arrange(),
            "screens/Color": _color(),
            "workspaces/Behavior": _workspaces(),
            "window-behavior/New windows": _newWindows(),
            "window-behavior/Dragging": _dragging(),
            "window-behavior/Drag selector": _selector(),
            "window-behavior/Focus": _focus(),
            "snapping-general": _snapping(),
            "tiling-general": _tiling(),
            "monocle-general": _monocle(),
            "scrolling-general": _scrolling(),
            "scrolling-columns": _columns(),
            "scrolling-tabs": _tabs()
        })

    readonly property var _modes: ["Floating"].concat(SettingsSpec.modes.map(mode => mode.text))

    function _general(): var {
        const p = SettingsSpec.page();
        p.section("Modes");
        for (const mode of ["Snapping", "Tiling", "Scrolling"])
            p.toggle(mode, true, {
                "id": `P:${mode}.Enabled`,
                "turns": mode.toLowerCase()
            });
        // A mode that comes from a package of its own.
        p.toggle("Monocle", true, {
            "id": "new:Placement.EnabledModes.monocle",
            "turns": "monocle",
            "variant": "fourth"
        });
        p.state("Monocle", "Not installed", {
            "variant": "missing"
        });
        p.section("Workspaces");
        p.choice("Mode of a new workspace", _modes, "Floating", {
            "id": "P:Snapping.Behavior.WindowHandling.SuppressDefaultLayoutAssignment",
            "everyMode": true,
            "changed": "Tiling"
        });
        p.toggle("Remember a changed layout", true, {
            "id": "P:Snapping.Behavior.WindowHandling.SessionOnlyLayoutSwitches"
        });
        return p.sections;
    }

    function _exclusions(): var {
        const p = SettingsSpec.page();
        const parts = ["Placement", "Animations", "Decorations"];
        p.section("Small windows");
        p.columns("Smallest width", g => parts.forEach((part, index) => g.count(part, 0, 2000, index === 0 ? 200 : 0, {
                    "unit": "px",
                    "module": index === 0 ? undefined : "plasmazones"
                })), {
            "id": "P:Exclusions.MinimumWindowWidth P:Animations.WindowFiltering.MinimumWindowWidth P:Decorations.WindowFiltering.MinimumWindowWidth"
        });
        p.columns("Smallest height", g => parts.forEach((part, index) => g.count(part, 0, 2000, index === 0 ? 150 : 0, {
                    "unit": "px",
                    "module": index === 0 ? undefined : "plasmazones"
                })), {
            "id": "P:Exclusions.MinimumWindowHeight P:Animations.WindowFiltering.MinimumWindowHeight P:Decorations.WindowFiltering.MinimumWindowHeight"
        });
        p.section("Kinds of windows", {
            "module": "plasmazones"
        });
        p.columns("Leave dialogs and menus alone", g => {
            g.toggle("Animations", false);
            g.toggle("Decorations", true);
        }, {
            "id": "P:Animations.WindowFiltering.TransientWindows P:Decorations.WindowFiltering.TransientWindows"
        });
        p.toggle("Leave notifications and on-screen displays alone", true, {
            "id": "P:Animations.WindowFiltering.NotificationsAndOsd"
        });
        p.section("Apps");
        p.link("Rules for one app", "Rules");
        return p.sections;
    }

    function _arrange(): var {
        const p = SettingsSpec.page();
        const resolutions = ["2560 × 1440, 165 Hz", "2560 × 1440, 60 Hz", "1920 × 1080, 165 Hz"];
        const rotations = ["0°", "90°", "180°", "270°", "0°, mirrored", "90°, mirrored", "180°, mirrored", "270°, mirrored"];
        p.section("All screens");
        p.list("Primary screen", ["DP-1", "DP-2", "HDMI-A-1"], 0, {
            "id": "C:outputs.primary"
        });
        p.toggle("Tearing in fullscreen apps", false, {
            "id": "C:display.allowTearing"
        });
        p.section("One screen", {
            "screens": true,
            "only": true
        });
        p.toggle("Screen", true, {
            "id": "C:outputs.enabled"
        });
        p.list("Resolution and refresh rate", resolutions, 0, {
            "id": "C:outputs.width C:outputs.height C:outputs.refreshMilliHz",
            "changed": 1
        });
        p.numbers("Own mode", [["Width", 320, 16384, 1, 2560, "px"], ["Height", 200, 16384, 1, 1440, "px"], ["Refresh rate", 1, 1000, 1, 144, "Hz"]], {
            "id": "C:outputs.customModes",
            "action": "Add"
        });
        p.slider("Scale", 45, 300, 5, 45, "%", {
            "off": "Automatic",
            "id": "C:outputs.scale",
            "changed": 125
        });
        p.list("Rotation", rotations, 0, {
            "id": "C:outputs.transform"
        });
        p.numbers("Position", [["From the left", -32768, 32767, 1, 0, "px"], ["From the top", -32768, 32767, 1, 0, "px"]], {
            "id": "C:outputs.x C:outputs.y"
        });
        p.list("Shows", ["Its own picture", "The picture of DP-2", "The picture of HDMI-A-1"], 0, {
            "id": "C:outputs.mirrorOf"
        });
        p.section("Refresh", {
            "screens": true
        });
        p.choice("Variable refresh rate", ["Off", "Fullscreen", "On demand", "Always"], "Off", {
            "id": "C:display.vrr C:outputs.vrr"
        });
        p.toggle("Direct scanout", true, {
            "id": "C:render.directScanout C:outputs.directScanout"
        });
        p.toggle("Lower frame rate when idle", false, {
            "id": "C:render.vfrIdle C:outputs.vfrIdle"
        });
        p.section("A new screen");
        p.list("Position of a new screen", ["Right", "Left", "Above", "Below", "Same picture as the primary screen"], 0, {
            "id": "C:display.newOutputFallback.placement"
        });
        p.slider("Scale of a new screen", 45, 300, 5, 45, "%", {
            "off": "Automatic",
            "id": "C:display.newOutputFallback.scale C:display.newOutputFallback.transform"
        });
        p.section("Saved arrangements", {
            "id": "C:root.displayProfiles C:root.activeDisplayProfile"
        });
        p.buttons("Desk with three screens", ["Apply", "Rename", "Remove"]);
        p.buttons("Only the laptop", ["Apply", "Rename", "Remove"]);
        p.buttons("Arrangement of now", ["Save"]);
        return p.sections;
    }

    function _color(): var {
        const p = SettingsSpec.page();
        p.section("Color", {
            "screens": true
        });
        p.toggle("HDR", false, {
            "id": "C:display.hdr C:outputs.hdr",
            "changed": true,
            "changedFor": "hdr"
        });
        p.slider("Brightness of normal content in HDR", 80, 600, 10, 200, "nits", {
            "id": "C:display.sdrBrightnessNits C:outputs.sdrBrightnessNits",
            "needs": "hdr"
        });
        p.numbers("Darkest and brightest value", [["Darkest", 0, 100, 1, 0, "nits"], ["Brightest", 0, 10000, 10, 600, "nits"]], {
            "id": "C:outputs.hdrMinLuminance C:outputs.hdrMaxLuminance",
            "needs": "hdr"
        });
        p.section("Color profile", {
            "planned": true
        });
        p.choice("Bit depth", ["Automatic", "8 bit", "10 bit"], "Automatic");
        p.list("Profile", ["Standard", "Wide gamut", "ICC file…"], 0);
        return p.sections;
    }

    function _workspaces(): var {
        const p = SettingsSpec.page();
        p.section("", {
            "module": "plasmazones",
            "variant": "consent"
        });
        p.note("info", "Dynamic workspaces need a setting of KWin that gives each screen its own workspaces.", "Change it");
        p.section("Workspaces");
        p.toggle("Dynamic workspaces", false, {
            "variant": "consent",
            "id": "P:Workspaces.Behavior.Enabled"
        });
        p.toggle("Dynamic workspaces", true, {
            "unless": "consent",
            "id": "P:Workspaces.Behavior.Enabled C:workspaces.dynamic",
            "changed": false,
            "changedFor": "fixed"
        });
        p.count("Number of workspaces", 1, 32, 4, {
            "id": "C:workspaces.count",
            "module": "phosphor",
            "variant": "fixed"
        });
        p.choice("Workspaces of a screen", ["The same on all screens", "Its own"], "The same on all screens", {
            "id": "C:workspaces.mode",
            "module": "phosphor"
        });
        p.choice("After the last workspace", ["Stop", "Go to the first"], "Stop", {
            "id": "C:workspaces.wrap",
            "module": "phosphor"
        });
        p.toggle("Hint for a workspace of a different screen", true, {
            "id": "P:Workspaces.Behavior.SnapBackOsdHint"
        });
        p.section("Own workspace for a window");
        for (const [name, key] of [["Fullscreen", "Fullscreen"], ["Borderless", "Borderless"], ["Maximized", "Maximized"]])
            p.toggle(name, false, {
                "id": `P:Workspaces.Behavior.${key}OwnWorkspace`
            });
        p.section("KWin", {
            "module": "plasmazones",
            "source": "PlasmaZones"
        });
        p.toggle("Each screen has its own workspaces", false, {
            "variant": "consent",
            "id": "P:Workspaces.Behavior.ManageKWinPerOutput"
        });
        p.toggle("Each screen has its own workspaces", true, {
            "unless": "consent",
            "id": "P:Workspaces.Behavior.ManageKWinPerOutput"
        });
        p.toggle("Replace the KWin shortcuts for workspaces", true, {
            "id": "P:Workspaces.Behavior.RebindKWinDesktopShortcuts"
        });
        return p.sections;
    }

    function _newWindows(): var {
        const p = SettingsSpec.page();
        p.section("New windows");
        p.columns("Position of a new window", g => {
            g.list("Snapping", ["No zone", "Empty zone", "Last zone", "Empty zone and then last zone"], 0, {
                "mode": "snapping",
                "changed": 1
            });
            g.list("Tiling", ["Last", "After the focus", "Main area"], 0, {
                "mode": "tiling"
            });
            g.list("Scrolling", ["Right of the focus", "Left of the focus", "Start", "End", "In the focused column"], 0, {
                "mode": "scrolling"
            });
            g.list("Monocle", ["In front", "Behind"], 0, {
                "mode": "monocle"
            });
        }, {
            "id": "P:Snapping.Behavior.WindowHandling.AutoAssignAllLayouts P:Snapping.Behavior.WindowHandling.MoveNewToLastZone P:Tiling.Behavior.InsertPosition P:Scrolling.Behavior.InsertPosition"
        });
        p.columns("When there is no room", g => {
            const actions = ["Next screen", "Next workspace", "Next screen and then workspace"];
            // With no zone for a new window, there is no room to look for.
            g.list("Snapping", ["Leave it"].concat(actions), 0, {
                "mode": "snapping",
                "disabled": true
            });
            g.list("Tiling", ["Float", "No limit"].concat(actions), 0, {
                "mode": "tiling"
            });
            g.list("Monocle", ["Float"].concat(actions), 0, {
                "mode": "monocle"
            });
        }, {
            "id": "P:Snapping.Behavior.WindowHandling.OverflowBehavior P:Tiling.Behavior.OverflowBehavior"
        });
        p.toggle("Follow a window that moves away", false, {
            "id": "P:Snapping.Behavior.WindowHandling.OverflowFollowWindow P:Tiling.Behavior.OverflowFollowWindow",
            "mode": ["snapping", "tiling"]
        });
        p.list("Position of a floating window", ["Cascade", "Least overlap", "Center", "At the pointer"], 0, {
            "id": "C:windows.floatingPlacement",
            "module": "phosphor"
        });
        p.section("Windows that come back");
        p.columns("Restore windows to their place", g => {
            g.toggle("Snapping", true, {
                "mode": "snapping"
            });
            g.toggle("Scrolling", true, {
                "mode": "scrolling"
            });
        }, {
            "id": "P:Snapping.Behavior.WindowHandling.RestoreOnLogin P:Scrolling.Behavior.RestoreOnLogin"
        });
        p.toggle("Restore floating windows to their place", true, {
            "id": "P:Snapping.Behavior.WindowHandling.RestoreFloatedOnLogin P:Tiling.Behavior.RestoreFloatedOnLogin P:Scrolling.Behavior.RestoreFloatedOnLogin"
        });
        p.toggle("Keep windows in their zones after a new resolution", true, {
            "id": "P:Snapping.Behavior.WindowHandling.KeepOnResolutionChange",
            "mode": "snapping"
        });
        p.section("All windows");
        p.columns("Windows on all workspaces", g => {
            g.list("Snapping", ["Place as others", "Only restore", "Leave alone"], 0, {
                "mode": "snapping"
            });
            for (const mode of ["Tiling", "Scrolling", "Monocle"])
                g.list(mode, ["Place as others", "Leave alone"], 0, {
                    "mode": mode.toLowerCase()
                });
        }, {
            "id": "P:Snapping.Behavior.WindowHandling.StickyWindowHandling P:Tiling.Behavior.StickyWindowHandling P:Scrolling.Behavior.StickyWindowHandling"
        });
        p.toggle("Respect the smallest size of a window", true, {
            "id": "P:Tiling.Behavior.RespectMinimumSize P:Scrolling.Behavior.RespectMinimumSize",
            "mode": ["tiling", "scrolling"]
        });
        p.columns("Smart gaps", g => {
            g.toggle("Tiling", true, {
                "mode": "tiling"
            });
            g.toggle("Scrolling", false, {
                "mode": "scrolling"
            });
        }, {
            "id": "P:Tiling.Gaps.SmartGaps P:Scrolling.Behavior.SmartGaps"
        });
        p.toggle("Floating windows stay above", false, {
            "id": "P:Snapping.Behavior.WindowHandling.KeepFloatingAbove P:Tiling.Behavior.KeepFloatingAbove P:Scrolling.Behavior.KeepFloatingAbove"
        });
        return p.sections;
    }

    function _dragging(): var {
        const p = SettingsSpec.page();
        p.section("Place a window");
        const triggers = "P:Snapping.Behavior.Triggers P:Tiling.Behavior.Triggers P:Scrolling.Behavior.Triggers";
        p.choice("Place a window while you drag", ["With a key", "Always"], "With a key", {
            "id": triggers,
            "changed": "Always",
            "changedFor": "always"
        });
        p.triggers("Key to place a window", [["Alt"]], {
            "id": triggers,
            "unless": "always"
        });
        // When each drag places the window, the key does the opposite.
        p.triggers("Key to leave a window alone", [["Alt"]], {
            "id": triggers,
            "variant": "always"
        });
        p.choice("Use of the keys", ["Hold", "Tap"], "Hold", {
            "id": "P:Snapping.Behavior.ToggleActivation P:Tiling.Behavior.ToggleActivation P:Scrolling.Behavior.ToggleActivation"
        });
        p.slider("Wait after you release a key", 0, 1000, 10, 150, "ms", {
            "id": "P:Snapping.Behavior.ReleaseGraceMs P:Tiling.Behavior.ReleaseGraceMs P:Scrolling.Behavior.ReleaseGraceMs P:Snapping.Behavior.ZoneSpan.ReleaseGraceMs P:Snapping.Behavior.SnapAssist.ReleaseGraceMs",
            "off": "Off"
        });
        p.section("Take a window away");
        p.choice("Drag a tile without the key", ["Float it", "Move it to a new place"], "Float it", {
            "id": "P:Tiling.Behavior.DragBehavior",
            "mode": "tiling"
        });
        p.toggle("Restore the size of a window that leaves a zone", true, {
            "id": "P:Snapping.Behavior.WindowHandling.RestoreOnUnsnap",
            "mode": "snapping"
        });
        p.toggle("Return to a zone when a window stops floating", false, {
            "id": "P:Snapping.Behavior.WindowHandling.UnfloatFallbackToZone",
            "mode": "snapping"
        });
        p.section("Edges of a window", {
            "module": "phosphor"
        });
        p.slider("Invisible resize border", 0, 32, 1, 8, "px", {
            "id": "C:windows.resizeBorderPx",
            "off": "Off"
        });
        p.slider("Resistance at edges", 0, 64, 1, 12, "px", {
            "id": "C:windows.snapResistancePx",
            "off": "Off"
        });
        return p.sections;
    }

    function _selector(): var {
        const p = SettingsSpec.page();
        const id = key => `P:Snapping.ZoneSelector.${key} P:Scrolling.ZoneSelector.${key}`;
        p.section("Drag selector", {
            "mode": ["snapping", "scrolling"]
        });
        p.columns("Drag selector", g => {
            g.toggle("Snapping", true, {
                "mode": "snapping"
            });
            g.toggle("Scrolling", true, {
                "mode": "scrolling"
            });
        }, {
            "id": id("Enabled")
        });
        p.section("Look", {
            "screens": true,
            "mode": ["snapping", "scrolling"]
        });
        p.position("Position", 1, {
            "id": id("Position")
        });
        p.slider("Distance from the edge", 10, 200, 5, 50, "px", {
            "id": id("TriggerDistance")
        });
        p.list("Size of the previews", ["Automatic", "Small", "Medium", "Large", "Own size"], 0, {
            "id": id("SizeMode")
        });
        p.slider("Own size", 80, 400, 5, 180, "px", {
            "id": id("PreviewWidth"),
            "disabled": true
        });
        p.section("Snapping", {
            "screens": true,
            "mode": "snapping"
        });
        p.choice("Arrangement", ["Grid", "Row", "Column"], "Grid", {
            "id": "P:Snapping.ZoneSelector.LayoutMode"
        });
        p.count("Columns", 1, 10, 5, {
            "id": "P:Snapping.ZoneSelector.GridColumns"
        });
        p.count("Rows before it scrolls", 1, 10, 4, {
            "id": "P:Snapping.ZoneSelector.MaxRows"
        });
        return p.sections;
    }

    function _focus(): var {
        const p = SettingsSpec.page();
        p.section("Focus");
        // The placement modes never take the focus away over the desktop, so Plasma has two values.
        const focus = "P:Snapping.Behavior.FocusFollowsMouse P:Tiling.Behavior.FocusFollowsMouse P:Scrolling.Behavior.FocusFollowsMouse C:input.focusPolicy";
        p.choice("Focus", ["With a click", "Follows the mouse and stays"], "With a click", {
            "id": focus,
            "changed": "Follows the mouse and stays",
            "module": "plasmazones"
        });
        p.choice("Focus", ["With a click", "Follows the mouse", "Follows the mouse and stays"], "With a click", {
            "id": focus,
            "module": "phosphor",
            "changed": "Follows the mouse"
        });
        p.slider("Delay before the focus follows", 0, 2000, 10, 0, "ms", {
            "id": "C:input.focusFollowsMouseDelayMs",
            "module": "phosphor",
            "off": "Off"
        });
        p.slider("Largest scroll when the focus follows", 0, 100, 5, 100, "%", {
            "id": "P:Scrolling.Behavior.FocusFollowsMouseMaxScroll",
            "mode": "scrolling"
        });
        p.toggle("Focus new windows", true, {
            "id": "P:Snapping.Behavior.FocusNewWindows P:Tiling.Behavior.FocusNewWindows P:Scrolling.Behavior.FocusNewWindows"
        });
        p.section("Raise and move", {
            "module": "phosphor"
        });
        p.toggle("Click raises a window", true, {
            "id": "C:input.raiseOnClick"
        });
        p.toggle("Focus raises a window", false, {
            "id": "C:input.raiseOnFocus"
        });
        p.toggle("Pointer moves to the focused window", false, {
            "id": "C:input.warpMouseToFocus"
        });
        p.list("Apps that take the focus", ["Always", "After your input", "The app that you use, or after a short wait", "Only the app that you use", "Never"], 1, {
            "id": "C:input.focusStealingPrevention"
        });
        p.section("Terminal", {
            "module": "phosphor",
            "planned": true
        });
        p.toggle("Focus goes on into the panes of a terminal", true);
        return p.sections;
    }

    function _snapping(): var {
        const p = SettingsSpec.page();
        p.section("More than one zone", {
            "toggle": true,
            "id": "P:Snapping.Behavior.ZoneSpan.Enabled"
        });
        p.triggers("Key to extend", [["Ctrl"]], {
            "id": "P:Snapping.Behavior.ZoneSpan.Triggers"
        });
        p.choice("Use of the key to extend", ["Hold", "Tap"], "Hold", {
            "id": "P:Snapping.Behavior.ZoneSpan.ToggleActivation"
        });
        p.slider("Distance to the next zone", 5, 500, 5, 20, "px", {
            "id": "P:Snapping.Gaps.AdjacentThreshold"
        });
        p.section("Fill the other zones after a snap", {
            "toggle": true,
            "id": "P:Snapping.Behavior.SnapAssist.FeatureEnabled"
        });
        p.choice("Show the window picker", ["After each snap", "With a key"], "After each snap", {
            "id": "P:Snapping.Behavior.SnapAssist.Enabled"
        });
        p.triggers("Key for the window picker", [["Middle"]], {
            "id": "P:Snapping.Behavior.SnapAssist.Triggers"
        });
        p.section("Layouts");
        p.toggle("Zones on all screens while you drag", false, {
            "id": "P:Snapping.Behavior.Display.ShowOnAllMonitors"
        });
        p.toggle("Only layouts for the shape of the screen", true, {
            "id": "P:Snapping.Behavior.Display.FilterByAspectRatio"
        });
        return p.sections;
    }

    function _tiling(): var {
        const p = SettingsSpec.page();
        p.section("Main area", {
            "screens": true
        });
        p.slider("Size of the main area", 10, 90, 1, 50, "%", {
            "id": "P:Tiling.Algorithm.SplitRatio",
            "changed": 60
        });
        p.count("Windows in the main area", 1, 5, 1, {
            "id": "P:Tiling.Algorithm.MasterCount"
        });
        p.count("Most windows", 1, 12, 5, {
            "id": "P:Tiling.Algorithm.MaxWindows"
        });
        p.choice("Shape of a lone window", ["Full width", "16:9", "21:9"], "Full width", {
            "id": "P:Tiling.Algorithm.SingleWindowAspect"
        });
        // The script of the algorithm gives these rows.
        p.section("Dwindle", {
            "variant": "parameters"
        });
        p.choice("Direction of the splits", ["Longest side", "Alternate"], "Alternate", {
            "id": "P:Tiling.Algorithm.PerAlgorithmSettings/splitScheme"
        });
        p.toggle("Mirror from left to right", false, {
            "id": "P:Tiling.Algorithm.PerAlgorithmSettings/mirror"
        });
        p.section("All screens");
        p.slider("Step of the size", 1, 25, 1, 5, "%", {
            "id": "P:Tiling.Algorithm.SplitRatioStep"
        });
        return p.sections;
    }

    // An example of a page that a mode from a package of its own adds.
    function _monocle(): var {
        const p = SettingsSpec.page();
        p.section("Monocle");
        p.choice("The window fills", ["The area with gaps", "The whole screen"], "The area with gaps", {
            "id": "new:Monocle.Area"
        });
        p.toggle("Names of the other windows", true, {
            "id": "new:Monocle.Names"
        });
        return p.sections;
    }

    function _scrolling(): var {
        const p = SettingsSpec.page();
        p.section("Strip", {
            "screens": true
        });
        p.list("Direction of the strip", ["From the shape of the screen", "Side to side", "Top to bottom"], 0, {
            "id": "P:Scrolling.StripAxis"
        });
        p.section("View");
        p.choice("Center the focused column", ["Never", "When it does not fit", "Always"], "Never", {
            "id": "P:Scrolling.CenterFocusedColumn"
        });
        p.toggle("Center a lone column", false, {
            "id": "P:Scrolling.AlwaysCenterSingleColumn"
        });
        p.toggle("Center short columns", false, {
            "id": "P:Scrolling.Behavior.CenterShortColumns"
        });
        p.toggle("Cut columns at the edge of the screen", true, {
            "id": "P:Scrolling.CropStraddlers"
        });
        p.slider("Step of the view", 1, 50, 1, 25, "%", {
            "id": "P:Scrolling.Behavior.ViewScrollStepPercent"
        });
        p.section("Columns");
        p.toggle("Link columns after a drop at the side", true, {
            "id": "P:Scrolling.Behavior.DropSideLinks"
        });
        p.toggle("Windows of one app open as tabs", false, {
            "id": "P:Scrolling.Behavior.GroupSameAppAsTabs"
        });
        p.section("Wheel moves along the strip", {
            "toggle": true,
            "id": "P:Scrolling.WheelFocusEnabled"
        });
        p.triggers("Key to move the focus", [["Meta"]], {
            "id": "P:Scrolling.Wheel.Focus.Triggers"
        });
        p.triggers("Key to move the view", [["Meta", "Shift"]], {
            "id": "P:Scrolling.Wheel.View.Triggers"
        });
        p.toggle("Reverse the wheel", false, {
            "id": "P:Scrolling.WheelFocusInverted"
        });
        p.section("Scroll while you drag at the edge", {
            "toggle": true,
            "id": "P:Scrolling.Behavior.DragScroll.Enabled"
        });
        p.slider("Width of the edge", 1, 300, 1, 30, "px", {
            "id": "P:Scrolling.Behavior.DragScroll.TriggerWidth"
        });
        p.slider("Delay at the edge", 0, 2000, 10, 100, "ms", {
            "id": "P:Scrolling.Behavior.DragScroll.DelayMs",
            "off": "Off"
        });
        p.slider("Highest speed", 50, 10000, 50, 1500, "px/s", {
            "id": "P:Scrolling.Behavior.DragScroll.MaxSpeed"
        });
        return p.sections;
    }

    function _columns(): var {
        const p = SettingsSpec.page();
        p.section("New columns", {
            "screens": true
        });
        p.list("Width of a new column", ["Part of the strip", "Fixed", "From a preset", "The window decides"], 0, {
            "id": "P:Scrolling.DefaultColumnWidthKind P:Scrolling.DefaultColumnWidthPresetIndex"
        });
        p.slider("Value of the width", 5, 100, 1, 50, "%", {
            "id": "P:Scrolling.DefaultColumnWidthValue"
        });
        p.choice("New columns show", ["All windows", "Tabs"], "All windows", {
            "id": "P:Scrolling.DefaultColumnDisplay"
        });
        p.list("Height of a new window", ["Equal parts", "Fixed", "From a preset", "The window decides"], 0, {
            "id": "P:Scrolling.DefaultWindowHeightKind P:Scrolling.DefaultWindowHeightPresetIndex"
        });
        p.slider("Value of the height", 100, 10000, 10, 600, "px", {
            "id": "P:Scrolling.DefaultWindowHeightValue",
            "disabled": true
        });
        p.section("Presets");
        p.chips("Preset widths", ["33%", "50%", "67%", "75%", "100%"], {
            "id": "P:Scrolling.PresetColumnWidths"
        });
        p.chips("Preset heights", ["33%", "50%", "67%", "75%", "100%"], {
            "id": "P:Scrolling.PresetWindowHeights"
        });
        p.section("Steps");
        p.slider("Step of the width", 1, 50, 1, 10, "%", {
            "id": "P:Scrolling.Behavior.ColumnWidthStepPercent"
        });
        p.slider("Step of the height", 1, 50, 1, 10, "%", {
            "id": "P:Scrolling.Behavior.WindowHeightStepPercent"
        });
        return p.sections;
    }

    function _tabs(): var {
        const p = SettingsSpec.page();
        const id = key => `P:Scrolling.TabIndicator.${key}`;
        p.section("Tab indicator", {
            "toggle": true,
            "id": id("Enabled")
        });
        p.toggle("Also for one window", true, {
            "id": id("HideWhenSingleTab")
        });
        p.choice("Style", ["Names", "Line"], "Line", {
            "id": id("Style")
        });
        p.choice("Edge of the column", ["Left", "Right", "Top", "Bottom"], "Left", {
            "id": id("Position")
        });
        p.toggle("Room inside the column", false, {
            "id": id("PlaceWithinColumn")
        });
        p.section("Size");
        p.slider("Distance from the window", -64, 64, 1, 2, "px", {
            "id": id("Gap")
        });
        p.slider("Thickness", 1, 64, 1, 4, "px", {
            "id": id("Width")
        });
        p.slider("Length", 5, 100, 1, 50, "%", {
            "id": id("LengthProportion")
        });
        p.slider("Space between tabs", 0, 64, 1, 0, "px", {
            "id": id("GapsBetweenTabs")
        });
        p.slider("Corner radius", -1, 64, 1, 0, "px", {
            "off": "Round",
            "id": id("CornerRadius")
        });
        p.section("Colors and font");
        p.color("Active tab", undefined, {
            "id": id("ActiveColor")
        });
        p.color("Inactive tab", undefined, {
            "id": id("InactiveColor")
        });
        p.color("Urgent tab", undefined, {
            "id": id("UrgentColor")
        });
        p.font("Font of the names", "Manrope Bold", {
            "id": id("FontFamily") + " " + id("FontWeight") + " " + id("FontItalic") + " " + id("FontUnderline") + " " + id("FontStrikeout")
        });
        return p.sections;
    }
}
