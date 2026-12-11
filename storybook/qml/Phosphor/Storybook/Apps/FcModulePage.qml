// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The pages that the modules of Lambent, Afterglow and Phosphor add to Facet. They show where the
// settings of each app go in the window. The rows of Lambent and Afterglow are from the settings
// that these apps have. No document lists the settings of Phosphor, so its rows are examples.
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
            "screens/Size and position": [
                {
                    "rows": [
                        {
                            "kind": "combo",
                            "text": "Screen",
                            "options": ["DP-1, 27 inch", "HDMI-A-1, 24 inch"],
                            "index": 0
                        },
                        {
                            "kind": "combo",
                            "text": "Resolution",
                            "options": ["2560 x 1440", "1920 x 1080"],
                            "index": 0
                        },
                        {
                            "kind": "combo",
                            "text": "Refresh rate",
                            "options": ["144 Hz", "120 Hz", "60 Hz"],
                            "index": 0
                        },
                        {
                            "kind": "slider",
                            "text": "Scale",
                            "from": 100,
                            "to": 300,
                            "value": 125,
                            "suffix": "%",
                            "step": 25
                        },
                        {
                            "kind": "segmented",
                            "text": "Rotation",
                            "options": ["0°", "90°", "180°", "270°"],
                            "value": "0°"
                        }
                    ]
                },
                {
                    "text": "Behavior",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Change the refresh rate with the content",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Main screen",
                            "on": true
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
                            "kind": "button",
                            "text": "Other layouts",
                            "action": "Add"
                        },
                        {
                            "kind": "shortcut",
                            "text": "Next layout",
                            "keys": "Meta+Space"
                        }
                    ]
                },
                {
                    "text": "Held key",
                    "rows": [
                        {
                            "kind": "slider",
                            "text": "Time before a key repeats",
                            "from": 150,
                            "to": 1000,
                            "value": 400,
                            "suffix": "ms",
                            "step": 10
                        },
                        {
                            "kind": "slider",
                            "text": "Repeats in one second",
                            "from": 10,
                            "to": 60,
                            "value": 30
                        }
                    ]
                }
            ],
            "pointer": [
                {
                    "text": "Mouse",
                    "rows": [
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
                            "value": "Adaptive"
                        },
                        {
                            "kind": "switch",
                            "text": "Left hand",
                            "on": false
                        }
                    ]
                },
                {
                    "text": "Touchpad",
                    "rows": [
                        {
                            "kind": "switch",
                            "text": "Tap to click",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Scroll in the direction of the content",
                            "on": true
                        },
                        {
                            "kind": "switch",
                            "text": "Off while you type",
                            "on": true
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
