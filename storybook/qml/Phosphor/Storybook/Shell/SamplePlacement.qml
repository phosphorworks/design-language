// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton
import QtQuick

// Sample workspaces, and a sample of what the placement engine does. The real shell gets the
// positions of the windows from the engine. This object gives each mode a different look, so that
// the overview and the stage have real pictures to show.
QtObject {
    // The workspaces are dynamic. A workspace that has no window goes away, and one empty workspace
    // is always at the end, for the next window. `name` is the name that the user gave. An empty
    // `name` means that there is none: the shell shows no "Workspace 4" in its place.
    //
    // Each workspace: { name, windows }. Each window: { icon, title, focused, app }. `app` is the
    // name of the app, for the chip of the focused app.
    readonly property var workspaces: [
        {
            "name": "Develop",
            "windows": [
                {
                    "icon": "edit",
                    "title": "Shell.qml",
                    "app": "Kate",
                    "focused": true
                },
                {
                    "icon": "globe",
                    "title": "Firefox"
                },
                {
                    "icon": "terminal",
                    "title": "Afterglow"
                }
            ]
        },
        {
            "name": "Build",
            "windows": [
                {
                    "icon": "terminal",
                    "title": "cmake",
                    "app": "Afterglow",
                    "focused": true
                },
                {
                    "icon": "terminal",
                    "title": "ctest"
                }
            ]
        },
        {
            "name": "Listen",
            "windows": [
                {
                    "icon": "music",
                    "title": "Music",
                    "app": "Music",
                    "focused": true
                },
                {
                    "icon": "folder",
                    "title": "Files"
                },
                {
                    "icon": "globe",
                    "title": "Firefox"
                },
                {
                    "icon": "terminal",
                    "title": "Afterglow"
                },
                {
                    "icon": "chat",
                    "title": "Messages"
                },
                {
                    "icon": "tune",
                    "title": "Settings"
                }
            ]
        },
        {
            "name": "",
            "windows": []
        }
    ]

    // The names that the user gave. A workspace after them has no name.
    readonly property var _names: ["Develop", "Build", "Listen", "", "Tests", "", "", "Release", "", "Review", "", ""]

    // A sample with `count` workspaces, for a story about the number of them. One workspace is a
    // desktop with no window.
    function sample(count: int): var {
        return Array.from({
            "length": count
        }, (unused, index) => ({
                    "name": index === count - 1 ? "" : _names[index % _names.length],
                    "windows": index === count - 1 ? [] : workspaces[index % 3].windows
                }));
    }

    // The windows of `workspace` in `mode`, each with its position and with these keys:
    // `floating` is true for a window in no zone. It has no position in the layout.
    // `asks` is true when the window or one of its tabs wants attention.
    //
    // `zones` of a workspace are the zones of its layout, each as [x, y, w, h]. Then `zone` of a window is the
    // index of its zone, and a window without it is in no zone. A workspace without `zones` has a zone for each
    // window.
    function place(workspace: var, mode: string, fit = true): var {
        const windows = workspace?.windows ?? [];
        const zones = mode === "snapping" ? workspace?.zones ?? null : null;
        const boxes = arrange(windows, mode, fit);
        return windows.map((window, index) => {
            const zone = zones?.[window.zone ?? -1] ?? null;
            const box = zones === null ? boxes[index] : {
                "x": zone?.[0] ?? 0,
                "y": zone?.[1] ?? 0,
                "w": zone?.[2] ?? 0,
                "h": zone?.[3] ?? 0
            };
            return Object.assign({}, window, box, {
                "title": window.title ?? "",
                "focused": window.focused === true,
                "floating": box.w === 0,
                "asks": asks(window)
            });
        });
    }

    function asks(window: var): bool {
        return window.urgent === true || (window.tabs ?? []).some(tab => tab.urgent === true);
    }

    // The indexes of the workspaces that have a window, for WorkspaceStrip.
    function occupied(list: var): var {
        return list.map((workspace, index) => workspace.windows.length > 0 ? index : -1);
    }

    // The windows with the focus at `index`, or with no focus at -1. Each workspace remembers its
    // focused window, but only the current workspace shows it: one window has the focus.
    function focusAt(windows: var, index: int): var {
        return windows.map((window, at) => Object.assign({}, window, {
                "focused": at === index
            }));
    }

    // The windows with a position each, as `x`, `y`, `w` and `h`. A value is a part of the screen,
    // from 0 to 1. In the scrolling mode the strip is wider than the screen, so `x` can be above 1.
    // `fit` makes the strip fit the screen, for a small picture.
    function arrange(windows: var, mode: string, fit = true): var {
        const count = windows.length;
        return windows.map((window, index) => {
            let box;
            if (mode === "scrolling") {
                const width = fit ? Math.min(0.42, 1 / Math.max(1, count)) : count > 2 ? 0.42 : 1 / Math.max(1, count);
                box = [index * width, 0, width, 1];
            } else if (mode === "snapping") {
                const columns = Math.min(3, Math.max(1, count));
                const rows = Math.ceil(count / columns);
                box = [(index % columns) / columns, Math.floor(index / columns) / rows, 1 / columns, 1 / rows];
            } else if (mode === "off") {
                // The windows float, each at its own position.
                const step = Math.min(0.12, 0.4 / Math.max(1, count - 1));
                box = [0.06 + index * step, 0.06 + index * step, 0.52, 0.5];
            } else if (count === 1) {
                box = [0, 0, 1, 1];
            } else if (index === 0) {
                box = [0, 0, 0.58, 1];
            } else {
                box = [0.58, (index - 1) / (count - 1), 0.42, 1 / (count - 1)];
            }
            return {
                "icon": window.icon,
                "title": window.title ?? "",
                "focused": window.focused === true,
                "x": box[0],
                "y": box[1],
                "w": box[2],
                "h": box[3]
            };
        });
    }
}
