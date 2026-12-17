// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The pages that the modules of Lambent, Afterglow and Phosphor add to Facet. They show where the
// settings of each app go in the window. The rows follow the settings of each app and the
// compositor settings in phosphorworks/workspace#119.
PzSettingsPage {
    readonly property var modulePages: ({
            "notifications": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Put the messages of one app together",
                            "on": true
                        },
                        {
                            "kind": "segmented",
                            "text": "Text of a message",
                            "options": ["Show", "Hide when locked", "Hide"],
                            "value": "Show"
                        }
                    ]
                }
            ],
            "lock-screen": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Position of the clock",
                            "options": ["Center", "Left", "Bottom"],
                            "value": "Center"
                        },
                        {
                            "kind": "switch",
                            "text": "Show the media controls",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Show the messages",
                            "on": false
                        }
                    ]
                }
            ],
            "night-light": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Night light",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Color temperature",
                            "from": 2500,
                            "to": 6500,
                            "value": 4200,
                            "suffix": "K",
                            "step": 100
                        },
                        {
                            "kind": "segmented",
                            "text": "Time",
                            "options": ["Sunset to sunrise", "Your hours", "Always"],
                            "value": "Sunset to sunrise"
                        }
                    ]
                },
                {
                    "text": "Your hours",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Start",
                            "options": ["20:00", "21:00", "22:00"],
                            "index": 1
                        },
                        {
                            "kind": "combo",
                            "text": "End",
                            "options": ["06:00", "07:00", "08:00"],
                            "index": 1
                        }
                    ]
                }
            ],
            "screens/Color and HDR": [
                {
                    "text": "High dynamic range",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Screen",
                            "options": ["DP-1, 27 inch", "HDMI-A-1, 24 inch", "DP-2, 24 inch"],
                            "index": 0
                        },
                        {
                            "kind": "switch",
                            "text": "HDR output",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "SDR brightness in HDR",
                            "from": 80,
                            "to": 600,
                            "value": 220,
                            "suffix": "nits",
                            "step": 10
                        },
                        {
                            "kind": "segmented",
                            "text": "Bit depth",
                            "options": ["Auto", "8 bit", "10 bit"],
                            "value": "10 bit"
                        }
                    ]
                },
                {
                    "text": "Color profile",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Color accuracy",
                            "options": ["Standard", "Wide gamut", "ICC profile"],
                            "value": "Wide gamut"
                        },
                        {
                            "kind": "field",
                            "text": "ICC profile file",
                            "value": "/usr/share/color/icc/dp1-d65.icc"
                        },
                        {
                            "kind": "button",
                            "text": "Pick a profile file",
                            "action": "Browse"
                        }
                    ]
                }
            ],
            "keyboard": [
                {
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Layout",
                            "options": ["English (US)", "German", "French"],
                            "index": 0
                        },
                        {
                            "kind": "field",
                            "text": "Variant and options",
                            "value": "ctrl:nocaps",
                            "placeholder": "ctrl:nocaps"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Next layout",
                            "keys": "Meta+Space"
                        },
                        {
                            "kind": "switch",
                            "text": "Keep a separate layout for each window",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Num Lock on at start",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Held key",
                    "rows": [
                        {
                            "kind": "slider",
                            "text": "Time before a key repeats",
                            "from": 100,
                            "to": 1000,
                            "value": 350,
                            "suffix": "ms",
                            "step": 25
                        },
                        {
                            "kind": "slider",
                            "text": "Repeats in one second",
                            "from": 10,
                            "to": 100,
                            "value": 35,
                            "step": 5
                        }
                    ]
                }
            ],
            "pointer/Mouse": [
                {
                    "text": "Mouse",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Device",
                            "options": ["All mice", "Logitech G Pro Wireless"],
                            "index": 0
                        },
                        {
                            "kind": "slider",
                            "text": "Speed",
                            "from": -100,
                            "to": 100,
                            "value": 0,
                            "suffix": "%"
                        },
                        {
                            "kind": "segmented",
                            "text": "Acceleration",
                            "options": ["Adaptive", "Flat"],
                            "value": "Flat"
                        },
                        {
                            "kind": "slider",
                            "text": "Scroll speed",
                            "from": 25,
                            "to": 300,
                            "value": 100,
                            "suffix": "%",
                            "step": 25
                        },
                        {
                            "kind": "switch",
                            "text": "Scroll in the direction of the content",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Left hand",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Press both buttons for middle click",
                            "on": false
                        }
                    ]
                }
            ],
            "pointer/Touchpad": [
                {
                    "text": "Touchpad",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Touchpad",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Off while you type",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Off when a mouse connects",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Tap to click",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Tap and drag",
                            "on": true
                        },
                        {
                            "kind": "segmented",
                            "text": "Click method",
                            "options": ["Button areas", "Click fingers"],
                            "value": "Click fingers"
                        },
                        {
                            "kind": "segmented",
                            "text": "Scroll method",
                            "options": ["Two fingers", "Edge"],
                            "value": "Two fingers"
                        },
                        {
                            "kind": "switch",
                            "text": "Scroll in the direction of the content",
                            "on": true
                        }
                    ]
                }
            ],
            "pointer/Tablet and touch": [
                {
                    "text": "Drawing tablet",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Map to screen",
                            "options": ["DP-1, 27 inch", "HDMI-A-1, 24 inch", "All screens"],
                            "index": 0
                        },
                        {
                            "kind": "switch",
                            "text": "Keep aspect ratio",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Left hand",
                            "on": false
                        }
                    ]
                },
                {
                    "text": "Touchscreen",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Map to screen",
                            "options": ["Internal screen", "DP-1, 27 inch"],
                            "index": 0
                        },
                        {
                            "kind": "button",
                            "text": "Calibration",
                            "action": "Calibrate"
                        }
                    ]
                }
            ],
            "pointer/Look and focus": [
                {
                    "text": "Pointer",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Theme",
                            "options": ["Breeze", "Adwaita", "Bibata Modern"],
                            "index": 0
                        },
                        {
                            "kind": "spin",
                            "text": "Size",
                            "from": 16,
                            "to": 64,
                            "value": 24,
                            "suffix": "px"
                        },
                        {
                            "kind": "slider",
                            "text": "Hide when idle",
                            "from": 0,
                            "to": 15,
                            "value": 5,
                            "suffix": "s",
                            "off": true
                        },
                        {
                            "kind": "switch",
                            "text": "Hide the pointer while you type",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Focus",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Focus policy",
                            "options": ["Click", "Follow pointer", "Sloppy"],
                            "value": "Follow pointer"
                        },
                        {
                            "kind": "switch",
                            "text": "Move the pointer to the focused window",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Raise on click",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Middle click pastes selection",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Directional focus",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Accept edge focus handoff from terminal panes",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Wrap directional focus across screens",
                            "on": false
                        },
                        {
                            "kind": "segmented",
                            "text": "Target selection",
                            "options": ["Nearest edge", "Center distance"],
                            "value": "Nearest edge"
                        }
                    ]
                }
            ],
            "shortcuts/Mouse and switches": [
                {
                    "text": "Mouse bindings",
                    "rows": [
                        {
                            "kind": "triggers",
                            "text": "Drag a window with left click",
                            "triggers": [["Meta"]]
                        },
                        {
                            "kind": "triggers",
                            "text": "Resize a window with right click",
                            "triggers": [["Meta"]]
                        },
                        {
                            "kind": "combo",
                            "text": "Wheel on workspace",
                            "options": ["Switch workspace", "Scroll strip", "Off"],
                            "index": 0
                        }
                    ]
                },
                {
                    "text": "Hardware switches",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Laptop lid closes",
                            "options": ["Lock and suspend", "Disable internal screen", "Nothing"],
                            "index": 0
                        },
                        {
                            "kind": "combo",
                            "text": "Laptop lid opens",
                            "options": ["Enable internal screen", "Nothing"],
                            "index": 0
                        },
                        {
                            "kind": "combo",
                            "text": "Tablet mode turns on",
                            "options": ["Show on-screen keyboard", "Nothing"],
                            "index": 0
                        }
                    ]
                }
            ],
            "style/Fonts and icons": [
                {
                    "text": "Fonts",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Interface font",
                            "options": ["Inter", "Noto Sans", "IBM Plex Sans"],
                            "index": 0
                        },
                        {
                            "kind": "spin",
                            "text": "Interface size",
                            "from": 8,
                            "to": 18,
                            "value": 10,
                            "suffix": "pt"
                        },
                        {
                            "kind": "combo",
                            "text": "Fixed-width font",
                            "options": ["JetBrains Mono", "Fira Code", "Iosevka"],
                            "index": 0
                        },
                        {
                            "kind": "spin",
                            "text": "Fixed-width size",
                            "from": 8,
                            "to": 18,
                            "value": 10,
                            "suffix": "pt"
                        },
                        {
                            "kind": "segmented",
                            "text": "Subpixel rendering",
                            "options": ["RGB", "BGR", "Grayscale", "Off"],
                            "value": "RGB"
                        },
                        {
                            "kind": "segmented",
                            "text": "Hinting",
                            "options": ["None", "Slight", "Medium", "Full"],
                            "value": "Slight"
                        }
                    ]
                },
                {
                    "text": "Icons and portal",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Icon theme",
                            "options": ["Breeze Dark", "Papirus Dark", "Adwaita"],
                            "index": 0
                        },
                        {
                            "kind": "segmented",
                            "text": "Portal color scheme",
                            "options": ["Follow dark mode", "Dark", "Light"],
                            "value": "Follow dark mode"
                        }
                    ]
                }
            ],
            "windows/Effects": [
                {
                    "text": "Backdrop blur",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Blur behind translucent windows",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Radius",
                            "from": 0,
                            "to": 64,
                            "value": 14,
                            "suffix": "px"
                        },
                        {
                            "kind": "slider",
                            "text": "Strength",
                            "from": 0,
                            "to": 100,
                            "value": 85,
                            "suffix": "%"
                        },
                        {
                            "kind": "slider",
                            "text": "Noise",
                            "from": 0,
                            "to": 25,
                            "value": 4,
                            "suffix": "%"
                        },
                        {
                            "kind": "slider",
                            "text": "Saturation",
                            "from": 50,
                            "to": 200,
                            "value": 110,
                            "suffix": "%",
                            "step": 5
                        }
                    ]
                },
                {
                    "text": "Placement and drag physics",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "New floating window position",
                            "options": ["Centered", "Minimal overlap", "Under pointer"],
                            "index": 0
                        },
                        {
                            "kind": "switch",
                            "text": "Wobbly windows",
                            "on": false
                        },
                        {
                            "kind": "slider",
                            "text": "Spring stiffness",
                            "from": 2,
                            "to": 40,
                            "value": 15,
                            "suffix": "%"
                        }
                    ]
                }
            ],
            "accessibility": [
                {
                    "text": "Screen zoom",
                    "rows": [
                        {
                            "kind": "slider",
                            "text": "Zoom factor",
                            "from": 100,
                            "to": 800,
                            "value": 100,
                            "suffix": "%",
                            "step": 25
                        },
                        {
                            "kind": "slider",
                            "text": "Zoom step",
                            "from": 5,
                            "to": 100,
                            "value": 25,
                            "suffix": "%",
                            "step": 5
                        },
                        {
                            "kind": "segmented",
                            "text": "Tracking",
                            "options": ["Centered", "Proportional", "Push"],
                            "value": "Centered"
                        },
                        {
                            "kind": "switch",
                            "text": "Follow pointer",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Color and motion",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Reduce motion",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Grayscale",
                            "on": false
                        },
                        {
                            "kind": "switch",
                            "text": "Invert colors",
                            "on": false
                        }
                    ]
                }
            ],
            "session-power/Idle and lock": [
                {
                    "text": "Idle timers",
                    "rows": [
                        {
                            "kind": "slider",
                            "text": "Lock after idle",
                            "from": 0,
                            "to": 30,
                            "value": 5,
                            "suffix": "min",
                            "off": true
                        },
                        {
                            "kind": "slider",
                            "text": "Turn screens off after idle",
                            "from": 0,
                            "to": 60,
                            "value": 10,
                            "suffix": "min",
                            "off": true
                        },
                        {
                            "kind": "switch",
                            "text": "Lock before sleep",
                            "on": true
                        },
                        {
                            "kind": "field",
                            "text": "Lock command",
                            "value": "lambent-lock"
                        }
                    ]
                }
            ],
            "session-power/Startup": [
                {
                    "text": "Run once at start",
                    "rows": [
                        {
                            "kind": "field",
                            "text": "Shell",
                            "value": "lambent"
                        },
                        {
                            "kind": "field",
                            "text": "Clipboard daemon",
                            "value": "wl-paste --watch cliphist store"
                        },
                        {
                            "kind": "switch",
                            "text": "Run XDG autostart entries",
                            "on": true
                        },
                        {
                            "kind": "button",
                            "text": "Startup commands",
                            "action": "Add"
                        }
                    ]
                }
            ],
            "session-power/Environment": [
                {
                    "text": "Session variables",
                    "rows": [
                        {
                            "kind": "field",
                            "text": "QT_QPA_PLATFORM",
                            "value": "wayland"
                        },
                        {
                            "kind": "field",
                            "text": "SDL_VIDEODRIVER",
                            "value": "wayland"
                        },
                        {
                            "kind": "field",
                            "text": "XCURSOR_SIZE",
                            "value": "24"
                        },
                        {
                            "kind": "button",
                            "text": "Environment variables",
                            "action": "Add"
                        }
                    ]
                }
            ],
            "compatibility/XWayland and GPU": [
                {
                    "text": "XWayland",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Rootless XWayland",
                            "on": true
                        },
                        {
                            "kind": "segmented",
                            "text": "Scaling mode",
                            "options": ["App", "Compositor", "Unscaled"],
                            "value": "App"
                        }
                    ]
                },
                {
                    "text": "Graphics and capture",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Primary GPU",
                            "options": ["Auto", "AMD Radeon RX 9070 XT"],
                            "index": 0
                        },
                        {
                            "kind": "switch",
                            "text": "Direct scanout in fullscreen",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Hardware cursor plane",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Variable frame rate when idle",
                            "on": true
                        }
                    ]
                }
            ],
            "compatibility/Plugins": [
                {
                    "text": "Luau compositor plugins",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Luau plugins",
                            "on": true
                        },
                        {
                            "kind": "field",
                            "text": "Plugin search path",
                            "value": "~/.config/phosphor/plugins"
                        },
                        {
                            "kind": "slider",
                            "text": "Execution time limit",
                            "from": 10,
                            "to": 1000,
                            "value": 100,
                            "suffix": "ms",
                            "step": 10
                        },
                        {
                            "kind": "slider",
                            "text": "Memory limit",
                            "from": 4,
                            "to": 128,
                            "value": 16,
                            "suffix": "MiB",
                            "step": 4
                        }
                    ]
                },
                {
                    "text": "Luau API v2 hooks",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Output profile and tag hooks",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Tab group and scratchpad hooks",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Window rule match hook",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Shield lock and password windows from scripts",
                            "on": true
                        }
                    ]
                }
            ],
            "compatibility/Configuration": [
                {
                    "text": "Configuration file",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Reload when the file changes",
                            "on": true
                        },
                        {
                            "kind": "button",
                            "text": "config.json",
                            "action": "Validate"
                        },
                        {
                            "kind": "button",
                            "text": "JSON Schema",
                            "action": "Export"
                        },
                        {
                            "kind": "button",
                            "text": "Settings backup",
                            "action": "Export"
                        },
                        {
                            "kind": "button",
                            "text": "Settings from a file",
                            "action": "Import"
                        }
                    ]
                }
            ],
            "terminal-font": [
                {
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Font",
                            "options": ["JetBrains Mono", "Fira Code", "Iosevka"],
                            "index": 0
                        },
                        {
                            "kind": "slider",
                            "text": "Size",
                            "from": 6,
                            "to": 32,
                            "value": 12,
                            "suffix": "pt"
                        },
                        {
                            "kind": "slider",
                            "text": "Weight",
                            "from": 100,
                            "to": 900,
                            "value": 400,
                            "step": 100
                        },
                        {
                            "kind": "slider",
                            "text": "Height of a line",
                            "from": 80,
                            "to": 160,
                            "value": 100,
                            "suffix": "%"
                        }
                    ]
                },
                {
                    "text": "Drawing",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Smooth edges",
                            "options": ["Gray", "Color", "Off"],
                            "value": "Gray"
                        },
                        {
                            "kind": "segmented",
                            "text": "Hints",
                            "options": ["Full", "Light", "Off"],
                            "value": "Light"
                        },
                        {
                            "kind": "switch",
                            "text": "Ligatures",
                            "on": true
                        }
                    ]
                }
            ],
            "terminal-colors": [
                {
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Theme",
                            "options": ["Phosphor Dark", "Phosphor Light", "The colors of the desktop"],
                            "index": 0
                        },
                        {
                            "kind": "color",
                            "text": "Text",
                            "color": "#d7dce5"
                        },
                        {
                            "kind": "color",
                            "text": "Background",
                            "color": "#14161c"
                        },
                        {
                            "kind": "slider",
                            "text": "Smallest contrast",
                            "from": 1,
                            "to": 7,
                            "value": 1,
                            "decimals": 1,
                            "step": 0.5
                        },
                        {
                            "kind": "slider",
                            "text": "Dim of a pane without the focus",
                            "from": 0,
                            "to": 60,
                            "value": 15,
                            "suffix": "%"
                        }
                    ]
                }
            ],
            "terminal-window": [
                {
                    "rows": [
                        {
                            "kind": "slider",
                            "text": "Opacity of the background",
                            "from": 20,
                            "to": 100,
                            "value": 92,
                            "suffix": "%"
                        },
                        {
                            "kind": "switch",
                            "text": "Blur behind the window",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Space around the text",
                            "from": 0,
                            "to": 32,
                            "value": 8,
                            "suffix": "px"
                        }
                    ]
                },
                {
                    "text": "Layout",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Tab bar",
                            "options": ["Always", "With two tabs", "Never"],
                            "value": "With two tabs"
                        },
                        {
                            "kind": "segmented",
                            "text": "Scroll bar",
                            "options": ["Show", "When you scroll", "Hide"],
                            "value": "When you scroll"
                        },
                        {
                            "kind": "spin",
                            "text": "Columns at the start",
                            "from": 40,
                            "to": 300,
                            "value": 120
                        },
                        {
                            "kind": "spin",
                            "text": "Rows at the start",
                            "from": 10,
                            "to": 100,
                            "value": 32
                        }
                    ]
                }
            ],
            "terminal-behavior": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Shape of the cursor",
                            "options": ["Block", "Bar", "Underline"],
                            "value": "Block"
                        },
                        {
                            "kind": "switch",
                            "text": "The cursor blinks",
                            "on": true
                        },
                        {
                            "kind": "spin",
                            "text": "Lines to keep",
                            "from": 1000,
                            "to": 100000,
                            "value": 10000
                        },
                        {
                            "kind": "segmented",
                            "text": "Bell",
                            "options": ["Sound", "Flash", "Off"],
                            "value": "Flash"
                        }
                    ]
                },
                {
                    "text": "Clipboard and close",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Copy the selection",
                            "on": true
                        },
                        {
                            "kind": "segmented",
                            "text": "An app reads the clipboard",
                            "options": ["Allow", "Ask", "Deny"],
                            "value": "Ask"
                        },
                        {
                            "kind": "switch",
                            "text": "Ask before a tab with a task closes",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Phosphor integration",
                    "module": "phosphor",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Hand off edge pane focus to Phosphor",
                            "on": true
                        }
                    ]
                }
            ],
            "terminal-keys": [
                {
                    "rows": [
                        {
                            "kind": "shortcut",
                            "text": "Leader key",
                            "keys": "Ctrl+A"
                        },
                        {
                            "kind": "slider",
                            "text": "Time for the next key",
                            "from": 200,
                            "to": 3000,
                            "value": 1000,
                            "suffix": "ms",
                            "step": 100
                        }
                    ]
                },
                {
                    "text": "Actions",
                    "rows": [
                        {
                            "kind": "shortcut",
                            "text": "New tab",
                            "keys": "Ctrl+Shift+T"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Split to the right",
                            "keys": "Ctrl+Shift+E"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Find",
                            "keys": "Ctrl+Shift+F"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Command list",
                            "keys": "Ctrl+Shift+P"
                        }
                    ]
                }
            ],
            "terminal-mouse": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Right button",
                            "options": ["Menu", "Paste"],
                            "value": "Menu"
                        },
                        {
                            "kind": "segmented",
                            "text": "Middle button",
                            "options": ["Paste", "No action"],
                            "value": "Paste"
                        },
                        {
                            "kind": "switch",
                            "text": "Hide the pointer while you type",
                            "on": true
                        },
                        {
                            "kind": "slider",
                            "text": "Scroll after the fingers lift",
                            "from": 0,
                            "to": 100,
                            "value": 60,
                            "suffix": "%"
                        }
                    ]
                }
            ],
            "terminal-links": [
                {
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Key that opens a link",
                            "options": ["Ctrl", "Shift", "No key"],
                            "value": "Ctrl"
                        },
                        {
                            "kind": "switch",
                            "text": "Find web addresses",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Find file paths",
                            "on": true
                        }
                    ]
                }
            ],
            "terminal-notifications": [
                {
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Messages from the terminal",
                            "on": true
                        },
                        {
                            "kind": "spin",
                            "text": "Most messages in one minute",
                            "from": 1,
                            "to": 60,
                            "value": 10
                        },
                        {
                            "kind": "button",
                            "text": "Tasks that send a message",
                            "action": "Change"
                        }
                    ]
                }
            ],
            "workspaces/Tags and sessions": [
                {
                    "text": "Workspace layout modes",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Default mode for a new workspace",
                            "options": ["Default", "Scroll", "Autotile", "Floating"],
                            "value": "Scroll"
                        },
                        {
                            "kind": "switch",
                            "text": "Remember layout mode for each workspace",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Allow overview drag and drop between workspaces",
                            "on": true
                        }
                    ]
                },
                {
                    "text": "Multi-tag views",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Filter match rule",
                            "options": ["Any active tag", "All active tags"],
                            "value": "Any active tag"
                        },
                        {
                            "kind": "switch",
                            "text": "Show active tags in the top bar",
                            "on": true
                        },
                        {
                            "kind": "field",
                            "text": "Default tags",
                            "value": "code, review, docs, private"
                        }
                    ]
                },
                {
                    "text": "Project sessions",
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Active project",
                            "options": ["phosphor", "lambent", "afterglow"],
                            "index": 0
                        },
                        {
                            "kind": "switch",
                            "text": "Save layout modes and tags in the session",
                            "on": true
                        },
                        {
                            "kind": "button",
                            "text": "Current project state",
                            "action": "Save snapshot"
                        }
                    ]
                }
            ],
            "workspaces/Scratchpads": [
                {
                    "text": "Dropdown behavior",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Scope precedence",
                            "options": ["Project first", "Workspace first", "Global only"],
                            "value": "Project first"
                        },
                        {
                            "kind": "segmented",
                            "text": "Slide edge",
                            "options": ["Top", "Bottom"],
                            "value": "Top"
                        },
                        {
                            "kind": "slider",
                            "text": "Width of the screen",
                            "from": 30,
                            "to": 100,
                            "value": 72,
                            "suffix": "%"
                        },
                        {
                            "kind": "slider",
                            "text": "Height of the screen",
                            "from": 20,
                            "to": 80,
                            "value": 48,
                            "suffix": "%"
                        },
                        {
                            "kind": "switch",
                            "text": "Hide when focus moves away",
                            "on": false
                        }
                    ]
                },
                {
                    "text": "Named scratchpads",
                    "rows": [
                        {
                            "kind": "shortcut",
                            "text": "Terminal scratchpad (project)",
                            "keys": "Meta+Grave"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Notes scratchpad (workspace)",
                            "keys": "Meta+N"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Music scratchpad (global)",
                            "keys": "Meta+M"
                        }
                    ]
                }
            ],
            "windows/Groups and portals": [
                {
                    "text": "Universal window groups",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Group tab bar",
                            "options": ["When grouped", "Always", "Auto-hide"],
                            "value": "When grouped"
                        },
                        {
                            "kind": "switch",
                            "text": "Switch group tabs with the pointer wheel",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Keep group lock across focus changes",
                            "on": false
                        }
                    ]
                },
                {
                    "text": "Live picture-in-picture corner portals",
                    "rows": [
                        {
                            "kind": "segmented",
                            "text": "Default corner",
                            "options": ["Top left", "Top right", "Bottom left", "Bottom right"],
                            "value": "Bottom right"
                        },
                        {
                            "kind": "slider",
                            "text": "Portal width",
                            "from": 15,
                            "to": 45,
                            "value": 24,
                            "suffix": "%"
                        },
                        {
                            "kind": "switch",
                            "text": "Keep portals visible across workspaces",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Click passes through while holding Meta",
                            "on": true
                        }
                    ]
                }
            ],
            "windows/Privacy": [
                {
                    "text": "Screen capture redaction",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Redact private windows during screen capture",
                            "on": true
                        },
                        {
                            "kind": "segmented",
                            "text": "Redaction appearance",
                            "options": ["Solid mask", "Blur", "Hide window"],
                            "value": "Solid mask"
                        },
                        {
                            "kind": "field",
                            "text": "Blocked app IDs",
                            "value": "org.keepassxc.KeePassXC, signal"
                        },
                        {
                            "kind": "field",
                            "text": "Private tags",
                            "value": "private, secrets"
                        },
                        {
                            "kind": "switch",
                            "text": "Show an indicator when screen capture starts",
                            "on": true
                        }
                    ]
                }
            ],
            "terminal-quick": [
                {
                    "rows": [
                        {
                            "kind": "shortcut",
                            "text": "Show the quick terminal",
                            "keys": "F12"
                        },
                        {
                            "kind": "segmented",
                            "text": "Edge of the screen",
                            "options": ["Top", "Bottom", "Left", "Right"],
                            "value": "Top"
                        },
                        {
                            "kind": "slider",
                            "text": "Height",
                            "from": 20,
                            "to": 100,
                            "value": 45,
                            "suffix": "%"
                        },
                        {
                            "kind": "combo",
                            "text": "Screen",
                            "options": ["The screen of the pointer", "DP-1", "HDMI-A-1"],
                            "index": 0
                        }
                    ]
                }
            ]
        })

    content: modulePages[page + "/" + tab] ?? modulePages[page] ?? []
}
