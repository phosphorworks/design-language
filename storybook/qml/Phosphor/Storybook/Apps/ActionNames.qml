// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The names of all conditions and actions of the rules, and of all shortcuts. The ids are those of the code of each
// app, so a script can compare them. The slots with a number are on the page Quick slots.
QtObject {
    // The conditions of a rule, by group: the id in the code and its name.
    readonly property var conditions: [
        {
            "text": "Location",
            "rows": [["ScreenId", "Screen"], ["VirtualDesktop", "Workspace"], ["Activity", "Activity"], ["Mode", "Mode"], ["ActiveLayout", "Layout"], ["TiledWindowCount", "Number of tiled windows"], ["ScreenOrientation", "Screen orientation"], ["ScreenWidth", "Screen width"], ["ScreenHeight", "Screen height"], ["ScreenAspectRatio", "Screen shape"], ["ColorScheme", "Dark mode"]]
        },
        {
            "text": "App",
            "rows": [["AppId", "App"], ["WindowClass", "Window class"], ["DesktopFile", "Desktop file"], ["WindowRole", "Window role"], ["Pid", "Process ID"], ["Title", "Title"], ["CaptionNormal", "Title without suffix"], ["WindowTag", "Window tag"]]
        },
        {
            "text": "Placement",
            "rows": [["IsFloating", "Floating"], ["IsSnapped", "In a zone"], ["IsTiled", "Tiled"], ["Zone", "Zone"]]
        },
        {
            "text": "Size",
            "rows": [["Width", "Width"], ["Height", "Height"], ["PositionX", "Distance from left"], ["PositionY", "Distance from top"]]
        },
        {
            "text": "State",
            "rows": [["IsMaximized", "Maximized"], ["IsMinimized", "Minimized"], ["IsFullscreen", "Fullscreen"], ["IsFocused", "Focused"], ["IsSticky", "On all workspaces"], ["KeepAbove", "Above other windows"], ["KeepBelow", "Below other windows"], ["HasDecoration", "Title bar and border"], ["IsResizable", "Resizable"], ["IsMovable", "Movable"], ["IsMaximizable", "Maximizable"]]
        },
        {
            "text": "Taskbar and switcher",
            "rows": [["SkipTaskbar", "Hidden from taskbar"], ["SkipPager", "Hidden from workspace pager"], ["SkipSwitcher", "Hidden from window switcher"]]
        },
        {
            "text": "Type",
            "rows": [["WindowType", "Window type"], ["IsTransient", "Dialog or menu"], ["IsModal", "Modal dialog"], ["IsNotification", "Notification"]]
        }
    ]

    // The actions of a rule. An action has the name of its row on the settings pages.
    readonly property var actions: [
        {
            "text": "Mode and layout",
            "rows": [["SetEngineMode", "Mode"], ["SetSnappingLayout", "Layout"], ["SetTilingAlgorithm", "Algorithm"], ["SetAlgorithmParam", "Algorithm parameter"], ["SetScrollingTemplate", "Template"], ["DisableEngine", "Disable placement"], ["LockContext", "Lock layout"], ["DefaultLayoutAssignment", "Default layout"], ["SetOsdEnabled", "On-screen displays"], ["SetDragSelectorEnabled", "Drag selector"]]
        },
        {
            "text": "Tiling",
            "rows": [["SetMaxWindows", "Maximum windows"], ["SetSplitRatio", "Main area size"], ["SetMasterCount", "Windows in main area"], ["SetInsertPosition", "New window placement"], ["SetOverflowBehavior", "When there is no room"], ["SetDragBehavior", "Drag without key"]]
        },
        {
            "text": "Scrolling",
            "rows": [["SetScrollDefaultColumnWidth", "Default column width"], ["SetScrollDefaultWindowHeight", "Default window height"], ["SetScrollDefaultColumnDisplay", "Open new columns as"], ["SetScrollInsertPosition", "New column position"], ["SetCenterFocusedColumn", "Center focused column"], ["SetScrollAlwaysCenterSingleColumn", "Center single column"], ["SetScrollCenterShortColumns", "Center short columns"], ["SetScrollCropStraddlers", "Crop columns at screen edge"], ["SetScrollStripAxis", "Strip direction"], ["SetScrollDropSideLinks", "Link columns when dropped side by side"], ["SetScrollFocusNewWindows", "Focus new windows"], ["SetScrollFocusFollowsMouse", "Focus follows mouse"], ["SetScrollFocusFollowsMouseMaxScroll", "Maximum scroll when focus follows mouse"], ["SetScrollRespectMinimumSize", "Respect minimum window size"], ["SetScrollSmartGaps", "Smart gaps"], ["SetScrollStickyWindowHandling", "Windows on all workspaces"]]
        },
        {
            "text": "Tab indicator",
            "rows": [["SetTabIndicatorEnabled", "Tab indicator"], ["SetTabIndicatorStyle", "Style"], ["SetTabIndicatorPosition", "Position"], ["SetTabIndicatorHideWhenSingleTab", "Include single-window columns"], ["SetTabIndicatorPlaceWithinColumn", "Reserve space inside column"], ["SetTabIndicatorGap", "Gap to window"], ["SetTabIndicatorWidth", "Thickness"], ["SetTabIndicatorLength", "Length"], ["SetTabIndicatorGapsBetweenTabs", "Gap between tabs"], ["SetTabIndicatorCornerRadius", "Tab corner radius"], ["SetTabIndicatorActiveColor", "Active tab"], ["SetTabIndicatorInactiveColor", "Inactive tab"], ["SetTabIndicatorUrgentColor", "Urgent tab"], ["SetTabIndicatorFontFamily", "Tab font"], ["SetTabIndicatorFontWeight", "Tab font weight"], ["SetTabIndicatorFontItalic", "Italic tab names"], ["SetTabIndicatorFontUnderline", "Underlined tab names"], ["SetTabIndicatorFontStrikeout", "Struck-through tab names"]]
        },
        {
            "text": "Drop indicator",
            "rows": [["SetDropIndicatorEnabled", "Drop indicator"], ["SetDropIndicatorColor", "Indicator fill"], ["SetDropIndicatorBorderColor", "Indicator border"], ["SetDropIndicatorOpacity", "Indicator opacity"], ["SetDropIndicatorBorderWidth", "Indicator border width"], ["SetDropIndicatorBorderRadius", "Indicator corner radius"]]
        },
        {
            "text": "Zones",
            "rows": [["OverrideOverlayShader", "Zone shader"], ["OverrideOverlayStyle", "Zone style"], ["SetOverlayHighlightColor", "Color under pointer"], ["SetOverlayInactiveColor", "Color of other zones"], ["SetOverlayBorderColor", "Zone border color"], ["SetOverlayActiveOpacity", "Opacity under pointer"], ["SetOverlayInactiveOpacity", "Opacity of other zones"], ["SetOverlayBorderWidth", "Zone border width"], ["SetOverlayBorderRadius", "Zone corner radius"], ["SetOverlayShowZoneNumbers", "Zone numbers"]]
        },
        {
            "text": "Gaps",
            "rows": [["SetInnerGap", "Gap between windows"], ["SetOuterGap", "Gap at screen edges"], ["SetUsePerSideOuterGap", "Custom gap for each edge"], ["SetOuterGapTop", "Top gap"], ["SetOuterGapBottom", "Bottom gap"], ["SetOuterGapLeft", "Left gap"], ["SetOuterGapRight", "Right gap"]]
        },
        {
            "text": "Window, place",
            "rows": [["Float", "Float window"], ["SnapToZone", "Snap to zones"], ["KeepPlacement", "Keep window in place"], ["RouteToScreen", "Open on screen"], ["RouteToDesktop", "Open on workspace"], ["RouteToWorkspace", "Open on named workspace"], ["RestorePosition", "Restore floating windows"], ["SetRestoreToZoneOnLogin", "Restore placed windows"], ["SetRestoreSizeOnUnsnap", "Restore size when leaving a zone"], ["SetUnfloatFallbackToZone", "Return to zone after floating"], ["Exclude", "Exclude window"], ["ExcludePlacement", "Exclude from placement"], ["ExcludeOwnWorkspace", "No dedicated workspace"]]
        },
        {
            "text": "Window, new column",
            "rows": [["OpenColumnWidth", "Column width"], ["OpenWindowHeight", "Window height"], ["OpenColumnPlacement", "Strip position"], ["OpenTabbed", "Open as tab"], ["OpenTabGroup", "Open in tab group"], ["OpenMaximized", "Open maximized"], ["OpenFullscreen", "Open fullscreen"], ["OpenFocused", "Focus window"]]
        },
        {
            "text": "Window, look",
            "rows": [["SetBorderVisible", "Border"], ["SetBorderWidth", "Border width"], ["SetBorderRadius", "Corner radius"], ["SetBorderColorActive", "Focused border color"], ["SetBorderColorInactive", "Unfocused border color"], ["SetHideTitleBar", "Title bar"], ["SetOpacity", "Opacity"], ["SetOpacityTintVisible", "Opacity and tint"], ["SetTintStrength", "Tint strength"], ["SetTintColor", "Tint color"], ["OverrideDecorationChain", "Decorations"], ["ExcludeDecorations", "No decorations"]]
        },
        {
            "text": "Window, tab color",
            "rows": [["TabColorActive", "Active tab color"], ["TabColorInactive", "Inactive tab color"], ["TabColorUrgent", "Urgent tab color"], ["DropIndicatorColor", "Drop indicator fill"], ["DropIndicatorBorderColor", "Drop indicator border"]]
        },
        {
            "text": "Window, animation",
            "rows": [["OverrideAnimationShader", "Effect"], ["OverrideAnimationTiming", "Duration"], ["OverrideAnimationCurve", "Curve"], ["ExcludeAnimations", "No animations"]]
        },
        {
            "text": "Window, behavior",
            "rows": [["SetWindowLayer", "Above or below other windows"], ["ScrollFactor", "Scroll speed"]]
        }
    ]

    // The shortcuts of the window placement: the id, the name and the default keys.
    readonly property var placement: [
        {
            "text": "Apps",
            "rows": [["OpenSettings", "Settings", "Meta+Shift+P"], ["OpenEditor", "Mullion", "Meta+Shift+E"], ["ToggleCheatsheet", "Shortcut list", "Meta+Alt+/"]]
        },
        {
            "text": "Layouts",
            "rows": [["LayoutPicker", "Choose layout", "Meta+Alt+Space"], ["PreviousLayout", "Previous layout", "Meta+Alt+["], ["NextLayout", "Next layout", "Meta+Alt+]"], ["ToggleLayoutLock", "Lock layout", "Meta+Ctrl+L"], ["ToggleAutotile", "Next mode", "Meta+Shift+T"], ["ResnapToNewLayout", "Reapply layout", "Meta+Ctrl+Z"]]
        },
        {
            "text": "Windows",
            "rows": [["MoveWindowLeft", "Move window left", "Meta+Alt+Shift+Left"], ["MoveWindowRight", "Move window right", "Meta+Alt+Shift+Right"], ["MoveWindowUp", "Move window up", "Meta+Alt+Shift+Up"], ["MoveWindowDown", "Move window down", "Meta+Alt+Shift+Down"], ["FocusZoneLeft", "Focus left", "Alt+Shift+Left"], ["FocusZoneRight", "Focus right", "Alt+Shift+Right"], ["FocusZoneUp", "Focus up", "Alt+Shift+Up"], ["FocusZoneDown", "Focus down", "Alt+Shift+Down"], ["SwapWindowLeft", "Swap with window on the left", "Meta+Ctrl+Alt+Left"], ["SwapWindowRight", "Swap with window on the right", "Meta+Ctrl+Alt+Right"], ["SwapWindowUp", "Swap with window above", "Meta+Ctrl+Alt+Up"], ["SwapWindowDown", "Swap with window below", "Meta+Ctrl+Alt+Down"], ["ToggleWindowFloat", "Float window", "Meta+F"], ["SwitchFocusFloatTiling", "Focus floating or placed windows", "Meta+Alt+X"], ["RestoreWindowSize", "Restore window size", "Meta+Alt+Escape"], ["RotateWindowsCW", "Rotate windows clockwise", "Meta+Ctrl+]"], ["RotateWindowsCCW", "Rotate windows counterclockwise", "Meta+Ctrl+["], ["CycleWindowForward", "Next window in zone", "Meta+Alt+."], ["CycleWindowBackward", "Previous window in zone", "Meta+Alt+,"]]
        },
        {
            "text": "Snapping",
            "rows": [["SpanWindowLeft", "Span window left", "Ctrl+Alt+Left"], ["SpanWindowRight", "Span window right", "Ctrl+Alt+Right"], ["SpanWindowUp", "Span window up", "Ctrl+Alt+Up"], ["SpanWindowDown", "Span window down", "Ctrl+Alt+Down"], ["PushToEmptyZone", "Move window to empty zone", "Meta+Alt+Return"], ["SnapAllWindows", "Move all windows to zones", "Meta+Ctrl+S"]]
        },
        {
            "text": "Tiling",
            "rows": [["FocusMaster", "Focus main area", "Meta+Shift+M"], ["SwapMaster", "Swap with main area", "Meta+Shift+Return"], ["IncreaseMasterRatio", "Larger main area", "Meta+Shift+L"], ["DecreaseMasterRatio", "Smaller main area", "Meta+Shift+H"], ["IncreaseMasterCount", "More windows in main area", "Meta+Ctrl+="], ["DecreaseMasterCount", "Fewer windows in main area", "Meta+Ctrl+-"], ["Retile", "Retile windows", "Meta+Ctrl+T"]]
        },
        {
            "text": "Scrolling",
            "rows": [["ScrollFocusColumnFirst", "Focus first column", "Meta+Alt+Home"], ["ScrollFocusColumnLast", "Focus last column", "Meta+Alt+End"], ["ScrollFocusColumnLeft", "Focus previous column, stop at end", ""], ["ScrollFocusColumnRight", "Focus next column, stop at end", ""], ["ScrollFocusColumnLeftOrLast", "Focus previous column, wrap to last", ""], ["ScrollFocusColumnRightOrFirst", "Focus next column, wrap to first", ""], ["ScrollFocusWindowTop", "Focus first window in column", "Meta+Alt+V"], ["ScrollFocusWindowBottom", "Focus last window in column", "Meta+Alt+Shift+V"], ["ScrollMoveColumnToFirst", "Move column to start", "Meta+Alt+Shift+Home"], ["ScrollMoveColumnToLast", "Move column to end", "Meta+Alt+Shift+End"], ["ScrollConsumeWindow", "Take window into column", "Meta+Alt+I"], ["ScrollExpelWindow", "Take window out of column", "Meta+Alt+Shift+I"], ["ScrollConsumeOrExpelLeft", "Move window in or out of column, toward start", "Meta+Alt+U"], ["ScrollConsumeOrExpelRight", "Move window in or out of column, toward end", "Meta+Alt+O"], ["ScrollMoveToFloating", "Move window to floating windows", ""], ["ScrollMoveToTiling", "Move window to strip", ""], ["ScrollCenterColumn", "Center column", "Meta+Alt+C"], ["ScrollCenterVisibleColumns", "Center visible columns", "Meta+Alt+Shift+C"], ["ScrollViewPageBack", "Move view one page back", "Meta+Alt+Y"], ["ScrollViewPageForward", "Move view one page forward", "Meta+Alt+Shift+Y"], ["ScrollToggleColumnTabbed", "Tabbed column", "Meta+Alt+T"], ["ScrollCycleTab", "Next tab in column", "Meta+Alt+Tab"], ["ScrollCycleTabBack", "Previous tab in column", "Meta+Alt+Shift+Tab"], ["ScrollCycleColumnWidth", "Next preset width", "Meta+Alt+PgUp"], ["ScrollCycleColumnWidthBack", "Previous preset width", "Meta+Alt+PgDown"], ["ScrollIncreaseColumnWidth", "Wider column", "Meta+Alt+W"], ["ScrollDecreaseColumnWidth", "Narrower column", "Meta+Alt+Shift+W"], ["ScrollMinimizeColumnWidth", "Narrowest column", "Meta+Alt+Shift+E"], ["ScrollMaximizeColumn", "Maximize column", "Meta+Alt+F"], ["ScrollMaximizeToEdges", "Maximize column to screen edges", "Meta+Alt+M"], ["ScrollExpandColumn", "Expand column into free space", "Meta+Alt+E"], ["ScrollEqualizeColumnWidths", "Equalize columns", "Meta+Ctrl+Shift+T"], ["ScrollCycleWindowHeight", "Next preset height", "Meta+Alt+Shift+PgUp"], ["ScrollCycleWindowHeightBack", "Previous preset height", "Meta+Alt+Shift+PgDown"], ["ScrollIncreaseWindowHeight", "Taller window", "Meta+Alt+H"], ["ScrollDecreaseWindowHeight", "Shorter window", "Meta+Alt+Shift+H"], ["ScrollMinimizeWindowHeight", "Shortest window", "Meta+Ctrl+Alt+Shift+E"], ["ScrollMaximizeWindowHeight", "Tallest window", "Meta+Ctrl+Alt+F"], ["ScrollExpandWindow", "Expand window into free space", "Meta+Ctrl+Alt+E"], ["ScrollEqualizeWindowHeights", "Equalize windows", "Meta+Ctrl+Alt+T"], ["ScrollToggleWindowedFullscreen", "Fullscreen inside column", "Meta+Alt+Shift+F"], ["ScrollLinkColumnPrevious", "Link with previous column", ""], ["ScrollLinkColumnNext", "Link with next column", ""], ["ScrollUnlinkColumn", "Unlink column", ""], ["ScrollDissolveColumnGroup", "Unlink column group", ""], ["ScrollEqualizeGroupColumnWidths", "Equalize columns in group", ""]]
        },
        {
            "text": "Workspaces",
            "rows": [["WorkspaceFocusUp", "Switch to workspace above", "Meta+Ctrl+Up"], ["WorkspaceFocusDown", "Switch to workspace below", "Meta+Ctrl+Down"], ["WorkspaceMoveWindowUp", "Move window to workspace above", ""], ["WorkspaceMoveWindowDown", "Move window to workspace below", ""], ["WorkspaceMoveColumnUp", "Move column to workspace above", "Meta+Ctrl+Alt+PgUp"], ["WorkspaceMoveColumnDown", "Move column to workspace below", "Meta+Ctrl+Alt+PgDown"], ["WorkspaceReorderUp", "Move workspace up", "Meta+Ctrl+Shift+PgUp"], ["WorkspaceReorderDown", "Move workspace down", "Meta+Ctrl+Shift+PgDown"], ["WorkspaceMoveToMonitorLeft", "Move workspace to screen on the left", ""], ["WorkspaceMoveToMonitorRight", "Move workspace to screen on the right", ""]]
        },
        {
            "text": "Virtual screens",
            "rows": [["SwapVirtualScreenLeft", "Swap with virtual screen on the left", "Meta+Ctrl+Alt+Shift+Left"], ["SwapVirtualScreenRight", "Swap with virtual screen on the right", "Meta+Ctrl+Alt+Shift+Right"], ["SwapVirtualScreenUp", "Swap with virtual screen above", "Meta+Ctrl+Alt+Shift+Up"], ["SwapVirtualScreenDown", "Swap with virtual screen below", "Meta+Ctrl+Alt+Shift+Down"], ["RotateVirtualScreensCW", "Rotate virtual screens clockwise", "Meta+Ctrl+Alt+]"], ["RotateVirtualScreensCCW", "Rotate virtual screens counterclockwise", "Meta+Ctrl+Alt+["]]
        }
    ]

    // The default shortcuts of Phosphor.
    readonly property var phosphor: [
        {
            "text": "Shell",
            "rows": [["default-overview", "Overview", "Meta"], ["default-launcher", "Launcher", "Meta+Space"], ["default-dashboard", "Dashboard", "Meta+D"], ["default-control-center", "Quick settings", "Meta+C"], ["default-cheatsheet", "Shell shortcut list", "Meta+/"], ["default-lock", "Lock screen", "Meta+L"], ["default-power", "Power menu", "Meta+Shift+E"], ["default-terminal", "Terminal", "Meta+Return"]]
        },
        {
            "text": "Phosphor windows",
            "rows": [["default-close", "Close window", "Alt+F4"], ["default-maximize", "Maximize window", "Meta+PgUp"], ["default-minimize", "Minimize window", "Meta+PgDown"], ["default-switch-windows", "Next window in switcher", "Alt+Tab"], ["default-switch-windows-prev", "Previous window in switcher", "Alt+Shift+Tab"], ["default-switch-app-windows", "Next window of same app", "Alt+Key above Tab"], ["default-switch-app-windows-prev", "Previous window of same app", "Alt+Shift+Key above Tab"], ["default-focus-next", "Next window", "Meta+Tab"], ["default-focus-prev", "Previous window", "Meta+Shift+Tab"]]
        },
        {
            "text": "Media keys",
            "rows": [["default-volume-up", "Volume up", "Volume up"], ["default-volume-down", "Volume down", "Volume down"], ["default-volume-mute", "Mute", "Mute"], ["default-mic-mute", "Mute microphone", "Microphone mute"], ["default-brightness-up", "Brightness up", "Brightness up"], ["default-brightness-down", "Brightness down", "Brightness down"]]
        },
        {
            "text": "Workspaces",
            "rows": [["default-workspace-prev", "Switch to workspace above", "Meta+Ctrl+Up"], ["default-workspace-next", "Switch to workspace below", "Meta+Ctrl+Down"], ["default-move-to-workspace-prev", "Move window to workspace above", "Meta+Ctrl+Alt+PgUp"], ["default-move-to-workspace-next", "Move window to workspace below", "Meta+Ctrl+Alt+PgDown"], ["default-workspace-1", "Switch to workspace 1", "Meta+1"], ["default-workspace-2", "Switch to workspace 2", "Meta+2"], ["default-workspace-3", "Switch to workspace 3", "Meta+3"], ["default-workspace-4", "Switch to workspace 4", "Meta+4"], ["default-workspace-5", "Switch to workspace 5", "Meta+5"], ["default-workspace-6", "Switch to workspace 6", "Meta+6"], ["default-workspace-7", "Switch to workspace 7", "Meta+7"], ["default-workspace-8", "Switch to workspace 8", "Meta+8"], ["default-workspace-9", "Switch to workspace 9", "Meta+9"], ["default-move-to-workspace-1", "Move window to workspace 1", "Meta+Shift+1"], ["default-move-to-workspace-2", "Move window to workspace 2", "Meta+Shift+2"], ["default-move-to-workspace-3", "Move window to workspace 3", "Meta+Shift+3"], ["default-move-to-workspace-4", "Move window to workspace 4", "Meta+Shift+4"], ["default-move-to-workspace-5", "Move window to workspace 5", "Meta+Shift+5"], ["default-move-to-workspace-6", "Move window to workspace 6", "Meta+Shift+6"], ["default-move-to-workspace-7", "Move window to workspace 7", "Meta+Shift+7"], ["default-move-to-workspace-8", "Move window to workspace 8", "Meta+Shift+8"], ["default-move-to-workspace-9", "Move window to workspace 9", "Meta+Shift+9"]]
        }
    ]

    // The shortcuts of Mullion.
    readonly property var mullion: [
        {
            "text": "Mullion",
            "rows": [["Duplicate", "Duplicate zone", "Ctrl+D"], ["SplitHorizontal", "Split zone into rows", "Ctrl+Shift+H"], ["SplitVertical", "Split zone into columns", "Ctrl+Alt+V"], ["Fill", "Fill free space", "Ctrl+Shift+F"]]
        }
    ]

    // The actions of the terminal, with the first default key.
    readonly property var terminal: [
        {
            "text": "Panes",
            "rows": [["swap_left", "Swap pane left", ""], ["swap_right", "Swap pane right", ""], ["swap_up", "Swap pane above", ""], ["swap_down", "Swap pane below", ""], ["rotate_panes_clockwise", "Rotate panes clockwise", "Ctrl+Shift+]"], ["rotate_panes_counterclockwise", "Rotate panes counterclockwise", "Ctrl+Shift+["], ["pane_overview", "Pane overview", "Ctrl+Shift+D"], ["move_pane_to_tab", "Move pane to new tab", ""], ["move_pane_to_window", "Move pane to new window", ""], ["cancel_overlay", "Cancel overlay", "Ctrl+Shift+Alt+Escape"], ["split_right", "Split right", "Ctrl+Shift+E"], ["split_down", "Split down", "Ctrl+Shift+O"], ["split_left", "Split left", ""], ["split_up", "Split up", ""], ["rename_pane", "Change pane title", ""], ["close_pane", "Close pane", "Ctrl+Shift+W"], ["close_other_panes", "Close other panes", ""], ["focus_left", "Focus pane left", "Ctrl+Shift+Left"], ["focus_right", "Focus pane right", "Ctrl+Shift+Right"], ["focus_up", "Focus pane above", "Ctrl+Shift+Up"], ["focus_down", "Focus pane below", "Ctrl+Shift+Down"], ["equalize_splits", "Equalize splits", "Ctrl+Shift+Alt+="], ["toggle_pane_zoom", "Zoom pane", "Ctrl+Shift+Return"], ["toggle_sync_input", "Type in all panes", ""], ["resize_left", "Resize pane left", "Ctrl+Shift+Alt+Left"], ["resize_right", "Resize pane right", "Ctrl+Shift+Alt+Right"], ["resize_up", "Resize pane up", "Ctrl+Shift+Alt+Up"], ["resize_down", "Resize pane down", "Ctrl+Shift+Alt+Down"], ["open_file_manager", "Open file manager here", ""]]
        },
        {
            "text": "Terminal settings",
            "rows": [["use_package_shaders", "Use package shaders", ""], ["end_script_key_mode", "End script key mode", "Ctrl+Shift+Escape"], ["command_palette", "Command palette", "Ctrl+Shift+P"], ["show_menu", "Show menu", ""], ["show_tab_menu", "Show tab menu", ""], ["reload_config", "Reload configuration", "Ctrl+Shift+R"], ["open_config", "Open configuration file", "Ctrl+Shift+,"], ["open_profile", "Open profile file", ""], ["choose_theme", "Choose theme", ""], ["choose_color_scheme", "Choose dark mode", ""], ["whats_new", "What's new", ""], ["manage_packages", "Packages", ""]]
        },
        {
            "text": "Tabs",
            "rows": [["detach_tab", "Detach tab to new window", ""], ["detach_tab_background", "Detach tab to background", ""], ["new_tab", "New tab", "Ctrl+Shift+T"], ["close_tab", "Close tab", "Ctrl+Shift+Q"], ["close_other_tabs", "Close other tabs", ""], ["rename_tab", "Change tab title", ""], ["choose_tab_color", "Tab color", ""], ["move_tab_left", "Move tab left", "Ctrl+Shift+Alt+PgUp"], ["move_tab_right", "Move tab right", "Ctrl+Shift+Alt+PgDown"], ["goto_tab_1", "Go to tab 1", "Alt+1"], ["goto_tab_2", "Go to tab 2", "Alt+2"], ["goto_tab_3", "Go to tab 3", "Alt+3"], ["goto_tab_4", "Go to tab 4", "Alt+4"], ["goto_tab_5", "Go to tab 5", "Alt+5"], ["goto_tab_6", "Go to tab 6", "Alt+6"], ["goto_tab_7", "Go to tab 7", "Alt+7"], ["goto_tab_8", "Go to tab 8", "Alt+8"], ["goto_tab_9", "Go to last tab", "Alt+9"], ["next_tab", "Next tab", "Ctrl+Tab"], ["previous_tab", "Previous tab", "Ctrl+Shift+Tab"], ["last_tab", "Last used tab", ""], ["close_tabs_left", "Close tabs to the left", ""], ["close_tabs_right", "Close tabs to the right", ""]]
        },
        {
            "text": "Sessions",
            "rows": [["save_project", "Save project", ""], ["switch_project", "Switch project", ""], ["rename_session", "Rename session", ""], ["detach_session", "Detach session", ""], ["switch_session", "Switch session", ""]]
        },
        {
            "text": "Window",
            "rows": [["new_window", "New window", "Ctrl+Shift+N"], ["new_window_with_profile", "New window with profile", ""], ["rename_window", "Change window title", ""], ["close_window", "Close window", ""], ["toggle_fullscreen", "Toggle fullscreen", "F11"], ["toggle_redaction", "Redaction mode", ""], ["font_bigger", "Bigger text", "Ctrl+="], ["font_smaller", "Smaller text", "Ctrl+-"], ["font_reset", "Normal text size", "Ctrl+0"], ["font_bigger_all", "Bigger text in all windows", "Ctrl+Alt+="], ["font_smaller_all", "Smaller text in all windows", "Ctrl+Alt+-"], ["font_reset_all", "Normal text size in all windows", "Ctrl+Alt+0"], ["switch_profile", "Switch profile", ""], ["new_profile", "New profile", ""], ["edit_profile", "Edit profile", ""], ["remove_profile", "Remove profile", ""]]
        },
        {
            "text": "Text",
            "rows": [["show_hints", "Select text or file reference", "Ctrl+Shift+H"], ["copy_mode", "Keyboard copy mode", "Ctrl+Shift+Space"], ["copy", "Copy", "Ctrl+Shift+C"], ["copy_html", "Copy as HTML", ""], ["paste", "Paste", "Ctrl+Shift+V"], ["select_all", "Select all", "Ctrl+Shift+A"], ["search", "Find", "Ctrl+Shift+F"], ["show_urls_open", "Open a URL on screen", "Ctrl+Shift+G"], ["show_urls_copy", "Copy a URL on screen", "Ctrl+Shift+Y"], ["unicode_input", "Insert Unicode character", "Ctrl+Shift+U"]]
        },
        {
            "text": "Scrolling and commands",
            "rows": [["show_last_output", "Last command in pager", ""], ["show_first_output_on_screen", "First command on screen in pager", ""], ["show_last_visited_output", "Last visited command in pager", ""], ["clear_screen", "Clear screen and scrollback", "Ctrl+Shift+K"], ["clear_scrollback", "Clear scrollback", ""], ["save_scrollback", "Save scrollback", ""], ["reset", "Reset terminal", ""], ["toggle_read_only", "Read-only", ""], ["scroll_page_up", "Scroll page up", "Shift+PgUp"], ["scroll_page_down", "Scroll page down", "Shift+PgDown"], ["scroll_top", "Scroll to top", "Shift+Home"], ["scroll_bottom", "Scroll to bottom", "Shift+End"], ["jump_prompt_up", "Jump to previous prompt", "Ctrl+Shift+Z"], ["jump_prompt_down", "Jump to next prompt", "Ctrl+Shift+X"]]
        },
        {
            "text": "Notifications",
            "rows": [["notify_on_finish", "Notification after the next command", ""], ["monitor_activity", "Notification after activity", ""], ["monitor_silence", "Notification after silence", ""]]
        }
    ]
}
