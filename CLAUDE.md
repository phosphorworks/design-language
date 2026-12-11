<!-- SPDX-FileCopyrightText: 2026 Phosphor Works Team -->
<!-- SPDX-License-Identifier: LGPL-2.1-or-later -->

<!-- BEGIN shared: tools/sync writes this block from workspace/sync/claude-header.md. Change it there. -->
# design-language

This file has two parts. The rules that every phosphor-works repository follows come first, from the conventions of
the workspace repository, imported below. The sections after them belong to this repository only: what it is, its
layout, how to build and test it, and its own rules, code, skills and agents, and links to the other repositories.
A section here does not repeat a convention. When a section and the conventions disagree, change one of them so
that they agree.

The Claude Code tooling comes from the plugins that `.claude/settings.json` enables and `workspace/tools/setup`
installs. The `phosphor-works` plugin has the command guard, the shared skills (`phosphor-works:build`, `debug`,
`code-audit`, `record-lesson`, `new-repo`), the shared reviewers, and the lesson index, which adds the lessons that
fit each prompt.

@../workspace/claude/conventions.md
<!-- END shared -->

## Overview

The storybook of the Phosphor design language. `phosphor-storybook` shows each token, each component and each
shell surface in each of its states, with the real QML. It reloads when a file changes.

The repository holds no QML that an app links. The tokens and the components (`Phosphor.Design`) and the Qt Quick
Controls style (`Phosphor.Style`) are libraries of the phosphor-components repository. This repository pins one
commit of it and shows those two modules.

| Part | Purpose |
| --- | --- |
| `phosphor-storybook` | The tool. It loads its own QML and the QML of the two modules from source files |
| The stories | One page for each token group, component, shell surface and app window |
| The design guide | The Foundations stories. Their tables read the values of the tokens |
| The reference surfaces | The panels and windows of the shell and the apps, made from `Phosphor.Design` with sample data |

The repository is not released and installs nothing.

## Layout

- `storybook/` is the tool: the host (`*.cpp`), its QML (`qml/`), the stories (`stories/`) and the tests
  (`tests/`). It also has the stories of shipped components (`stories-phosphor/`) and sample pictures (`assets/`).
- `cmake/` pins phosphor-components and the phosphor libraries, and adds the libraries to the storybook.
- `mockup/index.html` is the first sketch of this language.
- `.claude/` has the skills and the reviewers of this repository.

## Build and test

| Task | Command |
| --- | --- |
| Configure, build and test with only Qt | `cmake --workflow --preset standalone` |
| The same, with the phosphor-components checkout | `cmake --workflow --preset components` |
| Run the tests again | `ctest --preset standalone` |
| Configure with the pinned phosphor libraries | `cmake --preset dev` |
| Configure with the checkouts next to this repository | `cmake --preset local` |
| Build | `systemd-run --user --scope -p MemoryMax=6G -p MemorySwapMax=0 cmake --build --preset dev` |
| Run | `build/storybook/phosphor-storybook` |
| List the stories | `build/storybook/phosphor-storybook --list` |
| Render one story | `build/storybook/phosphor-storybook --story ID --shot shots/ID.png` |
| Check the text | `python3 .claude/skills/dl-write/check_prose.py` |

- The `dl-build` skill gives the details. The `standalone` preset builds in seconds. Its first configure downloads
  the pinned phosphor-components archive into `.cache/cpm`.
- The `standalone` preset shows the pinned components. To change a component, use the `components` preset. It loads
  the two modules from `../phosphor-components`, so a saved file there shows at once.
- The tests are `prose` (the text checker) and `stories-render-dark` and `stories-render-light`. The render tests
  load each story without a display and fail on a QML error or a warning.
- CI is the shared C++ CI of the workspace repository (`cpp-ci.yml`), with the `standalone` preset on Arch. No job
  builds the `dev` preset. There is no flake, so the Nix jobs are off.
- Git ignores `shots/`. Put renders there.

## Rules

### Layers

- **No reusable QML here.** A token, a component or a control of the style is a file of phosphor-components. This
  repository has only what the storybook needs: the host, the story types, the stories and the reference surfaces.
