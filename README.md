<!-- SPDX-FileCopyrightText: 2026 Phosphor Works Team -->
<!-- SPDX-License-Identifier: LGPL-2.1-or-later -->

# design-language

The storybook of the design language of the [phosphor-works](https://github.com/phosphorworks) apps. It shows each
token, each component and each shell surface in each of its states, with the real QML, and it contains the design
guide.

The tokens, the components and the Qt Quick Controls style are in
[phosphor-components](https://github.com/phosphorworks/phosphor-components), as the `Phosphor.Design` module and
the `Phosphor.Style` module. This repository pins one commit of it and holds no QML that an app links.

| Part | Purpose |
| --- | --- |
| `phosphor-storybook` | The tool. It loads the QML from source files and reloads when a file changes |
| The stories | One page for each token group, component, shell surface and app window |
| The design guide | The Foundations stories: principles, color, typography, spacing, layout, shape, icons, motion, states, writing, accessibility, cursors and window chrome |

The repository is not released and installs nothing.

## Build

The build needs CMake 3.25, Ninja, a C++23 compiler, Python 3 and Qt 6.10 (Quick and Quick Controls).

```sh
cmake --workflow --preset standalone
```

That command configures into `build-standalone/`, builds the storybook and runs the tests. The first configure
downloads the phosphor-components commit that `cmake/DesignDependencies.cmake` pins into `.cache/cpm`. The build
compiles nothing of that tree. The tests render each story without a display, in the dark scheme and in the light
scheme.

| Preset | What it shows |
| --- | --- |
| `standalone` | The pinned components, with only Qt |
| `components` | The components of the checkout at `../phosphor-components`, with only Qt |
| `dev` | Also the components that phosphor-libs and phosphor-shell-libs ship, from two pinned commits |
| `local` | As `dev`, with the three checkouts next to this repository |

The `dev` preset builds nine libraries from [phosphor-libs](https://github.com/phosphorworks/phosphor-libs) and
[phosphor-shell-libs](https://github.com/phosphorworks/phosphor-shell-libs). It also needs extra-cmake-modules,
Wayland and the private headers of Qt.

## The storybook

```sh
build-standalone/storybook/phosphor-storybook
```

When you save a file, the storybook loads the QML again and keeps the current story. The toolbar changes the
scheme, the accent, the corner radius, the density, the text size, the material and the speed of motion.

To change a component and see it at once, build the `components` preset and edit the files of
`../phosphor-components`:

```sh
cmake --workflow --preset components
build-components/storybook/phosphor-storybook
```

Each table in the design guide reads its values from the tokens.

```sh
build-standalone/storybook/phosphor-storybook --list
build-standalone/storybook/phosphor-storybook --story controls-button --shot button.png
```

The first command prints the id of each story. The second command renders one story to a file and opens no window.

## Change a component

A change to a token, a component or the style is a pull request in phosphor-components. A second pull request here
moves the pin in `cmake/DesignDependencies.cmake` and changes the stories.

## Contributing

[CONTRIBUTING.md](CONTRIBUTING.md) tells how to propose a change, which licenses apply, and how to sign off your
commits.

## License

LGPL-2.1-or-later. See `COPYING.LESSER`.
