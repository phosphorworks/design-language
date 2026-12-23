// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The rows of the pages below Appearance, and the planned parts of Phosphor. SettingsSpec builds them, and
// SettingsModel collects them. `id` has the keys of the configuration of the owner. P is the window placement, and C is
// Phosphor. L is the shell, and A is the terminal.
QtObject {
    readonly property var pages: ({
            "wallpaper": _wallpaper(),
            "style/Look": _style(),
            "fonts": _fonts(),
            "windows/Borders and gaps": _borders(),
            "windows/Title bars": _titleBars(),
            "windows/Effects": _effects(),
            "windows/Privacy": _privacy(),
            "windows/Groups": _groups(),
            "surfaces": _surfaces(),
            "overlays/Look": _overlays(),
            "overlays/On-screen displays": _osd(),
            "animations-general": _animations(),
            "animations-transitions/Windows": _focused(),
            "shaders": _shaders(),
            "workspaces/Tags and scratchpads": _tags()
        })

    function _wallpaper(): var {
        const p = SettingsSpec.page();
        p.section("Picture");
        p.choice("Position of the picture", ["Fill", "Fit", "Stretch", "Center"], "Fill", {
            "id": "L:wallpapers"
        });
        p.section("Colors");
        p.toggle("Colors from the wallpaper", false, {
            "id": "L:palette L:wallpaperColors",
            "changed": true,
            "changedFor": "colors"
        });
        p.list("Kind of the colors", ["Automatic", "Calm", "Vivid", "One color", "True to the picture"], 0, {
            "id": "L:wallpaperScheme",
            "needs": "colors"
        });
        p.choice("Tint of the surfaces", ["Off", "Low", "Medium", "High"], "Medium", {
            "id": "L:surfaceTint"
        });
        return p.sections;
    }

    function _style(): var {
        const p = SettingsSpec.page();
        p.section("Colors");
        p.swatches("Accent", {
            "id": "L:accent"
        });
        p.swatches("Color of the focus frame", {
            "id": "L:focusStop",
            "auto": true
        });
        p.choice("Dark mode", ["On", "Off", "As the system"], "On", {
            "id": "L:colorMode L:followSystemColorScheme C:appearance.portalColorScheme"
        });
        p.section("Surfaces");
        p.choice("Material", ["Glass", "Solid"], "Glass", {
            "id": "L:material"
        });
        p.toggle("Glow at the edges", true, {
            "id": "L:glow"
        });
        p.choice("Density", ["Comfortable", "Compact"], "Comfortable", {
            "id": "L:density C:decorations.compact"
        });
        p.slider("Corner radius of the shell", 4, 30, 1, 18, "px", {
            "id": "L:radius"
        });
        return p.sections;
    }

    function _fonts(): var {
        const p = SettingsSpec.page();
        p.section("Text");
        p.list("Interface font", ["Manrope", "Inter", "Noto Sans"], 0, {
            "id": "C:appearance.interfaceFont L:uiFont"
        });
        p.slider("Text size", 90, 115, 1, 100, "%", {
            "id": "L:textScale C:appearance.interfaceFontSize"
        });
        p.list("Fixed-width font", ["JetBrains Mono", "Fira Code", "Iosevka"], 0, {
            "id": "C:appearance.fixedWidthFont L:monoFont"
        });
        p.slider("Size of the fixed-width font", 6, 36, 1, 10, "pt", {
            "id": "C:appearance.fixedWidthFontSize"
        });
        p.section("Drawing", {
            "module": "phosphor"
        });
        p.choice("Smooth edges", ["Gray", "RGB", "BGR", "Off"], "Gray", {
            "id": "C:appearance.subpixelRendering"
        });
        p.choice("Hinting", ["Off", "Light", "Medium", "Full"], "Light", {
            "id": "C:appearance.fontHinting"
        });
        p.section("Icons", {
            "module": "phosphor"
        });
        p.list("Icons", ["Breeze Dark", "Breeze", "Papirus"], 0, {
            "id": "C:appearance.iconTheme"
        });
        return p.sections;
    }

    function _borders(): var {
        const p = SettingsSpec.page();
        const two = (text, from, to, floating, placed, id) => p.columns(text, g => {
                g.count("Floating", from, to, floating, {
                    "unit": "px"
                });
                g.count("Placed", from, to, placed, {
                    "unit": "px"
                });
            }, {
                "id": id
            });
        p.section("Borders");
        const scopes = ["Placed windows", "Normal windows", "All windows", "Off"];
        p.choice("Borders", scopes, "Placed windows", {
            "id": "P:Windows.ShowBorder P:Windows.BorderScope",
            "module": "plasmazones"
        });
        p.choice("Borders", scopes, "All windows", {
            "id": "C:decorations.enabled",
            "module": "phosphor"
        });
        two("Width", 0, 20, 1, 2, "P:Windows.Width C:decorations.borderWidth C:decorations.inactiveBorderWidth");
        two("Corner radius", 0, 50, 14, 10, "P:Windows.Radius C:decorations.cornerRadii");
        p.columns("Color", g => {
            g.color("Focused");
            g.color("Others");
        }, {
            "id": "P:Windows.BorderColorActive P:Windows.BorderColorInactive C:decorations.activeBorderColor C:decorations.inactiveBorderColor"
        });
        p.section("Gaps", {
            "screens": true
        });
        p.slider("Gap between windows", 0, 200, 1, 8, "px", {
            "id": "P:Gaps.Inner L:gap",
            "changed": 12
        });
        p.slider("Gap at the edges", 0, 200, 1, 8, "px", {
            "id": "P:Gaps.Outer"
        });
        p.toggle("Own gap for each edge", false, {
            "id": "P:Gaps.UsePerSide",
            "changed": true,
            "changedFor": "edges"
        });
        p.columns("Edges", g => {
            for (const edge of ["Top", "Bottom", "Left", "Right"])
                g.count(edge, 0, 200, 8, {
                    "unit": "px"
                });
        }, {
            "id": "P:Gaps.Top P:Gaps.Bottom P:Gaps.Left P:Gaps.Right",
            "variant": "edges"
        });
        return p.sections;
    }

    function _titleBars(): var {
        const p = SettingsSpec.page();
        const actions = ["None", "Maximize", "Roll up", "Minimize", "Close", "Pin", "Lower", "Fullscreen"];
        p.section("Title bars");
        p.choice("Title bars", ["All windows", "Floating windows", "Only dialogs", "No windows"], "All windows", {
            "id": "P:Windows.HideTitleBars P:Windows.TitleBarScope"
        });
        p.section("Look", {
            "module": "phosphor"
        });
        p.choice("Who draws the title bar", ["The desktop", "The app", "Automatic"], "The desktop", {
            "id": "C:decorations.mode"
        });
        p.slider("Height", 0, 128, 1, 36, "px", {
            "id": "C:decorations.titleBarHeight"
        });
        p.columns("Color", g => {
            g.color("Focused");
            g.color("Others");
        }, {
            "id": "C:decorations.activeTitleColor C:decorations.inactiveTitleColor"
        });
        p.section("Buttons", {
            "module": "phosphor"
        });
        p.chips("Buttons at the left", [], {
            "id": "C:decorations.leftButtons"
        });
        p.chips("Buttons at the right", ["Minimize", "Maximize", "Close"], {
            "id": "C:decorations.rightButtons"
        });
        p.section("Mouse on the title bar", {
            "module": "phosphor"
        });
        p.list("Double click", actions, 1, {
            "id": "C:windows.titlebarDoubleClick"
        });
        p.list("Middle click", actions, 6, {
            "id": "C:windows.titlebarMiddleClick"
        });
        p.columns("Wheel", g => {
            g.list("Up", actions, 0);
            g.list("Down", actions, 0);
        }, {
            "id": "C:windows.titlebarWheelUp C:windows.titlebarWheelDown"
        });
        return p.sections;
    }

    function _effects(): var {
        const p = SettingsSpec.page();
        p.section("Blur");
        p.toggle("Blur", true, {
            "id": "C:effects.blurEnabled",
            "module": "phosphor"
        });
        p.choice("Quality of the blur", ["Low", "Balanced", "High"], "Balanced", {
            "id": "P:Decorations.Performance.BlurScaleMultiplier"
        });
        p.slider("Strength of the blur", 0, 64, 1, 12, "px", {
            "id": "C:effects.blurRadiusPx C:effects.blurStrength",
            "module": "phosphor",
            "off": "Off"
        });
        p.more("More blur settings", g => {
            g.slider("Noise", 0, 25, 1, 0, "%", {
                "id": "C:effects.blurNoise"
            });
            g.slider("Brightness", 20, 200, 5, 100, "%", {
                "id": "C:effects.blurBrightness"
            });
            g.slider("Contrast", 20, 200, 5, 100, "%", {
                "id": "C:effects.blurContrast"
            });
            g.slider("Saturation", 0, 200, 5, 100, "%", {
                "id": "C:effects.blurSaturation"
            });
        }, {
            "module": "phosphor"
        });
        p.section("Shadows", {
            "module": "phosphor",
            "toggle": true,
            "id": "C:decorations.shadowEnabled C:effects.analyticShadows"
        });
        p.slider("Size", 0, 128, 1, 16, "px", {
            "id": "C:decorations.shadowRadius"
        });
        p.more("Position and color", g => {
            g.slider("From left to right", -64, 64, 1, 0, "px", {
                "id": "C:decorations.shadowOffsetX"
            });
            g.slider("From top to bottom", -64, 64, 1, 4, "px", {
                "id": "C:decorations.shadowOffsetY"
            });
            g.color("Color", undefined, {
                "id": "C:decorations.shadowColor"
            });
        });
        p.section("Fade and tint", {
            "module": "plasmazones"
        });
        p.choice("Fade and tint", ["Placed windows", "Normal windows", "All windows", "Off"], "Off", {
            "id": "P:Windows.ShowOpacityTint P:Windows.OpacityTintScope"
        });
        p.slider("Opacity", 10, 100, 1, 100, "%", {
            "id": "P:Windows.Opacity",
            "disabled": true
        });
        p.slider("Strength of the tint", 0, 100, 1, 0, "%", {
            "id": "P:Windows.TintStrength",
            "disabled": true
        });
        p.color("Color of the tint", undefined, {
            "id": "P:Windows.TintColor",
            "disabled": true
        });
        p.section("Windows without the focus", {
            "module": "phosphor"
        });
        p.slider("Dim windows without the focus", 0, 85, 5, 0, "%", {
            "id": "C:windows.inactiveDimStrength",
            "off": "Off"
        });
        p.section("Wobbly windows", {
            "module": "phosphor",
            "toggle": false,
            "id": "C:effects.wobblyEnabled"
        });
        p.slider("Stiffness", 2, 40, 1, 15, "%", {
            "id": "C:effects.wobblyStiffness"
        });
        p.slider("Drag", 50, 98, 1, 80, "%", {
            "id": "C:effects.wobblyDrag"
        });
        return p.sections;
    }

    function _privacy(): var {
        const p = SettingsSpec.page();
        p.section("Apps that screen capture does not show", {
            "id": "C:privacy.screencastBlockAppIds",
            "unless": "empty"
        });
        p.item("Password safe");
        p.item("Bank");
        p.buttons("New app", ["Select a window"]);
        p.section("Apps that screen capture does not show", {
            "variant": "empty"
        });
        p.empty("eyeOff", "No apps", "Select a window");
        p.section("Private windows", {
            "planned": true
        });
        p.choice("Picture in a capture", ["Black", "Blur", "Icon of the app"], "Black");
        p.toggle("Notifications", true);
        return p.sections;
    }

    function _groups(): var {
        const p = SettingsSpec.page();
        p.section("Window groups", {
            "planned": true
        });
        p.choice("Tabs of a group", ["Automatic", "Always", "Never"], "Automatic");
        p.toggle("Wheel changes the tab", true);
        p.toggle("A locked group stays locked", false);
        p.section("Picture in picture", {
            "planned": true
        });
        p.choice("Corner", ["Top left", "Top right", "Bottom left", "Bottom right"], "Bottom right");
        p.slider("Width", 15, 45, 1, 24, "%");
        p.toggle("On all workspaces", true);
        p.toggle("Clicks go through with the key Meta", true);
        return p.sections;
    }

    function _surfaces(): var {
        const p = SettingsSpec.page();
        p.section("Movement of the decorations");
        p.toggle("Animate only the focused window", true, {
            "id": "P:Decorations.Performance.AnimateFocusedOnly"
        });
        p.toggle("Stop below a fullscreen window", true, {
            "id": "P:Decorations.Performance.SuppressWhileFullscreen"
        });
        p.slider("Stop after a time with no input", 5, 3600, 5, 30, "s", {
            "id": "P:Decorations.Performance.PauseWhenIdle P:Decorations.Performance.IdleTimeoutSec",
            "last": "Never"
        });
        return p.sections;
    }

    function _overlays(): var {
        const p = SettingsSpec.page();
        p.section("Zones", {
            "mode": "snapping"
        });
        p.choice("Zones while you drag", ["Full size", "Small picture"], "Full size", {
            "id": "P:Snapping.Effects.OverlayDisplayMode"
        });
        p.columns("Color", g => {
            g.color("Below the pointer");
            g.color("Other zones");
            g.color("Border");
        }, {
            "id": "P:Snapping.Zones.Colors.Highlight P:Snapping.Zones.Colors.Inactive P:Snapping.Zones.Colors.Border"
        });
        p.columns("Opacity", g => {
            g.count("Below the pointer", 0, 100, 30, {
                "unit": "%"
            });
            g.count("Other zones", 0, 100, 45, {
                "unit": "%"
            });
        }, {
            "id": "P:Snapping.Zones.Opacity.Active P:Snapping.Zones.Opacity.Inactive"
        });
        p.toggle("Flash after a change of layout", true, {
            "id": "P:Snapping.Effects.FlashOnSwitch"
        });
        p.section("Zones and the drop indicator", {
            "mode": ["snapping", "scrolling"]
        });
        p.slider("Border width", 0, 10, 1, 2, "px", {
            "id": "P:Snapping.Zones.Border.Width P:Scrolling.DropIndicator.Width"
        });
        p.slider("Corner radius", 0, 50, 1, 10, "px", {
            "id": "P:Snapping.Zones.Border.Radius P:Scrolling.DropIndicator.Radius"
        });
        p.section("Numbers in the zones", {
            "toggle": true,
            "id": "P:Snapping.Effects.ShowNumbers",
            "mode": "snapping"
        });
        p.font("Font of the numbers", "Manrope Bold", {
            "id": "P:Snapping.Zones.Labels.FontFamily P:Snapping.Zones.Labels.FontWeight P:Snapping.Zones.Labels.FontItalic P:Snapping.Zones.Labels.FontUnderline P:Snapping.Zones.Labels.FontStrikeout"
        });
        p.slider("Size of the numbers", 25, 300, 5, 100, "%", {
            "id": "P:Snapping.Zones.Labels.FontSizeScale"
        });
        p.color("Color of the numbers", undefined, {
            "id": "P:Snapping.Zones.Labels.FontColor"
        });
        p.section("Drop indicator of the strip", {
            "toggle": true,
            "id": "P:Scrolling.DropIndicator.Enabled",
            "mode": "scrolling"
        });
        p.columns("Color of the indicator", g => {
            g.color("Fill");
            g.color("Border");
        }, {
            "id": "P:Scrolling.DropIndicator.Color P:Scrolling.DropIndicator.BorderColor"
        });
        p.slider("Opacity of the indicator", 0, 100, 1, 25, "%", {
            "id": "P:Scrolling.DropIndicator.Opacity"
        });
        return p.sections;
    }

    function _osd(): var {
        const p = SettingsSpec.page();
        p.section("On-screen displays", {
            "toggle": true,
            "id": "P:Snapping.Effects.ShowOsd"
        });
        p.toggle("A new layout", true, {
            "id": "P:Snapping.Effects.OsdOnLayoutSwitch"
        });
        p.toggle("A new workspace", true, {
            "id": "P:Snapping.Effects.OsdOnDesktopSwitch"
        });
        p.toggle("A move with the keyboard", true, {
            "id": "P:Snapping.Effects.NavigationOsd"
        });
        p.section("Animation and look");
        p.link("Animation", "Transitions");
        p.link("Decorations", "Surfaces");
        return p.sections;
    }

    function _animations(): var {
        const p = SettingsSpec.page();
        p.section("Animations", {
            "toggle": true,
            "id": "P:Animations.Enabled L:motion"
        });
        p.curve("Curve", "Smooth", {
            "id": "P:Animations.Profile"
        });
        p.slider("Duration", 50, 2000, 10, 320, "ms", {
            "id": "C:effects.layoutTransitionMs C:effects.workspaceSwitchMs C:effects.windowAnimMs",
            "changed": 200
        });
        p.slider("Duration of the focus fade", 0, 1000, 10, 160, "ms", {
            "id": "P:Windows.FocusFadeDuration C:windows.inactiveDimDurationMs",
            "off": "Off"
        });
        p.section("More than one window");
        p.choice("Order", ["All at once", "One by one"], "One by one", {
            "id": "P:Animations.Profile"
        });
        p.slider("Delay between windows", 10, 200, 5, 40, "ms", {
            "id": "P:Animations.Profile"
        });
        return p.sections;
    }

    function _focused(): var {
        const p = SettingsSpec.page();
        p.section("Focus");
        p.choice("Animation of the focus", ["Always", "When covered", "Only the revealed part"], "Always", {
            "id": "P:Animations.FocusedMode"
        });
        return p.sections;
    }

    function _shaders(): var {
        const p = SettingsSpec.page();
        p.section("Shaders");
        p.slider("Frame rate", 30, 144, 1, 60, "fps", {
            "id": "P:Shaders.FrameRate A:Audio.framerate"
        });
        p.section("React to audio", {
            "toggle": false,
            "id": "P:Shaders.Audio.Enabled A:Audio.enabled"
        });
        p.list("Source of the audio", ["Default output", "Speakers", "Headphones", "Microphone"], 0, {
            "id": "P:Shaders.Audio.InputSource A:Audio.inputSource"
        });
        p.slider("Bars", 16, 256, 8, 64, "", {
            "id": "P:Shaders.Audio.Bars"
        });
        p.toggle("Automatic gain", true, {
            "id": "P:Shaders.Audio.Autosens"
        });
        p.slider("Sensitivity", 10, 500, 5, 100, "%", {
            "id": "P:Shaders.Audio.Sensitivity"
        });
        p.choice("Channels", ["Stereo", "Mono", "Left", "Right"], "Stereo", {
            "id": "P:Shaders.Audio.ChannelMode"
        });
        p.more("Smoothing", g => {
            g.slider("Noise", 0, 100, 1, 77, "%", {
                "id": "P:Shaders.Audio.NoiseReduction A:Audio.smoothing"
            });
            g.slider("Extra", 0, 95, 1, 50, "%", {
                "id": "P:Shaders.Audio.ExtraSmoothing A:Audio.extraSmoothing"
            });
        });
        p.more("Frequencies", g => {
            g.slider("Lowest", 20, 500, 10, 50, "Hz", {
                "id": "P:Shaders.Audio.LowerCutoffHz A:Audio.lowerCutoff"
            });
            g.slider("Highest", 1000, 20000, 100, 10000, "Hz", {
                "id": "P:Shaders.Audio.HigherCutoffHz A:Audio.higherCutoff"
            });
        });
        p.more("Shape of the bars", g => {
            for (const shape of ["Reverse", "Monstercat", "Waves"])
                g.toggle(shape, false, {
                    "id": "P:Shaders.Audio." + shape
                });
        });
        return p.sections;
    }

    // Tags, project sessions and scratchpads are plans of phosphor-works/workspace#106.
    function _tags(): var {
        const p = SettingsSpec.page();
        p.section("Tags", {
            "planned": true
        });
        p.choice("Windows that show", ["Any active tag", "All active tags"], "Any active tag");
        p.toggle("Active tags in the bar", true);
        p.chips("Tags of a new workspace", ["code", "review", "docs"]);
        p.section("Project sessions", {
            "planned": true
        });
        p.list("Active project", ["Phosphor", "Lambent", "Afterglow"], 0);
        p.toggle("Modes and tags in the session", true);
        p.buttons("Session of now", ["Save"]);
        p.section("Scratchpads", {
            "planned": true
        });
        p.choice("First match", ["Project", "Workspace", "Everywhere"], "Project");
        p.choice("Edge of the screen", ["Top", "Bottom"], "Top");
        p.slider("Width", 30, 100, 1, 72, "%");
        p.slider("Height", 20, 80, 1, 48, "%");
        p.toggle("Hidden after the focus moves away", false);
        p.shortcut("Terminal", "Meta+`");
        p.shortcut("Notes", "Meta+N");
        return p.sections;
    }
}