- **A reference surface is not a component.** The surfaces in `storybook/qml/Phosphor/Storybook/` use sample data.
  When two surfaces need the same part, the part goes to `Phosphor.Design` in phosphor-components.
- **The `standalone` preset needs only Qt.** The storybook builds nothing of the phosphor-components tree. Only the
  `dev` preset and the `local` preset compile phosphor libraries, for the stories of shipped components.

### Tokens and stories

- **Each component has a story, and each state has a variant.** The user examines a change in the storybook. A
  component without a story is not complete (`dl-add-component`).
- **The guide reads the tokens.** The Foundations stories are the design guide. Their tables show values from
  `Theme`, `Metrics` and `Motion`. When a token changes in phosphor-components, change its guide page in the pull
  request that moves the pin. Do not type the value of a token into a guide page.
- **A story uses only tokens.** A story and a reference surface read `Theme`, `Metrics` and `Motion`, as a
  component does. The rules of the design language are in the CLAUDE.md of phosphor-components.
- **A build is not a test.** The build compiles no QML, so a build without errors tells nothing about the QML.
  Render the stories that a change affects, in the two schemes (`dl-verify-render`). A render shows one frame and
  cannot show motion. Tell the user when motion is not verified. Run the tests before you complete a change.
- **A change to a component is two pull requests.** The first changes phosphor-components. The second moves the pin
  in `cmake/DesignDependencies.cmake` and changes the stories. Verify the two together with the `components`
  preset before you open the first.

### License

- Every file is `LGPL-2.1-or-later` (`COPYING.LESSER`), the tests included.
- `REUSE.toml` gives the license of a file that cannot contain a comment.

### Text

- Storybook text is user-facing text.
- The `dl-write` skill has the checker for the writing rules of the conventions. Run it before you complete a
  change that adds text.
- A string in a story follows the Writing page of the guide.

## Code

- A QML file has the name `PascalCase.qml`. Ids, properties and functions are `camelCase`. A property or a
  function that is not API starts with `_`.
- Use a binding where an assignment is not necessary. Use a typed property, not `var`. Use `required property` in
  a delegate.
- The storybook host (`storybook/*.cpp`) is C++20 with `QT_NO_KEYWORDS` and `QT_NO_CAST_FROM_ASCII`. Use `Q_EMIT`,
  `Q_SIGNALS`, `QStringLiteral` and `QLatin1String`. A member has the name `m_camelCase`.
- A comment tells why, not what.

## Skills and agents

The shared skills and reviewers come from the `phosphor-works` plugin. The skills of this repository are in
`.claude/skills/`.

| Skill | Contents |
| --- | --- |
| `dl-build` | The presets, the pins, how to use a checkout or a branch, the memory limit |
| `dl-add-component` | The files that a component changes: the QML and the two lists in phosphor-components, the story here |
| `dl-verify-render` | How to render a story without a display, what to render, what a render cannot show |
| `dl-write` | The checker for the writing rules, and examples |

The reviewers of this repository are in `.claude/agents/review/`. Each reviewer reports findings for one area. A
reviewer does not build and does not edit.

| Reviewer | Area |
| --- | --- |
| `dl-design-reviewer` | Does a component, a story or a surface obey the design language? |
| `dl-qml-reviewer` | Is the QML correct? |
| `dl-build-reviewer` | CMake, the host, the licenses, the Claude setup |

## Other repositories

- workspace: `workspace.repos` lists the repository, so `vcs import` clones it beside the others.
- phosphor-components: has `Phosphor.Design` and `Phosphor.Style` in `libs/phosphor-design/` and
  `libs/phosphor-style/`, and the rules for them in its CLAUDE.md. `cmake/DesignDependencies.cmake` pins one
  commit. Its third module, `Phosphor.Components`, uses Kirigami and has no stories here yet.
- phosphor-libs and phosphor-shell-libs: `cmake/DesignDependencies.cmake` pins one commit of each, and only the
  `dev` preset and the `local` preset build them. A shipped component that needs a change gets a pull request
  there.
