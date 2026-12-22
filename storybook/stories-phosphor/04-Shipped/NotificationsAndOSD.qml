// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.OSD
import Phosphor.Notifications

// Shipped OSD cards from Phosphor.OSD and notifications, toasts and rules from Phosphor.Notifications.
Story {
    id: story

    property string polarityOverride: ""
    property real sampleVolume: 72
    property real sampleBrightness: 85
    property string lastAction: "Adjust an OSD card or review notifications"

    function toolbarValues(): var {
        const scheme = polarityOverride !== "" ? polarityOverride : Session.globals.scheme;
        const light = scheme === "light" || (scheme === "system" && Qt.styleHints.colorScheme === Qt.ColorScheme.Light);
        const material = light ? "light" : (Session.globals.material === "solid" ? "solid" : "glass");
        const radius = Math.max(4, Math.min(24, Math.round(Session.globals.corners)));
        return {
            "material": material,
            "density": Session.globals.density === "compact" ? "compact" : "comfortable",
            "radius": radius,
            "glow": Session.globals.glow === true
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

    ThemeSync {}

    readonly property var sampleNotifications: [
        {
            "id": 101,
            "appName": "Build Watcher",
            "summary": "Release artifacts ready",
            "body": "All four presets finished with zero warnings.",
            "appIcon": "checkmark",
            "urgency": 1,
            "unread": true,
            "colorIndex": 0,
            "actions": [
                {
                    "key": "open",
                    "label": "Open folder"
                }
            ]
        },
        {
            "id": 102,
            "appName": "Security Monitor",
            "summary": "Authentication key expires soon",
            "body": "Rotate the workspace signing key within 24 hours.",
            "appIcon": "dialog-warning",
            "urgency": 2,
            "unread": true,
            "colorIndex": 3,
            "actions": [
                {
                    "key": "rotate",
                    "label": "Review key"
                }
            ]
        },
        {
            "id": 103,
            "appName": "Mail",
            "summary": "Weekly design review notes",
            "body": "Updated token tables and screenshot checklist attached.",
            "appIcon": "mail-unread",
            "urgency": 1,
            "unread": false,
            "colorIndex": 1,
            "actions": []
        }
    ]

    QtObject {
        id: mockNotificationBackend

        property bool serverActive: true
        property bool doNotDisturb: false
        property bool canUndo: false
        property int count: 3
        property int unreadCount: 2

        signal entriesChanged

        function presentation(unreadOnly: bool, byApp: bool, expandedGroups: var): var {
            void byApp;
            void expandedGroups;
            const list = story.sampleNotifications.filter(n => !unreadOnly || n.unread);
            const rows = [
                {
                    "key": "section-recent",
                    "kind": "section",
                    "payload": {
                        "label": "RECENT",
                        "count": list.length
                    }
                }
            ];
            for (let i = 0; i < list.length; ++i) {
                rows.push({
                    "key": "notif-" + list[i].id,
                    "kind": "notification",
                    "payload": list[i]
                });
            }
            return rows;
        }

        function dismiss(id: int): void {
            story.lastAction = "Dismissed notification " + id;
        }

        function markAllRead(): void {
            unreadCount = 0;
            story.lastAction = "Marked all notifications as read";
            entriesChanged();
        }

        function clear(): void {
            canUndo = true;
            story.lastAction = "Cleared notifications";
        }

        function clearGroup(appName: string): void {
            story.lastAction = "Cleared group " + appName;
        }

        function undoClear(): void {
            canUndo = false;
            story.lastAction = "Restored cleared notifications";
        }

        function setExpiryPaused(id: int, paused: bool): void {
            void id;
            void paused;
        }

        function markRead(id: int): void {
            story.lastAction = "Marked notification " + id + " as read";
        }

        function activate(id: int, key: string, window: var): void {
            void window;
            story.lastAction = "Activated " + key + " on notification " + id;
        }
    }

    Variant {
        name: "ThemeSync controls and live status readout"
        surface: true

        Row {
            spacing: Tokens.spacing_m

            ShellButton {
                iconName: Appearance.light ? "weather-clear" : "weather-clear-night"
                text: Appearance.light ? "Light" : "Dark"
                onClicked: {
                    story.polarityOverride = Appearance.light ? "dark" : "light";
                    story.syncFromToolbar();
                }
            }

            ShellButton {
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
            }
        }
    }

    Variant {
        name: "Phosphor.OSD: VolumeOSD, BrightnessOSD, MicOSD, CapsLockOSD and OSDCard"
        surface: true

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                ShellButton {
                    text: "Volume 25%"
                    highlighted: story.sampleVolume === 25
                    onClicked: story.sampleVolume = 25
                }

                ShellButton {
                    text: "Volume 72%"
                    highlighted: story.sampleVolume === 72
                    onClicked: story.sampleVolume = 72
                }

                ShellButton {
                    text: "Volume 100%"
                    highlighted: story.sampleVolume === 100
                    onClicked: story.sampleVolume = 100
                }
            }

            Row {
                spacing: Tokens.spacing_xl

                Grid {
                    columns: 2
                    rowSpacing: Tokens.spacing_l
                    columnSpacing: Tokens.spacing_l

                    VolumeOSD {
                        value: story.sampleVolume
                    }

                    VolumeOSD {
                        value: 0
                    }

                    MicOSD {
                        active: false
                    }

                    MicOSD {
                        active: true
                    }

                    CapsLockOSD {
                        active: true
                    }

                    OSDCard {
                        label: "Keyboard backlight"
                        progress: 0.6
                        showProgress: true
                    }
                }

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 124
                    height: brightnessOsd.implicitHeight

                    BrightnessOSD {
                        id: brightnessOsd

                        anchors.right: parent.right
                        value: story.sampleBrightness
                    }
                }
            }
        }
    }

    Variant {
        name: "NotificationCard and Toast: unread, urgent, hidden preview and arrival banner"

        Flow {
            width: 840
            spacing: Tokens.spacing_l

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[0]
                backend: mockNotificationBackend
                showApp: true
                onDismissRequested: story.lastAction = "Dismissed unread card"
            }

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[1]
                backend: mockNotificationBackend
                showApp: true
                expanded: true
                onDismissRequested: story.lastAction = "Dismissed urgent card"
            }

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[2]
                backend: mockNotificationBackend
                showApp: true
                previews: false
                onDismissRequested: story.lastAction = "Dismissed hidden-preview card"
            }

            Toast {
                width: 396
                notification: story.sampleNotifications[0]
                backend: mockNotificationBackend
                timeout: 0
                onDismissed: story.lastAction = "Dismissed arrival toast"
                onOpenCenterRequested: story.lastAction = "Opened notification center from toast"
            }
        }
    }

    Variant {
        name: "NotificationCenter and NotificationRulesPanel"

        Row {
            spacing: Tokens.spacing_xl

            NotificationCenter {
                width: 444
                height: 480
                backend: mockNotificationBackend
                onCloseRequested: story.lastAction = "NotificationCenter close requested"
            }

            ShellSurface {
                width: 420
                height: 480
                accented: true

                NotificationRulesPanel {
                    anchors.fill: parent
                    canGoBack: false
                    rules: [
                        {
                            "appId": "build-watcher",
                            "appName": "Build Watcher",
                            "suppress": false,
                            "timeout": 4000
                        },
                        {
                            "appId": "chat-client",
                            "appName": "Team Chat",
                            "suppress": true,
                            "timeout": 0
                        }
                    ]
                    recentApps: [
                        {
                            "appId": "mail",
                            "appName": "Mail"
                        },
                        {
                            "appId": "calendar",
                            "appName": "Calendar"
                        }
                    ]
                    onRuleChanged: (appId, suppress, timeout) => {
                        story.lastAction = "Updated rule for " + appId + " (suppress=" + suppress + ", timeout=" + timeout + ")";
                    }
                    onRuleRemoved: appId => story.lastAction = "Removed rule for " + appId
                    onRuleAdded: appId => story.lastAction = "Added rule for " + appId
                }
            }
        }
    }
}
