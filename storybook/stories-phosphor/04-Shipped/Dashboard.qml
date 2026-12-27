// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Dashboard

// Shipped keyboard cheatsheet primitives and the Cheatsheet overlay from Phosphor.Dashboard.
Story {
    id: story

    property string polarityOverride: ""
    property string selectedSidebarScope: "tiling"
    property bool assignedOnly: false
    property var expandedSampleRows: ({
            "family:move_window": true
        })
    property string lastAction: "Switch scopes or select a shortcut"

    function toolbarValues(): var {
        const scheme = polarityOverride !== "" ? polarityOverride : Session.globals.scheme;
        const light = scheme === "light" || (scheme === "system" && Qt.styleHints.colorScheme === Qt.ColorScheme.Light);
        const material = Session.globals.material === "solid" ? "solid" : "glass";
        const radius = Math.max(4, Math.min(24, Math.round(Session.globals.corners)));
        return {
            "colorMode": light ? "light" : "dark",
            "material": material,
            "density": Session.globals.density === "compact" ? "compact" : "comfortable",
            "radius": radius,
            "glow": Session.globals.glow === true,
            "uiFont": Session.globals.uiFont,
            "monoFont": Session.globals.monoFont
        };
    }

    function syncFromToolbar(): void {
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, toolbarValues()));
    }

    function resetToToolbar(): void {
        polarityOverride = "";
        AppearanceStore.setValues(Object.assign({}, AppearanceStore.values, {
            "palette": "spectrum",
            "focusStop": -1,
            "visualizer": "ribbon"
        }, toolbarValues()));
    }

    Component.onCompleted: resetToToolbar()

    Connections {
        target: Session

        function onGlobalsChanged(): void {
            story.syncFromToolbar();
        }
    }

    ThemeSync {
        reducedMotion: Session.capture
    }

    readonly property var sampleCatalog: [
        {
            "id": "focus_zone_left",
            "label": "Focus window left",
            "description": "Move keyboard focus to the window on the left.",
            "mode": "tiling",
            "category": "focus",
            "external": false,
            "triggers": ["Meta+Left", "Meta+H"]
        },
        {
            "id": "focus_zone_right",
            "label": "Focus window right",
            "description": "Move keyboard focus to the window on the right.",
            "mode": "tiling",
            "category": "focus",
            "external": false,
            "triggers": ["Meta+Right", "Meta+L"]
        },
        {
            "id": "focus_master",
            "label": "Focus master window",
            "description": "Jump focus directly to the master slot.",
            "mode": "tiling",
            "category": "focus",
            "external": false,
            "triggers": ["Meta+M"]
        },
        {
            "id": "swap_master",
            "label": "Promote window to master",
            "description": "Swap the active window into the master slot.",
            "mode": "tiling",
            "category": "arrange",
            "external": false,
            "triggers": ["Meta+Return"]
        },
        {
            "id": "increase_master_ratio",
            "label": "Widen master split",
            "description": "Increase the master area ratio by 5 percent.",
            "mode": "tiling",
            "category": "sizing",
            "external": false,
            "triggers": ["Meta+Shift+Right"]
        },
        {
            "id": "toggle_window_float",
            "label": "Toggle floating window",
            "description": "Float or tile the focused window.",
            "mode": "general",
            "category": "general",
            "external": false,
            "triggers": ["Meta+F"]
        },
        {
            "id": "snap_to_zone_1",
            "label": "Snap to zone 1",
            "description": "Place the active window into zone 1.",
            "mode": "snapping",
            "category": "zones",
            "external": false,
            "triggers": ["Meta+1"]
        },
        {
            "id": "scroll_center_column",
            "label": "Center active column",
            "description": "Scroll the strip so the active column sits centered.",
            "mode": "scrolling",
            "category": "view",
            "external": false,
            "triggers": ["Meta+C"]
        }
    ]

    readonly property var sampleShellBindings: ({
            "launcher": ["Meta+Space"],
            "overview": ["Meta+Tab"],
            "lock": ["Meta+Shift+L"]
        })

    readonly property var sampleGroup: ({
            "id": "focus",
            "label": "Focus and arrange",
            "rows": [
                {
                    "id": "focus_master",
                    "label": "Focus master window",
                    "description": "Jump focus directly to the master slot.",
                    "triggers": ["Meta+M"],
                    "bindings": [["Meta", "M"]],
                    "assigned": true,
                    "external": false
                },
                {
                    "id": "swap_master",
                    "label": "Promote window to master",
                    "description": "Swap the active window into the master slot.",
                    "triggers": ["Meta+Return"],
                    "bindings": [["Meta", "Enter"]],
                    "assigned": true,
                    "external": false
                },
                {
                    "id": "rotate_windows_clockwise",
                    "label": "Rotate the windows clockwise",
                    "description": "Move each window to the next slot.",
                    "triggers": [],
                    "bindings": [],
                    "assigned": false,
                    "external": false
                },
                {
                    "id": "family:move_window",
                    "label": "Move a window",
                    "description": "",
                    "family": true,
                    "triggers": [],
                    "bindings": [],
                    "keyParts": [],
                    "assigned": true,
                    "external": false,
                    "children": [
                        {
                            "id": "move_window_left",
                            "label": "Move left",
                            "description": "Swap with the tile on the left.",
                            "triggers": ["Meta+Shift+Left"],
                            "bindings": [["Meta", "Shift", "←"]],
                            "assigned": true,
                            "external": false
                        },
                        {
                            "id": "move_window_right",
                            "label": "Move right",
                            "description": "Swap with the tile on the right.",
                            "triggers": ["Meta+Shift+Right"],
                            "bindings": [["Meta", "Shift", "→"]],
                            "assigned": true,
                            "external": false
                        }
                    ]
                }
            ]
        })

    QtObject {
        id: mockDesktopMap0

        readonly property int mode: 1
        readonly property int currentDesktop: 0
    }

    Variant {
        name: "ThemeSync controls and live status readout"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            Design.PushButton {
                icon.name: Appearance.light ? "sun" : "moon"
                text: Appearance.light ? "Light" : "Dark"
                onClicked: {
                    story.polarityOverride = Appearance.light ? "dark" : "light";
                    story.syncFromToolbar();
                }
            }

            Design.PushButton {
                text: "Reset"
                flat: true
                onClicked: story.resetToToolbar()
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: story.lastAction
                color: Appearance.muted
                font.family: Tokens.font_family_mono
                font.pixelSize: Tokens.font_size_label_s
                font.weight: Design.Metrics.weightBody
            }
        }
    }

    Variant {
        name: "ShortcutKeys, ShortcutSidebar and ShortcutGroup primitives"
        surface: true

        Row {
            spacing: Tokens.spacing_xl

            ShortcutSidebar {
                width: 196
                height: 440
                scope: story.selectedSidebarScope
                currentMode: "tiling"
                assignedOnly: story.assignedOnly
                onAssignedOnlyToggled: only => {
                    story.assignedOnly = only;
                    story.lastAction = only ? "Showing only the assigned shortcuts" : "Showing all shortcuts";
                }
                onChosen: next => {
                    story.selectedSidebarScope = next;
                    story.lastAction = "Selected shortcut scope " + next;
                }
            }

            Column {
                width: 440
                spacing: Tokens.spacing_l

                Row {
                    spacing: Tokens.spacing_l

                    ShortcutKeys {
                        width: 130
                        bindings: [["Meta", "Enter"]]
                    }

                    ShortcutKeys {
                        width: 240
                        bindings: [["Meta", "←"], ["Meta", "H"]]
                    }
                }

                ShortcutGroup {
                    width: parent.width
                    group: story.assignedOnly ? Object.assign({}, story.sampleGroup, {
                        "rows": story.sampleGroup.rows.filter(row => row.assigned)
                    }) : story.sampleGroup
                    expandedRows: story.expandedSampleRows
                    onExpansionToggled: id => {
                        const next = Object.assign({}, story.expandedSampleRows);
                        next[id] = !next[id];
                        story.expandedSampleRows = next;
                    }
                }
            }
        }
    }

    Variant {
        name: "Cheatsheet: full keyboard shortcut reference overlay"

        Rectangle {
            width: 960
            height: 540
            radius: Tokens.radius_l
            color: Appearance.recess
            border.width: 1
            border.color: Appearance.outline
            clip: true

            Cheatsheet {
                anchors.fill: parent
                open: true
                progress: 1
                scope: "tiling"
                map: mockDesktopMap0
                catalog: story.sampleCatalog
                shellBindings: story.sampleShellBindings
                onCloseRequested: story.lastAction = "Cheatsheet close requested"
            }
        }
    }
}