- phosphor-shell-libs makes the real shell surfaces. The surfaces in `storybook/qml/Phosphor/Storybook/Shell/` are
  reference designs. The Paper preset and the Ember preset of the Settings story are the values of phosphor-theme.

## Where things are

| Area | Files |
| --- | --- |
| The tokens, the components and the style | phosphor-components: `libs/phosphor-design/qml/Phosphor/Design/` and `libs/phosphor-style/qml/Phosphor/Style/` |
| The pins | `cmake/DesignDependencies.cmake`: one commit of phosphor-components, one of phosphor-libs and one of phosphor-shell-libs |
| The design guide | `storybook/stories/01-Foundations/NN-Name.qml`: principles, color, typography, spacing, layout, shape, icons, motion, states, writing, accessibility. The number sets the sequence in the sidebar |
| Storybook host | `storybook/main.cpp` (the window, the import paths, the reload, `--shot`), `storybook/session.*` (the data that a reload keeps) |
| Storybook QML | `storybook/qml/Main.qml`, and `storybook/qml/Phosphor/Storybook/` (`Story`, `Variant`, `Doc`, `Spec`, `DoDont`) |
| Stories | `storybook/stories/NN-Group/Name.qml`. The directory is the group and the file is the story |
| Shell surfaces | `storybook/qml/Phosphor/Storybook/Shell/`: each panel, dialog and screen of the shell, made from `Phosphor.Design` with sample data. They are reference designs. The shell libraries make the real surfaces. `storybook/stories/03-Shell/` shows each state, and the Desktop story puts the panels on one bar |
| App windows | `storybook/qml/Phosphor/Storybook/Apps/`: the settings app and the terminal as reference designs in `WindowFrame`. `storybook/stories/04-Apps/` shows them. The settings window changes the real theme of the storybook |
| Settings mockups | `FacetSettings.qml`, the `Pz*Page.qml` files and `FcModulePage.qml` in the same directory: a mockup of Facet, the settings app of the suite. `modules` selects the apps that add pages. It has the navigation tree of phosphor-works-archive/workspace#96, one page for each kind of page and the large editors. It also has example pages of Lambent, Afterglow and Phosphor. The release notes are a page that opens from About (`FcWhatsNewPage.qml`). `storybook/stories/05-Settings/` shows it. The values are fixed |
| Placement mockups | `storybook/qml/Phosphor/Storybook/Placement/`: the surfaces that the placement engine shows on the screen, as mockups. They are the layout display, the answer to a key, the layout picker and the zones during a drag. They are also the zone selector, snap assist and the tabs of a column. `storybook/stories/06-Placement/` shows them on `ScreenScene`, a screen with windows |
| Terminal mockups | `TerminalWindow.qml` and `TerminalPane.qml` in `storybook/qml/Phosphor/Storybook/Apps/`: the window of the Afterglow terminal, with its tabs, its panes and each surface that opens on top of them. `overlay` selects the surface. `OpenMenu.qml` is its menu, and the file manager mockup uses it too. It draws the `MenuItem` entries of `Phosphor.Style` open in place of a `Menu` popup, because a story shows one frame. The tabs and the controls of the app are in a `WindowRow` of `Phosphor.Design`, below the title bar of the desktop. `TerminalTransferDialog.qml` is the question of a file transfer, a `DialogCard` with a `PathList`. A `TaskRow` card shows the state of the transfer. `storybook/stories/07-Terminal/` shows them |
| Sample pictures | `storybook/assets/`: small covers that a script drew from the brand colors |
| Stories of shipped components | `storybook/stories-phosphor/`. Only the `dev` preset and the `local` preset build them |
| Tests | `storybook/tests/render_stories.py` renders each story. `CMakeLists.txt` and `storybook/CMakeLists.txt` register the tests |
| CI | `.github/workflows/ci.yml` calls the shared C++ CI. Its packages are in `.github/ci/arch-packages.txt` |
| The phosphor libraries | `cmake/DesignPhosphor.cmake` adds the libraries of the two pinned commits in dependency sequence |
| Browser mockup | `mockup/index.html`: the first sketch of this language, kept for reference. The QML is the authority |
