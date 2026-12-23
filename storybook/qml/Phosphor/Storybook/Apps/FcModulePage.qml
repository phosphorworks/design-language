// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The pages that the modules of Lambent, Afterglow and Phosphor add to Facet. They show where the
// settings of each app go in the window. PhosphorPages has the rows of the pages that Phosphor has. The rows here
// are examples: Lambent and Afterglow have no settings module yet, and Phosphor does not have the tabs in this list.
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

    content: PhosphorPages.pages[page + "/" + tab] ?? PhosphorPages.pages[page] ?? modulePages[page + "/" + tab] ?? modulePages[page] ?? []
}
