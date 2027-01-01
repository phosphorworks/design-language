<!-- SPDX-FileCopyrightText: 2026 Phosphor Works Team -->
<!-- SPDX-License-Identifier: LGPL-2.1-or-later -->

# Storybook mockups and layout

This page maps the stories, reference surfaces, mockups, host files and tests of the design-language repository for
contributors.

## Reference surfaces and mockups

| Area | Files |
| --- | --- |
| Shell surfaces | `storybook/qml/Phosphor/Storybook/Shell/` holds each panel, dialog and screen of the shell from `Phosphor.Design` with sample data. The shell libraries build the real surfaces. `storybook/stories/03-Shell/` shows each state, and the Desktop story puts the panels on one bar. |
| App windows | `storybook/qml/Phosphor/Storybook/Apps/` holds the settings app in `WindowFrame` and the terminal with its own frame for hidden title bars. `storybook/stories/04-Apps/` shows them. The settings window changes the real theme of the storybook. |
| Settings mockups | `FacetSettings.qml`, `Pz*Page.qml` and `Fc*Page.qml` (including `FcPrivacyPage.qml`) in `Apps/` mock Facet, the suite settings app. `modules` selects which apps add pages. `SettingsNav.qml` holds the tree of the sidebar and the page of each entry. `PlacementRows.qml`, `LookRows.qml`, `SystemRows.qml` and `AppRows.qml` hold each row one time, with its name, range, default and key. `SettingsSpec.qml` builds the rows, `SettingsModel.qml` joins the files, and `SettingsPage.qml` shows a page. A row names the `module` or the mode that it needs, so one page is correct on both desktops. `ActionNames.qml` holds the names of the rule conditions, the rule actions and the shortcuts. `SettingsCheck.qml` holds the rules for this data: sentence case, words, units, and one name and one place for each key. A label also has the normal word order, and a row does not repeat the title of its section. A capture of `SettingsTree.qml` prints each fault, so the render tests fail. `Pz*Dialogs.qml` holds the dialogs, and `FcWhatsNewPage.qml` shows release notes. `whole` makes the window as high as its page. `storybook/stories/05-Settings/` shows it with fixed values. Its stories `35-OwnValueList.qml`, `36-ChipList.qml` and `37-PairList.qml` draw the parts of `Phosphor.Settings` with the same names. `38-TerminalDialogs.qml` shows the dialogs of the Afterglow pages from `TerminalSettingsDialogs.qml`, and `39-BlockedNotifications.qml` shows the list of blocked notifications. `40-EffectParameters.qml` shows the dialog for the parameters of the Afterglow effects from `TerminalEffectDialog.qml`, and `42-EffectParameterList.qml` shows the open list of one parameter. |
| Placement mockups | `storybook/qml/Phosphor/Storybook/Placement/` mocks the placement surfaces: layout display, key feedback, layout picker, drag zones, zone selector, snap assist and column tabs. `storybook/stories/06-Placement/` shows them on `ScreenScene`. |
| Terminal mockups | `TerminalWindow.qml`, `TerminalPane.qml` and `TerminalRedactionBar.qml` in `Apps/` mock Afterglow with its tabs, panes, redaction bar and overlays (`overlay` selects the surface). They also cover flush top-edge tabs, compact pane headers, maximized panes, drag previews and scoped close confirmations. `OpenMenu.qml` draws `MenuItem` entries open for single-frame stories. `TerminalTransferDialog.qml` uses `DialogCard`, `PathList` and `TaskRow`. `storybook/stories/07-Terminal/` shows them. |
| Greeter mockups | `storybook/qml/Phosphor/Storybook/Greeter/` mocks Lanthorn, the greeter (the login screen) of the suite. `GreeterScreen` is one output: the wallpaper, a layout and the shell body. `GreeterRegistry` holds the widgets (`widgets/`) and the layouts (`layouts/`), and `GreeterSlot` puts a widget into a layout by its id. `GreeterModel` is the state that each widget reads. `GreeterScene` is the greeter to use, and its `demo` plays one move. `GreeterOutputs` shows three outputs. `GreeterPalette` gives the colors and the luminance of a look to the real theme of the storybook, as an owner of `PaletteOwner`. `GreeterWallpaper` shows the picture of a look with `WallpaperPicture`, or the built-in wallpaper. `GreeterSamples` has the sample accounts, and its looks are pictures and palettes of `WallpaperSamples`. `layouts/Fallback.qml` is the safe layout, which the screen loads when a layout fails. `storybook/stories/13-Lanthorn/` shows each state, each layout, the outputs and the widgets, and has one story for each move. |
| Cursor theme | `storybook/qml/Phosphor/Storybook/Cursors/` holds `CursorShapes`, `CursorGlyph` and `CursorOverlay` for all 35 Phosphor cursor shapes (`wp_cursor_shape_v1` plus `dnd-ask`). `storybook/stories/10-Cursors/` shows the catalog, 4x hotspot loupe, contrast surfaces and live playground. |
| Window chrome | `storybook/qml/Phosphor/Storybook/Chrome/` holds `ChromeSpec`, `WindowFrame`, `TitleBar`, `WindowButton` and `TabStrip` for Phosphor server-side decorations. `storybook/stories/11-WindowChrome/` shows titlebar anatomy, states, layout modes and desktop context below the Lambent bar. |
| Wallpaper mockups | `storybook/qml/Phosphor/Storybook/Wallpaper/` mocks the wallpaper picker of the shell, a panel of the shell body (`WallpaperPanel`). `WallpaperScene` puts it on a screen, where the desktop is the preview and the shell takes the colors of the picture. Its `demo` plays one move of the picker. `WallpaperPicture` draws a sample picture and plays the changes of the wallpaper. `WallpaperSamples` makes the library, which has no picture files. `storybook/stories/12-Wallpaper/` shows each state and has one story for each move. `WallpaperScene` changes the real theme of the storybook. `PaletteOwner` in `Apps/` gives the palette to the settings window or the scene that the user changed last. |
| Code editor mockups | `storybook/qml/Phosphor/Storybook/Limn/` mocks Limn, the code editor and Markdown previewer of the suite. `LimnWindow` combines `LimnSidebar` (file tree, outline, search and source control) and `LimnCodePane` (breadcrumbs, Git gutter, diagnostics, minimap and find and replace). `LimnSamples` maps syntax roles to semantic `Theme` roles for `LimnCodePane` and `LimnPreviewPane`. `LimnPreviewPane` renders Markdown prose and Mermaid flowcharts in split and full render view modes. `LimnDiffPane`, `LimnBottomDrawer` and `LimnOverlays` render the remaining surfaces from `LimnSamples`. `storybook/stories/14-Limn/` shows the editor, Markdown and Mermaid preview, splits, search, palettes, diagnostics, Git diff, prompts and workspace states. |
| Sample pictures | `storybook/assets/` holds small covers drawn from the brand colors. |
| Browser mockup | `mockup/index.html` holds the first sketch of this language for reference. The QML is the authority. |

