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
| Build | `../workspace/tools/run-slot cmake --build --preset dev` |
| Run | `build/storybook/phosphor-storybook` |
| List the stories | `build/storybook/phosphor-storybook --list` |
| Render one story | `build/storybook/phosphor-storybook --story ID --shot shots/ID.png` |
| Check the text | `python3 .claude/skills/dl-write/check_prose.py` |

- Run `dev` and `local` builds through `../workspace/tools/run-slot` for the slot lock and 15 GB memory cap.
- The `dl-build` skill gives the details. The `standalone` preset builds in seconds. Its first configure downloads
  the pinned phosphor-components archive into `.cache/cpm`.
- The `standalone` preset shows the pinned components. To change a component, use the `components` preset. It loads
  the two modules from `../phosphor-components`, so a saved file there shows at once.
- The tests are `prose` (the text checker), `text-weight` (each text has weight 500 or 600), and
  `stories-render-dark`, `stories-render-light` and `stories-render-system`. The render tests
  load each story without a display and fail on a QML error or a warning. `quick-panel` and `window-map` press the
  controls of these two panels.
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
  component does. The rules of the design language are in `.claude/rules/design-language.md` of phosphor-components.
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
- The storybook host (`storybook/*.cpp`) is C++23 with `QT_NO_KEYWORDS` and `QT_NO_CAST_FROM_ASCII`. Use `Q_EMIT`,
  `Q_SIGNALS`, `QStringLiteral` and `QLatin1String`. A member has the name `m_camelCase`.
- A comment tells why, not what.

## Other repositories

- workspace: `workspace.repos` lists the repository, so `vcs import` clones it beside the others.
- phosphor-components: has `Phosphor.Design` and `Phosphor.Style` in `libs/phosphor-design/` and
  `libs/phosphor-style/`, and the rules for them in `.claude/rules/design-language.md`.
  `cmake/DesignDependencies.cmake` pins one commit. Its third module, `Phosphor.Components`, builds on
  `Phosphor.Design`, and three of its types import `org.phosphor.animation`. Its stories live in
  `storybook/stories-phosphor/05-Components/`.
- phosphor-libs and phosphor-shell-libs: `cmake/DesignDependencies.cmake` pins one commit of each, and only the
  `dev` preset and the `local` preset build them. A shipped component that needs a change gets a pull request
  there.
- phosphor-shell-libs makes the real shell surfaces. The surfaces in `storybook/qml/Phosphor/Storybook/Shell/` are
  reference designs. The Paper preset and the Ember preset of the Settings story are the values of phosphor-theme.

## Where things are

[docs/MOCKUPS.md](docs/MOCKUPS.md) holds the full file map for the design guide, storybook host, stories, reference
surfaces, mockups and tests.

| Area | Files |
| --- | --- |
| Tokens, components and style | phosphor-components: `libs/phosphor-design/qml/Phosphor/Design/` and `libs/phosphor-style/qml/Phosphor/Style/` |
| Pins | `cmake/DesignDependencies.cmake` |
| Storybook host and QML | `storybook/main.cpp`, `storybook/session.*`, `storybook/qml/` |
| Stories and tests | `storybook/stories/`, `storybook/stories-phosphor/`, `storybook/tests/render_stories.py` |
