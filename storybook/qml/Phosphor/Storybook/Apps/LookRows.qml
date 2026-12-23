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
        p.choice("Scaling", ["Fill", "Fit", "Stretch", "Center"], "Fill", {
            "id": "L:wallpapers"
        });
        p.section("Colors");
        p.toggle("Colors from wallpaper", false, {
            "id": "L:palette L:wallpaperColors",
            "changed": true,
            "changedFor": "colors"
        });
        p.list("Color style", ["Automatic", "Calm", "Vivid", "One color", "True to picture"], 0, {
            "id": "L:wallpaperScheme",
            "needs": "colors"
        });
        p.choice("Surface tint", ["Off", "Low", "Medium", "High"], "Medium", {
            "id": "L:surfaceTint"
        });
        return p.sections;
    }

    function _style(): var {
        const p = SettingsSpec.page();
        p.section("Colors");
        p.swatches("Accent color", {
            "id": "L:accent"
        });
        p.swatches("Focus frame color", {
            "id": "L:focusStop",
            "auto": true
        });
        p.choice("Dark mode", ["On", "Off", "Follow system"], "On", {
            "id": "L:colorMode L:followSystemColorScheme C:appearance.portalColorScheme"
        });
        p.section("Surfaces");
        p.choice("Material", ["Glass", "Solid"], "Glass", {
            "id": "L:material"
        });
        p.toggle("Edge glow", true, {
            "id": "L:glow"
        });
        p.choice("Density", ["Comfortable", "Compact"], "Comfortable", {
            "id": "L:density C:decorations.compact"
        });
        p.slider("Shell corner radius", 4, 30, 1, 18, "px", {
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
        p.slider("Fixed-width font size", 6, 36, 1, 10, "pt", {
            "id": "C:appearance.fixedWidthFontSize"
        });
        p.section("Rendering", {
            "module": "phosphor"
        });
        p.choice("Font smoothing", ["Grayscale", "RGB", "BGR", "Off"], "Grayscale", {
            "id": "C:appearance.subpixelRendering"
        });
        p.choice("Hinting", ["Off", "Light", "Medium", "Full"], "Light", {
            "id": "C:appearance.fontHinting"
        });
        p.section("Icons", {
            "module": "phosphor"
        });
        p.list("Icon theme", ["Breeze Dark", "Breeze", "Papirus"], 0, {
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
        p.choice("Show on", scopes, "Placed windows", {
            "id": "P:Windows.ShowBorder P:Windows.BorderScope",
            "module": "plasmazones"
        });
        p.choice("Show on", scopes, "All windows", {
            "id": "C:decorations.enabled",
            "module": "phosphor"
        });
        two("Width", 0, 20, 1, 2, "P:Windows.Width C:decorations.borderWidth C:decorations.inactiveBorderWidth");
        two("Corner radius", 0, 50, 14, 10, "P:Windows.Radius C:decorations.cornerRadii");
        p.columns("Color", g => {
            g.color("Focused", "accent");
            g.color("Unfocused", "muted");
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
        p.slider("Gap at screen edges", 0, 200, 1, 8, "px", {
            "id": "P:Gaps.Outer"
        });
        p.toggle("Custom gap for each edge", false, {
            "id": "P:Gaps.UsePerSide",
            "changed": true,
            "changedFor": "edges"
        });
        p.columns("Edge gaps", g => {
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
        const actions = ["None", "Maximize", "Roll up", "Minimize", "Close", "On all workspaces", "Lower", "Fullscreen"];
        p.section("Title bars");
        p.choice("Show on", ["All windows", "Floating windows", "Dialogs only", "Off"], "All windows", {
            "id": "P:Windows.HideTitleBars P:Windows.TitleBarScope"
        });
        p.section("Appearance", {
            "module": "phosphor"
        });
        p.choice("Drawn by", ["Desktop", "App", "Automatic"], "Desktop", {
            "id": "C:decorations.mode"
        });
        p.slider("Height", 0, 128, 1, 36, "px", {
            "id": "C:decorations.titleBarHeight"
        });
        p.columns("Color", g => {
            g.color("Focused", "card");
            g.color("Unfocused", "surface");
        }, {
            "id": "C:decorations.activeTitleColor C:decorations.inactiveTitleColor"
        });
        p.section("Buttons", {
            "module": "phosphor"
        });
        p.chips("Left buttons", [], {
            "id": "C:decorations.leftButtons"
        });
        p.chips("Right buttons", ["Minimize", "Maximize", "Close"], {
            "id": "C:decorations.rightButtons"
        });
        p.section("Title bar mouse actions", {
            "module": "phosphor"
        });
        p.list("Double-click", actions, 1, {
            "id": "C:windows.titlebarDoubleClick"
        });
        p.list("Middle-click", actions, 6, {
            "id": "C:windows.titlebarMiddleClick"
        });
        p.columns("Scroll wheel", g => {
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
        p.toggle("Enable", true, {
            "id": "C:effects.blurEnabled",
            "module": "phosphor"
        });
        p.choice("Blur quality", ["Low", "Balanced", "High"], "Balanced", {
            "id": "P:Decorations.Performance.BlurScaleMultiplier"
        });
        p.slider("Blur strength", 0, 64, 1, 12, "px", {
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
            g.slider("Horizontal offset", -64, 64, 1, 0, "px", {
                "id": "C:decorations.shadowOffsetX"
            });
            g.slider("Vertical offset", -64, 64, 1, 4, "px", {
                "id": "C:decorations.shadowOffsetY"
            });
            g.color("Color", "shade", {
                "id": "C:decorations.shadowColor"
            });
        });
        p.section("Opacity and tint", {
            "module": "plasmazones"
        });
        p.choice("Apply to", ["Placed windows", "Normal windows", "All windows", "Off"], "Off", {
            "id": "P:Windows.ShowOpacityTint P:Windows.OpacityTintScope"
        });
        p.slider("Opacity", 10, 100, 1, 100, "%", {
            "id": "P:Windows.Opacity",
            "disabled": true
        });
        p.slider("Tint strength", 0, 100, 1, 0, "%", {
            "id": "P:Windows.TintStrength",
            "disabled": true
        });
        p.color("Tint color", "accent", {
            "id": "P:Windows.TintColor",
            "disabled": true
        });
        p.section("Unfocused windows", {
            "module": "phosphor"
        });
        p.slider("Dimming", 0, 85, 5, 0, "%", {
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
        p.section("Hidden from screen capture", {
            "id": "C:privacy.screencastBlockAppIds",
            "unless": "empty"
        });
        p.item("Password safe");
        p.item("Bank");
        p.buttons("Add app", ["Select window"]);
        p.section("Hidden from screen capture", {
            "variant": "empty"
        });
        p.empty("eyeOff", "No apps", "Select window");
        p.section("Private windows", {
            "planned": true
        });
        p.choice("Shown in captures as", ["Black", "Blur", "App icon"], "Black");
        p.toggle("Notifications", true);
        return p.sections;
    }

    function _groups(): var {
        const p = SettingsSpec.page();
        p.section("Window groups", {
            "planned": true
        });
        p.choice("Tab bar", ["Automatic", "Always", "Never"], "Automatic");
        p.toggle("Scroll to switch tabs", true);
        p.toggle("Keep new windows out of locked groups", false);
        p.section("Picture in picture", {
            "planned": true
        });
        p.choice("Corner", ["Top left", "Top right", "Bottom left", "Bottom right"], "Bottom right");
        p.slider("Width", 15, 45, 1, 24, "%");
        p.toggle("On all workspaces", true);
        p.toggle("Click through with Meta", true);
        return p.sections;
    }

    function _surfaces(): var {
        const p = SettingsSpec.page();
        p.section("Decoration animation");
        p.toggle("Animate focused window only", true, {
            "id": "P:Decorations.Performance.AnimateFocusedOnly"
        });
        p.toggle("Pause while a window is fullscreen", true, {
            "id": "P:Decorations.Performance.SuppressWhileFullscreen"
        });
        p.slider("Pause after inactivity", 5, 3600, 5, 30, "s", {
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
        p.choice("Zone style", ["Full zones", "Compact preview"], "Full zones", {
            "id": "P:Snapping.Effects.OverlayDisplayMode"
        });
        p.columns("Color", g => {
            g.color("Under pointer", "accent");
            g.color("Other zones", "muted");
            g.color("Border", "accent");
        }, {
            "id": "P:Snapping.Zones.Colors.Highlight P:Snapping.Zones.Colors.Inactive P:Snapping.Zones.Colors.Border"
        });
        p.columns("Opacity", g => {
            g.count("Under pointer", 0, 100, 30, {
                "unit": "%"
            });
            g.count("Other zones", 0, 100, 45, {
                "unit": "%"
            });
        }, {
            "id": "P:Snapping.Zones.Opacity.Active P:Snapping.Zones.Opacity.Inactive"
        });
        p.toggle("Flash on layout change", true, {
            "id": "P:Snapping.Effects.FlashOnSwitch"
        });
        p.section("Zones and drop indicator", {
            "mode": ["snapping", "scrolling"]
        });
        p.slider("Border width", 0, 10, 1, 2, "px", {
            "id": "P:Snapping.Zones.Border.Width P:Scrolling.DropIndicator.Width"
        });
        p.slider("Corner radius", 0, 50, 1, 10, "px", {
            "id": "P:Snapping.Zones.Border.Radius P:Scrolling.DropIndicator.Radius"
        });
        p.section("Zone numbers", {
            "toggle": true,
            "id": "P:Snapping.Effects.ShowNumbers",
            "mode": "snapping"
        });
        p.font("Number font", "Manrope Bold", {
            "id": "P:Snapping.Zones.Labels.FontFamily P:Snapping.Zones.Labels.FontWeight P:Snapping.Zones.Labels.FontItalic P:Snapping.Zones.Labels.FontUnderline P:Snapping.Zones.Labels.FontStrikeout"
        });
        p.slider("Number size", 25, 300, 5, 100, "%", {
            "id": "P:Snapping.Zones.Labels.FontSizeScale"
        });
        p.color("Number color", "text", {
            "id": "P:Snapping.Zones.Labels.FontColor"
        });
        p.section("Drop indicator", {
            "toggle": true,
            "id": "P:Scrolling.DropIndicator.Enabled",
            "mode": "scrolling"
        });
        p.columns("Color", g => {
            g.color("Fill", "accent");
            g.color("Border", "accent");
        }, {
            "id": "P:Scrolling.DropIndicator.Color P:Scrolling.DropIndicator.BorderColor"
        });
        p.slider("Opacity", 0, 100, 1, 25, "%", {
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
        p.toggle("Layout change", true, {
            "id": "P:Snapping.Effects.OsdOnLayoutSwitch"
        });
        p.toggle("Workspace change", true, {
            "id": "P:Snapping.Effects.OsdOnDesktopSwitch"
        });
        p.toggle("Keyboard navigation", true, {
            "id": "P:Snapping.Effects.NavigationOsd"
        });
        p.section("Appearance");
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
        p.slider("Focus fade duration", 0, 1000, 10, 160, "ms", {
            "id": "P:Windows.FocusFadeDuration C:windows.inactiveDimDurationMs",
            "off": "Off"
        });
        p.section("Multiple windows");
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
        p.choice("Focus animation", ["Always", "When covered", "Revealed part only"], "Always", {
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
        p.list("Audio source", ["Default output", "Speakers", "Headphones", "Microphone"], 0, {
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
            g.slider("Noise reduction", 0, 100, 1, 77, "%", {
                "id": "P:Shaders.Audio.NoiseReduction A:Audio.smoothing"
            });
            g.slider("Extra smoothing", 0, 95, 1, 50, "%", {
                "id": "P:Shaders.Audio.ExtraSmoothing A:Audio.extraSmoothing"
            });
        });
        p.more("Frequency range", g => {
            g.slider("Minimum", 20, 500, 10, 50, "Hz", {
                "id": "P:Shaders.Audio.LowerCutoffHz A:Audio.lowerCutoff"
            });
            g.slider("Maximum", 1000, 20000, 100, 10000, "Hz", {
                "id": "P:Shaders.Audio.HigherCutoffHz A:Audio.higherCutoff"
            });
        });
        p.more("Bar shape", g => {
            for (const [name, key] of [["Reverse", "Reverse"], ["Monstercat smoothing", "Monstercat"], ["Waves", "Waves"]])
                g.toggle(name, false, {
                    "id": "P:Shaders.Audio." + key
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
        p.choice("Visible windows", ["With any active tag", "With all active tags"], "With any active tag");
        p.toggle("Active tags in bar", true);
        p.chips("Default tags", ["code", "review", "docs"]);
        p.section("Project sessions", {
            "planned": true
        });
        p.list("Active project", ["Phosphor", "Lambent", "Afterglow"], 0);
        p.toggle("Include modes and tags", true);
        p.buttons("Current session", ["Save"]);
        p.section("Scratchpads", {
            "planned": true
        });
        p.choice("Search first in", ["Project", "Workspace", "Everywhere"], "Project");
        p.choice("Screen edge", ["Top", "Bottom"], "Top");
        p.slider("Width", 30, 100, 1, 72, "%");
        p.slider("Height", 20, 80, 1, 48, "%");
        p.toggle("Hide when focus is lost", false);
        p.shortcut("Terminal", "Meta+`");
        p.shortcut("Notes", "Meta+N");
        return p.sections;
    }
}