## Storybook and guide files

| Area | Files |
| --- | --- |
| Tokens, components and style | phosphor-components: `libs/phosphor-design/qml/Phosphor/Design/` and `libs/phosphor-style/qml/Phosphor/Style/`. |
| Design guide | `storybook/stories/01-Foundations/NN-Name.qml` covers principles, color, typography, spacing, layout, shape, icons, motion, states, writing, accessibility, cursors and window chrome. The number sets the sidebar sequence. |
| Storybook host | `storybook/main.cpp` handles the window, import paths, reload and `--shot`. `storybook/session.*` stores data that a reload keeps. |
| Storybook QML | `storybook/qml/Main.qml` and `storybook/qml/Phosphor/Storybook/` (`Story`, `Variant`, `Doc`, `Spec`, `DoDont`). |
| Stories | `storybook/stories/NN-Group/Name.qml`. The directory is the group and the file is the story. |
| Shipped component stories | `storybook/stories-phosphor/`. Only the `dev` preset and the `local` preset build them. |

## Pins, tests and build files

| Area | Files |
| --- | --- |
| Pins | `cmake/DesignDependencies.cmake` pins one commit each of phosphor-components, phosphor-libs and phosphor-shell-libs. |
| Phosphor libraries | `cmake/DesignPhosphor.cmake` adds the libraries of the two pinned commits in dependency sequence. |
| Tests | `storybook/tests/render_stories.py` renders each story. `CMakeLists.txt` and `storybook/CMakeLists.txt` register the tests. |
| CI | `.github/workflows/ci.yml` calls the shared C++ CI. Its packages live in `.github/ci/arch-packages.txt`. |
