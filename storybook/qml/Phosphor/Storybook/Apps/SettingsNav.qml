// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The pages of the settings, in the order of the sidebar. An entry with a `module` is there only when the window has
// that module. An entry with a `mode` is there only when that placement mode is on. A new mode adds its pages with
// one entry. A tab is a text, or an entry of the same kind.
QtObject {
    readonly property var tree: [
        {
            "heading": true,
            "text": "Window management"
        },
        {
            "id": "general",
            "text": "General",
            "icon": "tune",
            "module": "placement",
            "tabs": ["Placement", "Excluded windows"]
        },
        {
            "id": "screens",
            "text": "Screens",
            "icon": "screen",
            "module": "placement",
            "tabs": ["Overview", "Virtual screens",
                {
                    "text": "Size and position",
                    "module": "phosphor"
                },
                {
                    "text": "Color",
                    "module": "phosphor"
                }
            ]
        },
        {
            "id": "workspaces",
            "text": "Workspaces",
            "icon": "tray",
            "module": "placement",
            "tabs": ["Behavior", "Named workspaces",
                {
                    "text": "Tags and scratchpads",
                    "module": "phosphor"
                }
            ]
        },
        {
            "id": "window-behavior",
            "text": "Window behavior",
            "icon": "window",
            "module": "placement",
            "tabs": ["New windows", "Dragging",
                {
                    "text": "Drag selector",
                    "mode": ["snapping", "scrolling"]
                },
                "Focus"]
        },
        {
            "text": "Snapping",
            "icon": "zones",
            "module": "placement",
            "drill": true,
            "children": [
                {
                    "id": "snapping-general",
                    "text": "General",
                    "icon": "tune"
                },
                {
                    "id": "snapping-layouts",
                    "text": "Layouts",
                    "icon": "zones"
                }
            ],
            "mode": "snapping"
        },
        {
            "text": "Tiling",
            "icon": "tiling",
            "module": "placement",
            "drill": true,
            "children": [
                {
                    "id": "tiling-general",
                    "text": "General",
                    "icon": "tune"
                },
                {
                    "id": "tiling-algorithms",
                    "text": "Algorithms",
                    "icon": "tiling"
                }
            ],
            "mode": "tiling"
        },
        {
            "text": "Scrolling",
            "icon": "scrolling",
            "module": "placement",
            "drill": true,
            "children": [
                {
                    "id": "scrolling-general",
                    "text": "General",
                    "icon": "tune"
                },
                {
                    "id": "scrolling-columns",
                    "text": "Columns",
                    "icon": "bar"
                },
                {
                    "id": "scrolling-templates",
                    "text": "Templates",
                    "icon": "scrolling"
                },
                {
                    "id": "scrolling-tabs",
                    "text": "Tabs",
                    "icon": "tabs"
                }
            ],
            "mode": "scrolling"
        },
        {
            "text": "Monocle",
            "icon": "window",
            "module": "placement",
            "drill": true,
            "children": [
                {
                    "id": "monocle-general",
                    "text": "General",
                    "icon": "tune"
                }
            ],
            "mode": "monocle"
        },
        {
            "id": "rules",
            "text": "Rules",
            "icon": "filter",
            "module": "placement"
        },
        {
            "id": "priority",
            "mode": ["snapping", "tiling", "scrolling"],
            "text": "Priority",
            "icon": "tune",
            "module": "placement"
        },
        {
            "id": "profiles",
            "text": "Profiles",
            "icon": "user",
            "module": "placement"
        },
        {
            "heading": true,
            "text": "Appearance"
        },
        {
            "id": "wallpaper",
            "text": "Wallpaper",
            "icon": "image",
            "module": "lambent"
        },
        {
            "id": "style",
            "text": "Style",
            "icon": "palette",
            "module": "lambent",
            "tabs": ["Look", "Presets"]
        },
        {
            "id": "fonts",
            "text": "Fonts and icons",
            "icon": "text",
            "module": "placement"
        },
        {
            "id": "windows",
            "text": "Windows",
            "icon": "window",
            "module": "placement",
            "tabs": ["Borders and gaps", "Title bars", "Effects",
                {
                    "text": "Privacy",
                    "module": "phosphor"
                },
                {
                    "text": "Groups",
                    "module": "phosphor"
                }
            ]
        },
        {
            "id": "surfaces",
            "text": "Surfaces",
            "icon": "image",
            "module": "placement",
            "tabs": ["Windows", "On-screen displays", "Popups", "Shell", "Pointer"]
        },
        {
            "id": "overlays",
            "text": "Overlays",
            "icon": "drop",
            "module": "placement",
            "tabs": [
                {
                    "text": "Look",
                    "mode": ["snapping", "scrolling"]
                },
                {
                    "text": "Layouts",
                    "mode": "snapping"
                },
                "On-screen displays"]
        },
        {
            "text": "Animations",
            "icon": "play",
            "module": "placement",
            "drill": true,
            "children": [
                {
                    "id": "animations-general",
                    "text": "General",
                    "icon": "tune"
                },
                {
                    "id": "animations-transitions",
                    "text": "Transitions",
                    "icon": "play",
                    "tabs": ["Windows", "On-screen displays", "Overlays", "Workspaces", "Shell"]
                },
                {
                    "id": "animations-motion",
                    "text": "Motion",
                    "icon": "sync",
                    "tabs": ["Windows", "Dragging",
                        {
                            "text": "Scrolling",
                            "mode": "scrolling"
                        },
                        "Side panels", "Controls",
                        {
                            "text": "Mullion",
                            "module": "mullion"
                        }
                    ]
                }
            ]
        },
        {
            "id": "shaders",
            "text": "Shaders",
            "icon": "tune",
            "module": "placement"
        },
        {
            "id": "library",
            "text": "Library",
            "icon": "layers",
            "module": "placement",
            "tabs": ["Effects", "Decorations", "Overlays", "Curves", "Sets"]
        },
        {
            "heading": true,
            "text": "Desktop"
        },
        {
            "id": "bar",
            "text": "Bar",
            "icon": "bar",
            "module": "lambent",
            "tabs": ["Bar", "Tray and status", "System usage", "Media"]
        },
        {
            "id": "dock",
            "text": "Dock and apps",
            "icon": "more",
            "module": "lambent"
        },
        {
            "id": "notifications",
            "text": "Notifications",
            "icon": "bell",
            "module": "lambent",
            "tabs": ["Notifications", "Bell"]
        },
        {
            "id": "lock-screen",
            "text": "Lock screen",
            "icon": "lock",
            "module": "lambent"
        },
        {
            "id": "night-light",
            "text": "Night light",
            "icon": "moon",
            "module": "lambent"
        },
        {
            "heading": true,
            "text": "Input"
        },
        {
            "id": "shortcuts",
            "text": "Shortcuts",
            "icon": "key",
            "module": "placement",
            "tabs": ["Shortcuts",
                {
                    "text": "Quick slots",
                    "module": "plasmazones"
                },
                {
                    "text": "Quick slots",
                    "module": "phosphor",
                    "mode": ["snapping", "tiling", "scrolling"]
                }
            ]
        },
        {
            "id": "keyboard",
            "text": "Keyboard",
            "icon": "keyboard",
            "module": "phosphor"
        },
        {
            "id": "pointer",
            "text": "Pointer",
            "icon": "mouse",
            "module": "phosphor",
            "tabs": ["Devices", "Tablet and touch", "Look"]
        },
        {
            "id": "gestures",
            "text": "Gestures",
            "icon": "swap",
            "module": "placement",
            "tabs": ["Touchpad",
                {
                    "text": "Screen edges",
                    "module": "phosphor"
                }
            ]
        },
        {
            "heading": true,
            "text": "Apps"
        },
        {
            "text": "Terminal",
            "icon": "terminal",
            "module": "afterglow",
            "drill": true,
            "children": [
                {
                    "id": "terminal-font",
                    "text": "Font",
                    "icon": "text"
                },
                {
                    "id": "terminal-colors",
                    "text": "Colors",
                    "icon": "drop"
                },
                {
                    "id": "terminal-window",
                    "text": "Window",
                    "icon": "window"
                },
                {
                    "id": "terminal-behavior",
                    "text": "Behavior",
                    "icon": "tune"
                },
                {
                    "id": "terminal-mouse",
                    "text": "Mouse and links",
                    "icon": "mouse"
                },
                {
                    "id": "terminal-permissions",
                    "text": "Permissions",
                    "icon": "shield"
                },
                {
                    "id": "terminal-privacy",
                    "text": "Privacy",
                    "icon": "eyeOff"
                },
                {
                    "id": "terminal-effects",
                    "text": "Effects",
                    "icon": "play"
                },
                {
                    "id": "terminal-sessions",
                    "text": "Sessions",
                    "icon": "layers"
                },
                {
                    "id": "terminal-quick",
                    "text": "Quick terminal",
                    "icon": "terminal"
                }
            ]
        },
        {
            "id": "editor",
            "text": "Mullion",
            "icon": "edit",
            "module": "mullion"
        },
        {
            "heading": true,
            "text": "System"
        },
        {
            "id": "accessibility",
            "text": "Accessibility",
            "icon": "eye",
            "module": "phosphor"
        },
        {
            "id": "session-power",
            "text": "Session and power",
            "icon": "power",
            "module": "phosphor",
            "tabs": ["Idle and lock", "Battery", "Startup", "Environment"]
        },
        {
            "id": "compatibility",
            "text": "Compatibility",
            "icon": "gpu",
            "module": "placement",
            "tabs": [
                {
                    "text": "X11 and graphics",
                    "module": "phosphor"
                },
                {
                    "text": "Graphics",
                    "module": "plasmazones"
                },
                {
                    "text": "Plugins",
                    "module": "phosphor"
                },
                "Configuration"]
        },
        {
            "id": "about",
            "text": "About",
            "icon": "info"
        }
    ]

    // The pages that have a picture or a list of their own, by page or by page and tab.
    readonly property var files: ({
            "screens/Overview": "PzScreensPage.qml",
            "screens/Virtual screens": "PzVirtualScreensPage.qml",
            "screens/Size and position": "FcScreensArrangePage.qml",
            "workspaces/Named workspaces": "PzWorkspacesPage.qml",
            "snapping-layouts": "PzGalleryPage.qml",
            "tiling-general": "PzTilingPage.qml",
            "tiling-algorithms": "PzGalleryPage.qml",
            "scrolling-templates": "PzGalleryPage.qml",
            "rules": "PzRulesPage.qml",
            "priority": "PzPriorityPage.qml",
            "profiles": "PzProfilesPage.qml",
            "wallpaper": "FcWallpaperPage.qml",
            "style": "FcStylePage.qml",
            "windows/Title bars": "FcTitleBarsPage.qml",
            "surfaces": "PzSurfacesPage.qml",
            "overlays/Look": "PzOverlaysPage.qml",
            "overlays/Layouts": "PzOverlaysPage.qml",
            "animations-transitions": "PzCardListPage.qml",
            "animations-motion": "PzCardListPage.qml",
            "library": "PzLibraryPage.qml",
            "bar/Bar": "FcBarPage.qml",
            "dock": "FcDockPage.qml",
            "shortcuts/Shortcuts": "PzShortcutsPage.qml",
            "gestures/Screen edges": "FcGesturesPage.qml",
            "terminal-privacy": "FcPrivacyPage.qml",
            "about": "PzAboutPage.qml"
        })

    function _has(entry: var, modules: var, modes: var): bool {
        return (entry.module === undefined || modules.includes(entry.module)) && (entry.mode === undefined || [].concat(entry.mode).some(mode => modes.includes(mode)));
    }

    // The names of the pages that a link can open.
    readonly property var targets: _pages(tree).map(entry => entry.text)

    function _pages(list: var): var {
        return list.reduce((out, entry) => out.concat(entry.id !== undefined ? entry : [], _pages(entry.children ?? [])), []);
    }

    // The page with this name in the sidebar.
    function idOf(name: string): string {
        return _pages(tree).find(entry => entry.text === name)?.id ?? "";
    }

    // The entries that a desktop has. The tabs of an entry are their names. A heading with no entry goes away.
    function entries(modules: var, modes: var): var {
        const only = list => list.filter(entry => _has(entry, modules, modes)).map(entry => {
                const more = {};
                if (entry.children !== undefined)
                    more.children = only(entry.children);
                if (entry.tabs !== undefined)
                    more.tabs = entry.tabs.filter(tab => typeof tab === "string" || _has(tab, modules, modes)).map(tab => tab.text ?? tab);
                return Object.assign({}, entry, more);
            });
        return only(tree).filter((entry, index, list) => entry.heading !== true || index + 1 < list.length && list[index + 1].heading !== true);
    }
}
