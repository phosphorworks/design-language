// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The rows of the pages below Desktop, Input and System. SettingsSpec builds them, and SettingsModel collects them.
// `id` has the keys of the configuration of the app. L is the shell, C is Phosphor and P is the window placement.
QtObject {
    readonly property var pages: ({
            "bar": _bar(),
            "bar/Tray and status": _tray(),
            "bar/System numbers": _numbers(),
            "bar/Media": _media(),
            "dock": _dock(),
            "notifications/Notifications": _notifications(),
            "notifications/Bell": _bell(),
            "lock-screen": _lock(),
            "night-light": _night(),
            "shortcuts/Quick slots": _slots(),
            "keyboard": _keyboard(),
            "pointer/Devices": _devices(),
            "pointer/Tablet and touch": _tablet(),
            "pointer/Look": _pointer(),
            "gestures/Touchpad": _gestures(),
            "gestures/Screen edges": _edges(),
            "accessibility": _accessibility(),
            "session-power/Idle and lock": _idle(),
            "session-power/Battery": _battery(),
            "session-power/Startup": _startup(),
            "session-power/Environment": _environment(),
            "compatibility/X11 and graphics": _graphics(),
            "compatibility/Graphics": _graphics(),
            "compatibility/Plugins": _plugins(),
            "compatibility/Configuration": _configuration()
        })

    readonly property var cornerActions: ["None", "Overview", "Next workspace", "Previous workspace", "Lock", "Close the window"]
    readonly property var _rotations: ["0°", "90°", "180°", "270°"]

    function _bar(): var {
        const p = SettingsSpec.page();
        p.section("Position");
        p.choice("Edge of the screen", ["Top", "Bottom"], "Top", {
            "id": "L:edge"
        });
        p.slider("Distance from the edge", 6, 30, 1, 12, "px", {
            "id": "L:barInset"
        });
        p.toggle("Panels join the bar", true, {
            "id": "L:drawerFused"
        });
        return p.sections;
    }

    function _tray(): var {
        const p = SettingsSpec.page();
        const show = ["Always", "Automatic", "Hidden"];
        p.section("Tray");
        p.choice("Icons", ["One color", "Own colors"], "One color", {
            "id": "L:trayIcons"
        });
        p.count("Icons before the drawer", 0, 4, 2, {
            "id": "L:trayLimit"
        });
        p.toggle("Icon that wants attention comes to the bar", false, {
            "id": "L:trayAttention"
        });
        p.group("Icons of the apps", g => {
            for (const app of ["Steam", "Discord", "Syncthing"])
                g.list(app, ["Automatic", "Pinned", "Drawer", "Hidden"], app === "Steam" ? 1 : 0, {
                    "sorted": true
                });
        }, {
            "id": "L:trayOrder L:trayVisibility"
        });
        p.section("Status");
        p.count("Most icons", 2, 6, 4, {
            "id": "L:statusLimit"
        });
        p.toggle("Percent of the battery", false, {
            "id": "L:statusBatteryPercent"
        });
        p.group("Icons", g => {
            for (const [name, value] of [["Wi-Fi", 0], ["Sound", 0], ["Bluetooth", 2], ["Battery", 1], ["Microphone", 1], ["Night light", 2], ["Focus", 1], ["Airplane mode", 1], ["Power", 2]])
                g.choice(name, show, show[value], {
                    "sorted": true
                });
        }, {
            "id": "L:statusOrder L:statusVisibility"
        });
        return p.sections;
    }

    function _numbers(): var {
        const p = SettingsSpec.page();
        p.section("System numbers");
        p.choice("Style", ["Numbers", "Meters", "Lines"], "Numbers", {
            "id": "L:statsStyle"
        });
        p.group("Values", g => {
            for (const name of ["CPU", "GPU", "Memory", "Network", "Storage"])
                g.toggle(name, name === "CPU");
        }, {
            "id": "L:statsMetrics"
        });
        p.list("Graphics card", ["Automatic", "AMD Radeon RX 7800 XT", "Intel UHD 770"], 0, {
            "id": "L:statsGpuId"
        });
        p.choice("Memory as", ["Percent", "Used"], "Percent", {
            "id": "L:statsMemoryUnit"
        });
        p.slider("Time between two values", 1, 10, 1, 2, "s", {
            "id": "L:statsInterval"
        });
        return p.sections;
    }

    function _media(): var {
        const p = SettingsSpec.page();
        p.section("Media");
        p.toggle("Media in the bar", true, {
            "id": "L:media"
        });
        p.choice("Visualizer", ["Bars", "Ribbon", "Halo", "Off"], "Bars", {
            "id": "L:visualizer"
        });
        return p.sections;
    }

    function _dock(): var {
        const p = SettingsSpec.page();
        p.section("Dock", {
            "toggle": false,
            "id": "L:dockEnabled"
        });
        p.choice("Edge of the screen", ["Bottom", "Top", "Left", "Right"], "Bottom", {
            "id": "L:dockEdge"
        });
        p.slider("Size of the icons", 32, 64, 4, 40, "px", {
            "id": "L:dockIconSize"
        });
        p.slider("Size below the pointer", 100, 200, 10, 140, "%", {
            "id": "L:dockMagnify",
            "off": "Off"
        });
        p.choice("Hidden dock", ["Never", "Behind a window", "Always"], "Never", {
            "id": "L:dockAutoHide"
        });
        p.toggle("Downloads", true, {
            "id": "L:dockDownloads"
        });
        p.toggle("Trash", true, {
            "id": "L:dockTrash"
        });
        p.section("Apps");
        p.choice("Apps that run", ["All workspaces", "This workspace"], "All workspaces", {
            "id": "L:appsScope"
        });
        p.choice("Windows of one app", ["One icon", "An icon for each"], "One icon", {
            "id": "L:appsGrouping"
        });
        p.group("Marks of an app", g => {
            for (const [name, key] of [["Name", "appsNames"], ["Dot for an app that runs", "appsIndicators"], ["Frame of the focused app", "appsFocusPill"], ["Badge", "appsBadges"], ["Number in the badge", "appsCounts"], ["Lines between the groups", "appsLines"], ["Motion", "appsLively"]])
                g.toggle(name, true, {
                    "id": "L:" + key
                });
        });
        return p.sections;
    }

    function _notifications(): var {
        const p = SettingsSpec.page();
        p.section("Notifications");
        p.choice("Order", ["By app", "By time"], "By app", {
            "id": "L:notificationGrouping"
        });
        p.toggle("Text of a notification", true, {
            "id": "L:notificationPreviews"
        });
        p.section("Rules for apps", {
            "id": "L:notification-rules",
            "unless": "empty"
        });
        p.list("Steam", ["As the app asks", "5 s", "10 s", "Stays", "Hidden"], 4, {
            "action": "Remove"
        });
        p.list("Calendar", ["As the app asks", "5 s", "10 s", "Stays", "Hidden"], 3, {
            "action": "Remove"
        });
        p.buttons("New rule", ["Add"]);
        p.section("Rules for apps", {
            "variant": "empty"
        });
        p.empty("bell", "No rules for apps", "Add");
        return p.sections;
    }

    function _bell(): var {
        const p = SettingsSpec.page();
        p.section("Bell", {
            "toggle": true,
            "id": "L:bell.enabled"
        });
        p.toggle("Sound", true, {
            "id": "L:bell.audible"
        });
        p.path("File of the sound", "", "As the sound theme", {
            "id": "L:bell.soundPath",
            "play": true
        });
        p.toggle("Flash", true, {
            "id": "L:bell.visual"
        });
        p.toggle("Quiet with Do not disturb", true, {
            "id": "L:bell.respectDoNotDisturb"
        });
        return p.sections;
    }

    function _lock(): var {
        const p = SettingsSpec.page();
        p.section("Lock screen");
        p.choice("Layout", ["Centered", "Split"], "Centered", {
            "id": "L:lockLayout"
        });
        p.toggle("Media controls", false, {
            "id": "L:lockMedia"
        });
        p.toggle("Notifications", true, {
            "id": "L:lockNotifications"
        });
        return p.sections;
    }

    function _night(): var {
        const p = SettingsSpec.page();
        p.section("Night light", {
            "toggle": false,
            "id": "L:nightlight.enabled"
        });
        p.slider("Color temperature", 1000, 6500, 100, 4500, "K", {
            "id": "L:nightlight.temperature"
        });
        p.choice("Time", ["Sunset to sunrise", "Own hours", "Always"], "Own hours", {
            "id": "L:nightlight.schedule",
            "changed": "Sunset to sunrise",
            "changedFor": "sunset"
        });
        p.group("Own hours", g => {
            g.field("Start", "18:00", "", {
                "id": "L:nightlight.evening"
            });
            g.field("End", "06:00", "", {
                "id": "L:nightlight.morning"
            });
        }, {
            "unless": "sunset"
        });
        // The sunset needs a place, and no app finds the place by itself.
        p.numbers("Place", [["Latitude", -90, 90, 1, 52, "°"], ["Longitude", -180, 180, 1, 5, "°"]], {
            "id": "L:nightlight.latitude L:nightlight.longitude",
            "variant": "sunset"
        });
        p.group("Screens", g => {
            for (const name of ["DP-1", "DP-2", "HDMI-A-1"])
                g.toggle(name, true);
        }, {
            "module": "phosphor",
            "id": "C:outputs.nightLight"
        });
        return p.sections;
    }

    function _slots(): var {
        const p = SettingsSpec.page();
        const layouts = ["None", "Wide left", "Columns", "Focus", "Grid"];
        const algorithms = ["None", "Binary split", "Main and stack", "Spiral"];
        const templates = ["None", "Thirds", "Halves"];
        p.section("Layouts", {
            "id": "P:quickLayouts"
        });
        for (let slot = 1; slot <= 9; ++slot) {
            p.columns("Slot " + slot, g => {
                for (const [mode, name, items] of [["snapping", "Snapping", layouts], ["tiling", "Tiling", algorithms], ["scrolling", "Scrolling", templates]])
                    g.list(name, items, slot < items.length ? slot : 0, {
                        "mode": mode
                    });
            }, {
                "keys": "Meta+Alt+" + slot
            });
        }
        // Phosphor has its own shortcuts for the workspaces, in the table.
        p.section("Workspaces", {
            "module": "plasmazones",
            "id": "P:Workspaces.Slots"
        });
        const workspaces = ["None", "Code", "Web", "Chat", "Music"];
        for (let slot = 1; slot <= 9; ++slot) {
            p.group("Workspace slot " + slot, g => {
                g.list("Workspace", workspaces, slot < workspaces.length ? slot : 0);
                g.shortcut("Go there", "");
                g.shortcut("Move the window there", "");
            }, {
                "closed": slot > 1
            });
        }
        return p.sections;
    }

    function _keyboard(): var {
        const p = SettingsSpec.page();
        p.section("Layouts", {
            "id": "C:input.xkbLayout C:input.xkbVariant"
        });
        p.item("English (US)", {
            "sorted": true
        });
        p.item("German", {
            "sorted": true
        });
        p.buttons("New layout", ["Add"]);
        p.list("Shortcut to change the layout", ["None", "Alt+Shift", "Ctrl+Shift", "Meta+Space", "Caps Lock"], 0, {
            "id": "C:input.layoutToggleShortcut"
        });
        p.toggle("Own layout for each window", false, {
            "id": "C:input.perWindowLayout"
        });
        p.section("Keys");
        p.list("Model of the keyboard", ["Automatic", "Generic 105-key PC", "Apple"], 0, {
            "id": "C:input.xkbModel C:input.xkbRules"
        });
        p.list("Compose key", ["None", "Right Alt", "Right Meta", "Menu", "Right Ctrl", "Caps Lock"], 0, {
            "id": "C:input.composeKey"
        });
        p.buttons("More options", ["Select"], {
            "id": "C:input.xkbOptions"
        });
        p.toggle("Num Lock at the start", false, {
            "id": "C:input.numlockOnStartup"
        });
        p.slider("Repeat rate", 0, 200, 5, 25, "/s", {
            "id": "C:input.repeatRate",
            "off": "Off"
        });
        p.slider("Delay before the repeat", 100, 5000, 25, 600, "ms", {
            "id": "C:input.repeatDelayMs"
        });
        return p.sections;
    }

    // The settings of a pointer device, with a line for each kind of device.
    function _device(p: var, names: var, device: string): void {
        const each = (text, key, only, line) => p.columns(text, g => names.filter(name => only.includes(name)).forEach(name => line(g, name, {
                        "id": "C:" + (device !== "" ? device : name.toLowerCase()) + "." + key
                    })));
        const all = ["Mouse", "Touchpad", "Trackpoint", "Device"];
        const two = ["Mouse", "Touchpad", "Device"];
        each("Speed", "accelSpeed", all, (g, name, more) => g.count(name, -100, 100, 0, Object.assign({
                "unit": "%"
            }, more)));
        each("Acceleration", "accelProfile", all, (g, name, more) => g.list(name, ["Adaptive", "Flat"], 0, more));
        each("Natural scrolling", "naturalScroll", all, (g, name, more) => g.toggle(name, false, more));
        each("Speed of the scrolling", "scrollFactor", all, (g, name, more) => g.count(name, 10, 1000, 100, Object.assign({
                "unit": "%"
            }, more)));
        each("Left-handed", "leftHanded", two, (g, name, more) => g.toggle(name, false, more));
        each("Left and right together are the middle button", "middleEmulation", two, (g, name, more) => g.toggle(name, false, more));
    }

    function _devices(): var {
        const p = SettingsSpec.page();
        p.section("All devices", {
            "unless": "none"
        });
        _device(p, ["Mouse", "Touchpad", "Trackpoint"], "");
        p.columns("Button that scrolls", g => {
            g.list("Mouse", ["None", "Middle", "Back", "Forward"], 0, {
                "id": "C:mouse.scrollMethod C:mouse.scrollButton"
            });
            g.list("Trackpoint", ["None", "Middle", "Back", "Forward"], 1, {
                "id": "C:trackpoint.scrollButton"
            });
        });
        p.columns("One press locks this button", g => {
            g.toggle("Mouse", false, {
                "id": "C:mouse.scrollButtonLock"
            });
            g.toggle("Trackpoint", false, {
                "id": "C:trackpoint.scrollButtonLock"
            });
        });
        p.section("Touchpad", {
            "unless": "none"
        });
        p.choice("Touchpad", ["On", "Off with a mouse", "Off"], "On", {
            "id": "C:touchpad.sendEventsMode"
        });
        p.toggle("Tap to click", true, {
            "id": "C:touchpad.tapToClick"
        });
        p.choice("Tap and drag", ["Off", "On", "On with lock"], "On", {
            "id": "C:touchpad.tapAndDrag C:touchpad.tapDragLock"
        });
        p.choice("Tap with two and three fingers", ["Right and middle", "Middle and right"], "Right and middle", {
            "id": "C:touchpad.tapButtonMap"
        });
        p.choice("Scroll with", ["Two fingers", "The edge", "A button", "Off"], "Two fingers", {
            "id": "C:touchpad.scrollMethod"
        });
        p.choice("Click with", ["Areas", "Number of fingers", "Off"], "Areas", {
            "id": "C:touchpad.clickMethod"
        });
        p.toggle("Off while you type", true, {
            "id": "C:touchpad.disableWhileTyping"
        });
        p.section("Own settings for one device", {
            "unless": "none",
            "id": "C:devices"
        });
        p.item("Sample Trackball");
        p.list("New device", ["Sample Mouse", "Sample Touchpad"], 0, {
            "action": "Add"
        });
        p.section("No pointer device", {
            "variant": "none"
        });
        p.empty("mouse", "Connect a mouse or a touchpad");
        return p.sections;
    }

    function _tablet(): var {
        const p = SettingsSpec.page();
        const screens = ["DP-1", "DP-2", "HDMI-A-1"];
        p.section("Tablet");
        p.list("Screen", ["All screens"].concat(screens), 0, {
            "id": "C:tablet.outputName"
        });
        p.list("Rotation", _rotations, 0, {
            "id": "C:tablet.rotationDegrees"
        });
        p.toggle("Left-handed", false, {
            "id": "C:tablet.leftHanded"
        });
        p.toggle("Pen moves as a mouse", false, {
            "id": "C:tablet.relativeMode"
        });
        p.area("Area of the tablet", [0, 0, 100, 100], {
            "id": "C:tablet.regionX C:tablet.regionY C:tablet.regionW C:tablet.regionH"
        });
        p.group("Pressure of the pen", g => {
            g.slider("Smallest", 0, 95, 1, 0, "%", {
                "id": "C:tablet.pressureMin"
            });
            g.slider("Largest", 5, 100, 1, 100, "%", {
                "id": "C:tablet.pressureMax"
            });
            g.slider("Curve", 25, 400, 5, 100, "%", {
                "id": "C:tablet.pressureGamma"
            });
        });
        p.section("Touchscreen");
        p.list("Screen", ["Automatic"].concat(screens), 0, {
            "id": "C:touch.outputName"
        });
        return p.sections;
    }

    function _pointer(): var {
        const p = SettingsSpec.page();
        p.section("Pointer");
        p.list("Theme", ["Phosphor", "Breeze", "Adwaita"], 0, {
            "id": "C:cursor.theme",
            "unless": "missing"
        });
        p.list("Theme", ["Sunset", "Phosphor", "Breeze", "Adwaita"], 0, {
            "id": "C:cursor.theme",
            "missing": true,
            "variant": "missing"
        });
        p.slider("Size", 16, 96, 4, 24, "px", {
            "id": "C:cursor.size"
        });
        p.toggle("Hidden while you type", false, {
            "id": "C:cursor.hideWhenTyping A:Terminal.hideMouseWhileTyping",
            "module": "phosphor"
        });
        p.slider("Hidden after", 0, 600, 5, 0, "s", {
            "id": "C:cursor.hideAfterInactiveMs",
            "off": "Off"
        });
        p.toggle("Shake to find", false, {
            "id": "C:cursor.shakeToFind"
        });
        p.toggle("Middle click pastes", true, {
            "id": "C:input.middleClickPaste"
        });
        return p.sections;
    }

    function _gestures(): var {
        const p = SettingsSpec.page();
        const any = ["None", "Change workspace", "Overview"];
        const snap = ["No own action", "Focus the next zone", "Move to the next zone", "Swap with the next zone", "Change the layout"];
        const tile = ["No own action", "Focus the next tile", "Swap with the next tile", "Change the algorithm", "Turn the layout"];
        const strip = ["No own action", "Move the strip", "Focus the next column", "Move the column", "Swap the column"];
        p.section("", {
            "module": "plasmazones",
            "variant": "modes"
        });
        p.note("warning", "KWin also uses swipes with 3 and 4 fingers. Your gestures go before the gestures of KWin.");
        p.section("Gestures", {
            "id": "P:Gestures.Bindings"
        });
        p.toggle("Gestures of the placement modes", false, {
            "id": "P:Gestures.Enabled",
            "changed": true,
            "changedFor": "modes"
        });
        const swipe = (text, value, key, stripValue) => p.columns(text, g => {
                g.list("All modes", any, value, {
                    "id": key,
                    "module": "phosphor"
                });
                g.list("Snapping", snap, 0, {
                    "variant": "modes",
                    "mode": "snapping"
                });
                g.list("Tiling", tile, 0, {
                    "variant": "modes",
                    "mode": "tiling"
                });
                g.list("Scrolling", strip, stripValue, {
                    "variant": "modes",
                    "mode": "scrolling"
                });
            });
        swipe("3 fingers, along the strip or left and right", 0, "C:gestures.swipe3Horizontal", 1);
        swipe("3 fingers, across the strip or up and down", 0, "C:gestures.swipe3Vertical", 0);
        swipe("4 fingers, along the strip or left and right", 1, "C:gestures.swipe4Horizontal", 0);
        swipe("4 fingers, across the strip or up and down", 2, "C:gestures.swipe4Vertical", 0);
        const pinch = ["None", "Smaller", "Larger", "Float the window", "Fill the area"];
        for (const name of ["Pinch in", "Pinch out"])
            p.columns(name, g => {
                for (const mode of ["Snapping", "Tiling", "Scrolling"])
                    g.list(mode, pinch, 0, {
                        "variant": "modes",
                        "mode": mode.toLowerCase()
                    });
            });
        p.section("Movement");
        p.toggle("Natural direction of the strip", true, {
            "id": "P:Gestures.NaturalScroll",
            "mode": "scrolling"
        });
        p.columns("Opposite direction", g => {
            g.toggle("Along", false);
            g.toggle("Across", false);
        }, {
            "id": "C:gestures.invertHorizontal C:gestures.invertVertical",
            "module": "phosphor"
        });
        p.slider("Distance of a swipe", 40, 400, 5, 80, "px", {
            "id": "P:Gestures.SwipeThreshold C:gestures.swipeDistancePx"
        });
        p.slider("Size of a pinch", 8, 80, 1, 25, "%", {
            "id": "P:Gestures.PinchThreshold C:gestures.pinchThreshold"
        });
        p.slider("Speed of the strip", 20, 400, 5, 100, "%", {
            "id": "P:Gestures.PanSensitivity",
            "mode": "scrolling"
        });
        p.section("More gestures", {
            "module": "phosphor",
            "id": "C:gestures.bindings"
        });
        p.item("Pinch in with 4 fingers: Overview");
        p.buttons("New gesture", ["Add"]);
        return p.sections;
    }

    function _edges(): var {
        const p = SettingsSpec.page();
        p.section("Corners and edges");
        p.slider("Delay", 0, 2000, 50, 150, "ms", {
            "id": "C:gestures.hotCornerDelayMs",
            "off": "Off"
        });
        p.slider("Push before it starts", 0, 64, 2, 8, "px", {
            "id": "C:gestures.hotCornerBarrierPx",
            "off": "Off"
        });
        p.section("Drag to an edge");
        p.toggle("Edge changes the workspace", true, {
            "id": "C:gestures.dndEdgeWorkspaceSwitch"
        });
        p.slider("Delay", 100, 2000, 50, 450, "ms", {
            "id": "C:gestures.dndEdgeDelayMs"
        });
        return p.sections;
    }

    function _accessibility(): var {
        const p = SettingsSpec.page();
        p.section("Zoom");
        p.slider("Zoom", 100, 1600, 25, 100, "%", {
            "id": "C:accessibility.zoom",
            "off": "Off"
        });
        p.slider("Step of the zoom", 5, 400, 5, 25, "%", {
            "id": "C:accessibility.zoomStep"
        });
        p.choice("Zoom follows", ["Pointer in the center", "In proportion", "At the edge", "Does not follow"], "Pointer in the center", {
            "id": "C:accessibility.zoomTracking C:accessibility.followPointer"
        });
        p.section("Colors and motion");
        p.choice("Colors", ["Normal", "Gray", "Inverted", "Gray and inverted"], "Normal", {
            "id": "C:accessibility.invertColors C:accessibility.grayscale"
        });
        p.toggle("Reduced motion", false, {
            "id": "C:accessibility.reducedMotion"
        });
        return p.sections;
    }

    function _idle(): var {
        const p = SettingsSpec.page();
        const time = (text, key, ac, battery, also) => p.group(text, g => {
                g.slider("Plugged in", 0, 240, 1, ac, "min", {
                    "off": "Never",
                    "id": `L:idle.ac.${key}${also ?? ""}`
                });
                g.slider("On battery", 0, 240, 1, battery, "min", {
                    "off": "Never",
                    "id": `L:idle.battery.${key}`,
                    "unless": "none"
                });
            });
        p.section("With no input");
        time("Dim the screens", "dim", 4, 2);
        time("Lock the session", "lock", 5, 3, " C:session.idleLockTimeoutSec");
        time("Turn the screens off", "dpms", 10, 5, " C:session.idleDpmsTimeoutSec");
        time("Suspend", "suspend", 0, 10);
        p.section("Lock");
        p.toggle("Lock before suspend", true, {
            "id": "C:session.lockBeforeSleep"
        });
        p.list("Lock program", ["The shell", "Command…"], 0, {
            "id": "C:session.lockCommand",
            "action": "Lock now"
        });
        return p.sections;
    }

    function _battery(): var {
        const p = SettingsSpec.page();
        p.section("Battery", {
            "variant": "none"
        });
        p.empty("battery", "This computer has no battery");
        p.section("Battery", {
            "unless": "none"
        });
        p.slider("Low battery", 2, 50, 1, 15, "%", {
            "id": "L:power-policy.low"
        });
        p.slider("Critical battery", 1, 49, 1, 5, "%", {
            "id": "L:power-policy.critical"
        });
        p.choice("At a critical battery", ["Suspend", "Hibernate", "No action"], "Suspend", {
            "id": "L:power-policy.action"
        });
        p.slider("Wait before this action", 0, 300, 5, 30, "s", {
            "id": "L:power-policy.grace",
            "off": "Off"
        });
        p.toggle("Also when an app keeps the computer on", true, {
            "id": "L:power-policy.overrideInhibitors"
        });
        return p.sections;
    }

    function _startup(): var {
        const p = SettingsSpec.page();
        p.section("Apps");
        p.toggle("Apps that start by themselves", true, {
            "id": "C:startup.xdgAutostart"
        });
        p.section("Commands", {
            "id": "C:startup.execOnce C:startup.execOnReload",
            "unless": "empty"
        });
        p.list("lambent", ["Once", "After each reload"], 0, {
            "action": "Remove"
        });
        p.list("kanshictl reload", ["Once", "After each reload"], 1, {
            "action": "Remove"
        });
        p.buttons("New command", ["Add"]);
        p.section("Commands", {
            "variant": "empty"
        });
        p.empty("commands", "No commands", "Add");
        return p.sections;
    }

    function _environment(): var {
        const p = SettingsSpec.page();
        p.section("Variables", {
            "id": "C:startup.environment"
        });
        p.item("MOZ_ENABLE_WAYLAND = 1");
        p.item("SDL_VIDEODRIVER = wayland");
        p.buttons("New variable", ["Add"]);
        return p.sections;
    }

    function _graphics(): var {
        const p = SettingsSpec.page();
        p.section("X11 apps", {
            "module": "phosphor"
        });
        p.note("info", "Start the session again to turn X11 apps on or off.");
        p.toggle("X11 apps", true, {
            "id": "C:xwayland.enabled"
        });
        p.choice("Scale", ["The app", "Phosphor", "No scale"], "The app", {
            "id": "C:xwayland.scaleMode"
        });
        p.section("Graphics");
        p.list("Graphics card", ["Automatic", "AMD Radeon RX 7800 XT", "Intel UHD 770"], 0, {
            "id": "P:Rendering.Gpu C:render.primaryGpu"
        });
        p.toggle("Explicit sync", true, {
            "id": "C:render.explicitSync",
            "module": "phosphor"
        });
        p.choice("Pointer from the graphics card", ["Automatic", "Off"], "Automatic", {
            "id": "C:cursor.hardwarePolicy",
            "module": "phosphor"
        });
        return p.sections;
    }

    function _plugins(): var {
        const p = SettingsSpec.page();
        p.section("Plugins", {
            "toggle": true,
            "id": "C:plugins.paths"
        });
        p.toggle("Window tags", true, {
            "id": "C:plugins.enabled"
        });
        p.toggle("Focus history", false, {
            "id": "C:plugins.disabled"
        });
        p.more("Limits of a plugin", g => {
            g.slider("Time", 10, 5000, 10, 100, "ms", {
                "id": "C:plugins.timeoutMs"
            });
            g.slider("Memory", 1, 256, 1, 16, "MiB", {
                "id": "C:plugins.memoryCapMiB"
            });
        });
        p.section("Folders", {
            "id": "C:plugins.paths"
        });
        p.item("/usr/share/phosphor/plugins");
        p.buttons("New folder", ["Add"]);
        return p.sections;
    }

    function _configuration(): var {
        const p = SettingsSpec.page();
        p.section("", {
            "variant": "error"
        });
        p.note("error", "Line 42 of the file of Phosphor is not correct. Phosphor uses its last correct values.", "Open the file");
        p.section("Files");
        for (const [name, module] of [["Window placement", "placement"], ["Phosphor", "phosphor"], ["Lambent", "lambent"], ["Afterglow", "afterglow"]])
            p.buttons(name, ["Open the file"], {
                "module": module
            });
        p.toggle("Reload after a change of a file", true, {
            "id": "C:root.configWatchReload",
            "module": "phosphor"
        });
        p.section("All settings");
        p.buttons("Backup", ["Export", "Import"]);
        p.buttons("Default values", ["Reset all"]);
        return p.sections;
    }
}
