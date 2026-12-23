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
            "text": "Place",
            "rows": [["ScreenId", "Screen"], ["VirtualDesktop", "Workspace"], ["Activity", "Activity"], ["Mode", "Mode"], ["ActiveLayout", "Layout"], ["TiledWindowCount", "Number of tiled windows"], ["ScreenOrientation", "Orientation of the screen"], ["ScreenWidth", "Width of the screen"], ["ScreenHeight", "Height of the screen"], ["ScreenAspectRatio", "Shape of the screen"], ["ColorScheme", "Dark mode"]]
        },
        {
            "text": "App",
            "rows": [["AppId", "App"], ["WindowClass", "Window class"], ["DesktopFile", "Desktop file"], ["WindowRole", "Window role"], ["Pid", "Process ID"], ["Title", "Title"], ["CaptionNormal", "Title with no suffix"], ["WindowTag", "Tag of the window"]]
        },
        {
            "text": "Placement",
            "rows": [["IsFloating", "Floating"], ["IsSnapped", "In a zone"], ["IsTiled", "Tiled"], ["Zone", "Zone"]]
        },
        {
            "text": "Size",
            "rows": [["Width", "Width"], ["Height", "Height"], ["PositionX", "Distance from the left"], ["PositionY", "Distance from the top"]]
        },
        {
            "text": "State",
            "rows": [["IsMaximized", "Maximized"], ["IsMinimized", "Minimized"], ["IsFullscreen", "Fullscreen"], ["IsFocused", "Focused"], ["IsSticky", "On all workspaces"], ["KeepAbove", "Above other windows"], ["KeepBelow", "Below other windows"], ["HasDecoration", "Title bar and border"], ["IsResizable", "The size can change"], ["IsMovable", "The position can change"], ["IsMaximizable", "The window can be maximized"]]
        },
        {
            "text": "Taskbar and switcher",
            "rows": [["SkipTaskbar", "Not in the taskbar"], ["SkipPager", "Not in the pager"], ["SkipSwitcher", "Not in the switcher"]]
        },
        {
            "text": "Kind",
            "rows": [["WindowType", "Kind of window"], ["IsTransient", "Dialog or menu of a window"], ["IsModal", "Dialog that blocks its window"], ["IsNotification", "Notification"]]
        }
    ]

    // The actions of a rule. An action has the name of its row on the settings pages.
    readonly property var actions: [
        {
            "text": "Mode and layout",
            "rows": [["SetEngineMode", "Mode"], ["SetSnappingLayout", "Layout"], ["SetTilingAlgorithm", "Algorithm"], ["SetAlgorithmParam", "Parameter of the algorithm"], ["SetScrollingTemplate", "Template"], ["DisableEngine", "No placement"], ["LockContext", "Lock the layout"], ["DefaultLayoutAssignment", "Default layout"], ["SetOsdEnabled", "On-screen displays"], ["SetDragSelectorEnabled", "Drag selector"]]
        },
        {
            "text": "Tiling",
            "rows": [["SetMaxWindows", "Most windows"], ["SetSplitRatio", "Size of the main area"], ["SetMasterCount", "Windows in the main area"], ["SetInsertPosition", "Position of a new window"], ["SetOverflowBehavior", "When there is no room"], ["SetDragBehavior", "Drag a tile without the key"]]
        },
        {
            "text": "Scrolling",
            "rows": [["SetScrollDefaultColumnWidth", "Width of a new column"], ["SetScrollDefaultWindowHeight", "Height of a new window"], ["SetScrollDefaultColumnDisplay", "New columns show"], ["SetScrollInsertPosition", "Position of a new column"], ["SetCenterFocusedColumn", "Center the focused column"], ["SetScrollAlwaysCenterSingleColumn", "Center a lone column"], ["SetScrollCenterShortColumns", "Center short columns"], ["SetScrollCropStraddlers", "Cut columns at the edge of the screen"], ["SetScrollStripAxis", "Direction of the strip"], ["SetScrollDropSideLinks", "Link columns after a drop at the side"], ["SetScrollFocusNewWindows", "Focus new windows"], ["SetScrollFocusFollowsMouse", "Focus follows the mouse"], ["SetScrollFocusFollowsMouseMaxScroll", "Largest scroll when the focus follows"], ["SetScrollRespectMinimumSize", "Respect the smallest size of a window"], ["SetScrollSmartGaps", "Smart gaps"], ["SetScrollStickyWindowHandling", "Windows on all workspaces"]]
        },
        {
            "text": "Tab indicator",
            "rows": [["SetTabIndicatorEnabled", "Tab indicator"], ["SetTabIndicatorStyle", "Style"], ["SetTabIndicatorPosition", "Edge of the column"], ["SetTabIndicatorHideWhenSingleTab", "Also for one window"], ["SetTabIndicatorPlaceWithinColumn", "Room inside the column"], ["SetTabIndicatorGap", "Distance from the window"], ["SetTabIndicatorWidth", "Thickness"], ["SetTabIndicatorLength", "Length"], ["SetTabIndicatorGapsBetweenTabs", "Space between tabs"], ["SetTabIndicatorCornerRadius", "Corner radius of a tab"], ["SetTabIndicatorActiveColor", "Active tab"], ["SetTabIndicatorInactiveColor", "Inactive tab"], ["SetTabIndicatorUrgentColor", "Urgent tab"], ["SetTabIndicatorFontFamily", "Font of the names"], ["SetTabIndicatorFontWeight", "Weight of the names"], ["SetTabIndicatorFontItalic", "Italic names"], ["SetTabIndicatorFontUnderline", "Line below the names"], ["SetTabIndicatorFontStrikeout", "Line through the names"]]
        },
        {
            "text": "Drop indicator",
            "rows": [["SetDropIndicatorEnabled", "Drop indicator"], ["SetDropIndicatorColor", "Fill of the indicator"], ["SetDropIndicatorBorderColor", "Border of the indicator"], ["SetDropIndicatorOpacity", "Opacity of the indicator"], ["SetDropIndicatorBorderWidth", "Border width of the indicator"], ["SetDropIndicatorBorderRadius", "Corner radius of the indicator"]]
        },
        {
            "text": "Zones",
            "rows": [["OverrideOverlayShader", "Shader of the zones"], ["OverrideOverlayStyle", "Zones while you drag"], ["SetOverlayHighlightColor", "Zone below the pointer"], ["SetOverlayInactiveColor", "Other zones"], ["SetOverlayBorderColor", "Border of the zones"], ["SetOverlayActiveOpacity", "Opacity of the zone below the pointer"], ["SetOverlayInactiveOpacity", "Opacity of the other zones"], ["SetOverlayBorderWidth", "Border width of the zones"], ["SetOverlayBorderRadius", "Corner radius of the zones"], ["SetOverlayShowZoneNumbers", "Numbers in the zones"]]
        },
        {
            "text": "Gaps",
            "rows": [["SetInnerGap", "Gap between windows"], ["SetOuterGap", "Gap at the edges"], ["SetUsePerSideOuterGap", "Own gap for each edge"], ["SetOuterGapTop", "Gap at the top"], ["SetOuterGapBottom", "Gap at the bottom"], ["SetOuterGapLeft", "Gap at the left"], ["SetOuterGapRight", "Gap at the right"]]
        },
        {
            "text": "Window, place",
            "rows": [["Float", "Float the window"], ["SnapToZone", "Zones of the window"], ["KeepPlacement", "Keep the window in its place"], ["RouteToScreen", "Open on a screen"], ["RouteToDesktop", "Open on a workspace of the desktop"], ["RouteToWorkspace", "Open on a named workspace"], ["RestorePosition", "Restore floating windows to their place"], ["SetRestoreToZoneOnLogin", "Restore windows to their place"], ["SetRestoreSizeOnUnsnap", "Restore the size of a window that leaves a zone"], ["SetUnfloatFallbackToZone", "Return to a zone when a window stops floating"], ["Exclude", "Leave the window alone"], ["ExcludePlacement", "No placement for the window"], ["ExcludeOwnWorkspace", "No own workspace"]]
        },
        {
            "text": "Window, new column",
            "rows": [["OpenColumnWidth", "Width of its column"], ["OpenWindowHeight", "Height of the window"], ["OpenColumnPlacement", "Position in the strip"], ["OpenTabbed", "Open as a tab"], ["OpenTabGroup", "Open in a group of tabs"], ["OpenMaximized", "Open maximized"], ["OpenFullscreen", "Open fullscreen"], ["OpenFocused", "Focus the window"]]
        },
        {
            "text": "Window, look",
            "rows": [["SetBorderVisible", "Border"], ["SetBorderWidth", "Border width"], ["SetBorderRadius", "Corner radius"], ["SetBorderColorActive", "Border of the focused window"], ["SetBorderColorInactive", "Border of other windows"], ["SetHideTitleBar", "Title bar"], ["SetOpacity", "Opacity"], ["SetOpacityTintVisible", "Fade and tint"], ["SetTintStrength", "Strength of the tint"], ["SetTintColor", "Color of the tint"], ["OverrideDecorationChain", "Decorations"], ["ExcludeDecorations", "No decorations"]]
        },
        {
            "text": "Window, color of its tab",
            "rows": [["TabColorActive", "Active tab of the window"], ["TabColorInactive", "Inactive tab of the window"], ["TabColorUrgent", "Urgent tab of the window"], ["DropIndicatorColor", "Fill while you drag the window"], ["DropIndicatorBorderColor", "Border while you drag the window"]]
        },
        {
            "text": "Window, animation",
            "rows": [["OverrideAnimationShader", "Effect"], ["OverrideAnimationTiming", "Duration"], ["OverrideAnimationCurve", "Curve"], ["ExcludeAnimations", "No animations"]]
        },
        {
            "text": "Window, behavior",
            "rows": [["SetWindowLayer", "Above or below other windows"], ["ScrollFactor", "Speed of the scrolling"]]
        }
    ]

    // The shortcuts of the window placement: the id, the name and the default keys.
    readonly property var placement: [
        {
            "text": "Apps",
            "rows": [["OpenSettings", "Settings", "Meta+Shift+P"], ["OpenEditor", "Mullion", "Meta+Shift+E"], ["ToggleCheatsheet", "List of the shortcuts", "Meta+Alt+/"]]
        },
        {
            "text": "Layouts",
            "rows": [["LayoutPicker", "Select a layout", "Meta+Alt+Space"], ["PreviousLayout", "Previous layout", "Meta+Alt+["], ["NextLayout", "Next layout", "Meta+Alt+]"], ["ToggleLayoutLock", "Lock the layout", "Meta+Ctrl+L"], ["ToggleAutotile", "Next mode", "Meta+Shift+T"], ["ResnapToNewLayout", "Apply the layout again", "Meta+Ctrl+Z"]]
        },
        {
            "text": "Windows",
            "rows": [["MoveWindowLeft", "Move the window left", "Meta+Alt+Shift+Left"], ["MoveWindowRight", "Move the window right", "Meta+Alt+Shift+Right"], ["MoveWindowUp", "Move the window up", "Meta+Alt+Shift+Up"], ["MoveWindowDown", "Move the window down", "Meta+Alt+Shift+Down"], ["FocusZoneLeft", "Focus left", "Alt+Shift+Left"], ["FocusZoneRight", "Focus right", "Alt+Shift+Right"], ["FocusZoneUp", "Focus up", "Alt+Shift+Up"], ["FocusZoneDown", "Focus down", "Alt+Shift+Down"], ["SwapWindowLeft", "Swap with the window at the left", "Meta+Ctrl+Alt+Left"], ["SwapWindowRight", "Swap with the window at the right", "Meta+Ctrl+Alt+Right"], ["SwapWindowUp", "Swap with the window above", "Meta+Ctrl+Alt+Up"], ["SwapWindowDown", "Swap with the window below", "Meta+Ctrl+Alt+Down"], ["ToggleWindowFloat", "Float the window", "Meta+F"], ["SwitchFocusFloatTiling", "Focus floating or placed windows", "Meta+Alt+X"], ["RestoreWindowSize", "Restore the size of the window", "Meta+Alt+Escape"], ["RotateWindowsCW", "Rotate the windows clockwise", "Meta+Ctrl+]"], ["RotateWindowsCCW", "Rotate the windows counterclockwise", "Meta+Ctrl+["], ["CycleWindowForward", "Next window of the zone", "Meta+Alt+."], ["CycleWindowBackward", "Previous window of the zone", "Meta+Alt+,"]]
        },
        {
            "text": "Snapping",
            "rows": [["SpanWindowLeft", "Extend the window left", "Ctrl+Alt+Left"], ["SpanWindowRight", "Extend the window right", "Ctrl+Alt+Right"], ["SpanWindowUp", "Extend the window up", "Ctrl+Alt+Up"], ["SpanWindowDown", "Extend the window down", "Ctrl+Alt+Down"], ["PushToEmptyZone", "Move the window to an empty zone", "Meta+Alt+Return"], ["SnapAllWindows", "Move all windows to zones", "Meta+Ctrl+S"]]
        },
        {
            "text": "Tiling",
            "rows": [["FocusMaster", "Focus the main area", "Meta+Shift+M"], ["SwapMaster", "Swap with the main area", "Meta+Shift+Return"], ["IncreaseMasterRatio", "Larger main area", "Meta+Shift+L"], ["DecreaseMasterRatio", "Smaller main area", "Meta+Shift+H"], ["IncreaseMasterCount", "More windows in the main area", "Meta+Ctrl+="], ["DecreaseMasterCount", "Fewer windows in the main area", "Meta+Ctrl+-"], ["Retile", "Place all windows again", "Meta+Ctrl+T"]]
        },
        {
            "text": "Scrolling",
            "rows": [["ScrollFocusColumnFirst", "Focus the first column", "Meta+Alt+Home"], ["ScrollFocusColumnLast", "Focus the last column", "Meta+Alt+End"], ["ScrollFocusColumnLeft", "Focus the previous column, stop at the end", ""], ["ScrollFocusColumnRight", "Focus the next column, stop at the end", ""], ["ScrollFocusColumnLeftOrLast", "Focus the previous column, then the last", ""], ["ScrollFocusColumnRightOrFirst", "Focus the next column, then the first", ""], ["ScrollFocusWindowTop", "Focus the first window of the column", "Meta+Alt+V"], ["ScrollFocusWindowBottom", "Focus the last window of the column", "Meta+Alt+Shift+V"], ["ScrollMoveColumnToFirst", "Move the column to the start", "Meta+Alt+Shift+Home"], ["ScrollMoveColumnToLast", "Move the column to the end", "Meta+Alt+Shift+End"], ["ScrollConsumeWindow", "Take a window into the column", "Meta+Alt+I"], ["ScrollExpelWindow", "Take a window out of the column", "Meta+Alt+Shift+I"], ["ScrollConsumeOrExpelLeft", "Into or out of a column, toward the start", "Meta+Alt+U"], ["ScrollConsumeOrExpelRight", "Into or out of a column, toward the end", "Meta+Alt+O"], ["ScrollMoveToFloating", "Move the window to the floating windows", ""], ["ScrollMoveToTiling", "Move the window to the strip", ""], ["ScrollCenterColumn", "Center the column", "Meta+Alt+C"], ["ScrollCenterVisibleColumns", "Center all columns that show", "Meta+Alt+Shift+C"], ["ScrollViewPageBack", "Move the view one page back", "Meta+Alt+Y"], ["ScrollViewPageForward", "Move the view one page forward", "Meta+Alt+Shift+Y"], ["ScrollToggleColumnTabbed", "Column with tabs", "Meta+Alt+T"], ["ScrollCycleTab", "Next tab of the column", "Meta+Alt+Tab"], ["ScrollCycleTabBack", "Previous tab of the column", "Meta+Alt+Shift+Tab"], ["ScrollCycleColumnWidth", "Next preset width", "Meta+Alt+PgUp"], ["ScrollCycleColumnWidthBack", "Previous preset width", "Meta+Alt+PgDown"], ["ScrollIncreaseColumnWidth", "Wider column", "Meta+Alt+W"], ["ScrollDecreaseColumnWidth", "Narrower column", "Meta+Alt+Shift+W"], ["ScrollMinimizeColumnWidth", "Narrowest column", "Meta+Alt+Shift+E"], ["ScrollMaximizeColumn", "Column across the area", "Meta+Alt+F"], ["ScrollMaximizeToEdges", "Column to the edges of the screen", "Meta+Alt+M"], ["ScrollExpandColumn", "Column fills the free space", "Meta+Alt+E"], ["ScrollEqualizeColumnWidths", "Equal columns", "Meta+Ctrl+Shift+T"], ["ScrollCycleWindowHeight", "Next preset height", "Meta+Alt+Shift+PgUp"], ["ScrollCycleWindowHeightBack", "Previous preset height", "Meta+Alt+Shift+PgDown"], ["ScrollIncreaseWindowHeight", "Higher window", "Meta+Alt+H"], ["ScrollDecreaseWindowHeight", "Lower window", "Meta+Alt+Shift+H"], ["ScrollMinimizeWindowHeight", "Lowest window", "Meta+Ctrl+Alt+Shift+E"], ["ScrollMaximizeWindowHeight", "Highest window", "Meta+Ctrl+Alt+F"], ["ScrollExpandWindow", "Window fills the free space", "Meta+Ctrl+Alt+E"], ["ScrollEqualizeWindowHeights", "Equal windows", "Meta+Ctrl+Alt+T"], ["ScrollToggleWindowedFullscreen", "Fullscreen inside the column", "Meta+Alt+Shift+F"], ["ScrollLinkColumnPrevious", "Link with the previous column", ""], ["ScrollLinkColumnNext", "Link with the next column", ""], ["ScrollUnlinkColumn", "Remove the link of the column", ""], ["ScrollDissolveColumnGroup", "Remove all links of the group", ""], ["ScrollEqualizeGroupColumnWidths", "Equal columns in the group", ""]]
        },
        {
            "text": "Workspaces",
            "rows": [["WorkspaceFocusUp", "Workspace above", "Meta+Ctrl+Up"], ["WorkspaceFocusDown", "Workspace below", "Meta+Ctrl+Down"], ["WorkspaceMoveWindowUp", "Move the window to the workspace above", ""], ["WorkspaceMoveWindowDown", "Move the window to the workspace below", ""], ["WorkspaceMoveColumnUp", "Move the column to the workspace above", "Meta+Ctrl+Alt+PgUp"], ["WorkspaceMoveColumnDown", "Move the column to the workspace below", "Meta+Ctrl+Alt+PgDown"], ["WorkspaceReorderUp", "Move the workspace up", "Meta+Ctrl+Shift+PgUp"], ["WorkspaceReorderDown", "Move the workspace down", "Meta+Ctrl+Shift+PgDown"], ["WorkspaceMoveToMonitorLeft", "Move the workspace to the screen at the left", ""], ["WorkspaceMoveToMonitorRight", "Move the workspace to the screen at the right", ""]]
        },
        {
            "text": "Virtual screens",
            "rows": [["SwapVirtualScreenLeft", "Swap with the screen at the left", "Meta+Ctrl+Alt+Shift+Left"], ["SwapVirtualScreenRight", "Swap with the screen at the right", "Meta+Ctrl+Alt+Shift+Right"], ["SwapVirtualScreenUp", "Swap with the screen above", "Meta+Ctrl+Alt+Shift+Up"], ["SwapVirtualScreenDown", "Swap with the screen below", "Meta+Ctrl+Alt+Shift+Down"], ["RotateVirtualScreensCW", "Rotate the screens clockwise", "Meta+Ctrl+Alt+]"], ["RotateVirtualScreensCCW", "Rotate the screens counterclockwise", "Meta+Ctrl+Alt+["]]
        }
    ]

    // The default shortcuts of Phosphor.
    readonly property var phosphor: [
        {
            "text": "Shell",
            "rows": [["default-overview", "Overview", "Meta"], ["default-launcher", "Launcher", "Meta+Space"], ["default-dashboard", "Dashboard", "Meta+D"], ["default-control-center", "Quick settings", "Meta+C"], ["default-cheatsheet", "List of the shortcuts of the shell", "Meta+/"], ["default-lock", "Lock", "Meta+L"], ["default-power", "Power menu", "Meta+Shift+E"], ["default-terminal", "Terminal", "Meta+Return"]]
        },
        {
            "text": "Windows of Phosphor",
            "rows": [["default-close", "Close the window", "Alt+F4"], ["default-maximize", "Maximize the window", "Meta+PgUp"], ["default-minimize", "Minimize the window", "Meta+PgDown"], ["default-switch-windows", "Next window in the switcher", "Alt+Tab"], ["default-switch-windows-prev", "Previous window in the switcher", "Alt+Shift+Tab"], ["default-switch-app-windows", "Next window of the app", "Alt+Key above Tab"], ["default-switch-app-windows-prev", "Previous window of the app", "Alt+Shift+Key above Tab"], ["default-focus-next", "Next window", "Meta+Tab"], ["default-focus-prev", "Previous window", "Meta+Shift+Tab"]]
        },
        {
            "text": "Keys of the keyboard",
            "rows": [["default-volume-up", "Louder", "Volume up"], ["default-volume-down", "Quieter", "Volume down"], ["default-volume-mute", "Sound off", "Mute"], ["default-mic-mute", "Microphone off", "Microphone mute"], ["default-brightness-up", "Brighter", "Brightness up"], ["default-brightness-down", "Darker", "Brightness down"]]
        },
        {
            "text": "Workspaces",
            "rows": [["default-workspace-prev", "Workspace above", "Meta+Ctrl+Up"], ["default-workspace-next", "Workspace below", "Meta+Ctrl+Down"], ["default-move-to-workspace-prev", "Move the window to the workspace above", "Meta+Ctrl+Alt+PgUp"], ["default-move-to-workspace-next", "Move the window to the workspace below", "Meta+Ctrl+Alt+PgDown"], ["default-workspace-1", "Workspace 1", "Meta+1"], ["default-workspace-2", "Workspace 2", "Meta+2"], ["default-workspace-3", "Workspace 3", "Meta+3"], ["default-workspace-4", "Workspace 4", "Meta+4"], ["default-workspace-5", "Workspace 5", "Meta+5"], ["default-workspace-6", "Workspace 6", "Meta+6"], ["default-workspace-7", "Workspace 7", "Meta+7"], ["default-workspace-8", "Workspace 8", "Meta+8"], ["default-workspace-9", "Workspace 9", "Meta+9"], ["default-move-to-workspace-1", "Move the window to workspace 1", "Meta+Shift+1"], ["default-move-to-workspace-2", "Move the window to workspace 2", "Meta+Shift+2"], ["default-move-to-workspace-3", "Move the window to workspace 3", "Meta+Shift+3"], ["default-move-to-workspace-4", "Move the window to workspace 4", "Meta+Shift+4"], ["default-move-to-workspace-5", "Move the window to workspace 5", "Meta+Shift+5"], ["default-move-to-workspace-6", "Move the window to workspace 6", "Meta+Shift+6"], ["default-move-to-workspace-7", "Move the window to workspace 7", "Meta+Shift+7"], ["default-move-to-workspace-8", "Move the window to workspace 8", "Meta+Shift+8"], ["default-move-to-workspace-9", "Move the window to workspace 9", "Meta+Shift+9"]]
        }
    ]

    // The shortcuts of Mullion.
    readonly property var mullion: [
        {
            "text": "Mullion",
            "rows": [["Duplicate", "Duplicate the zone", "Ctrl+D"], ["SplitHorizontal", "Split the zone, one above the other", "Ctrl+Shift+H"], ["SplitVertical", "Split the zone, side by side", "Ctrl+Alt+V"], ["Fill", "Fill the free space", "Ctrl+Shift+F"]]
        }
    ]

    // The actions of the terminal, with the first default key.
    readonly property var terminal: [
        {
            "text": "Panes",
            "rows": [["swap_left", "Swap pane left", ""], ["swap_right", "Swap pane right", ""], ["swap_up", "Swap pane above", ""], ["swap_down", "Swap pane below", ""], ["rotate_panes_clockwise", "Rotate panes clockwise", "Ctrl+Shift+]"], ["rotate_panes_counterclockwise", "Rotate panes counterclockwise", "Ctrl+Shift+["], ["pane_overview", "Pane overview", "Ctrl+Shift+D"], ["move_pane_to_tab", "Move pane to new tab", ""], ["move_pane_to_window", "Move pane to new window", ""], ["cancel_overlay", "Cancel overlay", "Ctrl+Shift+Alt+Escape"], ["split_right", "Split right", "Ctrl+Shift+E"], ["split_down", "Split down", "Ctrl+Shift+O"], ["split_left", "Split left", ""], ["split_up", "Split up", ""], ["rename_pane", "Change pane title", ""], ["close_pane", "Close pane", "Ctrl+Shift+W"], ["close_other_panes", "Close other panes", ""], ["focus_left", "Focus pane left", "Ctrl+Shift+Left"], ["focus_right", "Focus pane right", "Ctrl+Shift+Right"], ["focus_up", "Focus pane above", "Ctrl+Shift+Up"], ["focus_down", "Focus pane below", "Ctrl+Shift+Down"], ["equalize_splits", "Equalize splits", "Ctrl+Shift+Alt+="], ["toggle_pane_zoom", "Zoom pane", "Ctrl+Shift+Return"], ["toggle_sync_input", "Input to all panes of the tab", ""], ["resize_left", "Resize pane left", "Ctrl+Shift+Alt+Left"], ["resize_right", "Resize pane right", "Ctrl+Shift+Alt+Right"], ["resize_up", "Resize pane up", "Ctrl+Shift+Alt+Up"], ["resize_down", "Resize pane down", "Ctrl+Shift+Alt+Down"], ["open_file_manager", "Open file manager here", ""]]
        },
        {
            "text": "Settings of the terminal",
            "rows": [["use_package_shaders", "Use package shaders", ""], ["end_script_key_mode", "End script key mode", "Ctrl+Shift+Escape"], ["command_palette", "Command palette", "Ctrl+Shift+P"], ["show_menu", "Show menu", ""], ["show_tab_menu", "Show tab menu", ""], ["reload_config", "Read the configuration again", "Ctrl+Shift+R"], ["open_config", "Open the configuration file", "Ctrl+Shift+,"], ["open_profile", "Open the profile file", ""], ["choose_theme", "Choose theme", ""], ["choose_color_scheme", "Choose the dark mode", ""], ["whats_new", "What is new", ""], ["manage_packages", "Packages", ""]]
        },
        {
            "text": "Tabs",
            "rows": [["detach_tab", "Detach tab to new window", ""], ["detach_tab_background", "Detach tab to background", ""], ["new_tab", "New tab", "Ctrl+Shift+T"], ["close_tab", "Close tab", "Ctrl+Shift+Q"], ["close_other_tabs", "Close other tabs", ""], ["rename_tab", "Change tab title", ""], ["choose_tab_color", "Tab color", ""], ["move_tab_left", "Move tab left", "Ctrl+Shift+Alt+PgUp"], ["move_tab_right", "Move tab right", "Ctrl+Shift+Alt+PgDown"], ["goto_tab_1", "Go to tab 1", "Alt+1"], ["goto_tab_2", "Go to tab 2", "Alt+2"], ["goto_tab_3", "Go to tab 3", "Alt+3"], ["goto_tab_4", "Go to tab 4", "Alt+4"], ["goto_tab_5", "Go to tab 5", "Alt+5"], ["goto_tab_6", "Go to tab 6", "Alt+6"], ["goto_tab_7", "Go to tab 7", "Alt+7"], ["goto_tab_8", "Go to tab 8", "Alt+8"], ["goto_tab_9", "Go to the last tab", "Alt+9"], ["next_tab", "Next tab", "Ctrl+Tab"], ["previous_tab", "Previous tab", "Ctrl+Shift+Tab"], ["last_tab", "Last used tab", ""], ["close_tabs_left", "Close tabs to the left", ""], ["close_tabs_right", "Close tabs to the right", ""]]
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
            "rows": [["show_last_output", "Last command in the pager", ""], ["show_first_output_on_screen", "First command of the screen in the pager", ""], ["show_last_visited_output", "Last visited command in the pager", ""], ["clear_screen", "Clear screen and scrollback", "Ctrl+Shift+K"], ["clear_scrollback", "Clear scrollback", ""], ["save_scrollback", "Save scrollback", ""], ["reset", "Reset terminal", ""], ["toggle_read_only", "Read-Only", ""], ["scroll_page_up", "Scroll page up", "Shift+PgUp"], ["scroll_page_down", "Scroll page down", "Shift+PgDown"], ["scroll_top", "Scroll to top", "Shift+Home"], ["scroll_bottom", "Scroll to bottom", "Shift+End"], ["jump_prompt_up", "Jump to previous prompt", "Ctrl+Shift+Z"], ["jump_prompt_down", "Jump to next prompt", "Ctrl+Shift+X"]]
        },
        {
            "text": "Notifications",
            "rows": [["notify_on_finish", "Notification after the next command", ""], ["monitor_activity", "Notification after activity", ""], ["monitor_silence", "Notification after silence", ""]]
        }
    ]
}
