// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Theme
import Phosphor.Widgets
import Phosphor.Bar
import Phosphor.Notifications

// Shipped OSD and toast panels of the bar drawer from Phosphor.Bar, and the notification cards, center
// and rules from Phosphor.Notifications.
Story {
    id: story

    property string polarityOverride: ""
    property int sampleVolume: 72
    property string lastAction: "Change the volume or review notifications"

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

    ThemeSync {}

    // The states of story 03-Shell/06-OsdDrawer, in the same sequence. The first display has no
    // value, so it follows the buttons.
    readonly property var sampleDisplays: [
        {
            "kind": "volume"
        },
        {
            "kind": "volume",
            "value": 0
        },
        {
            "kind": "brightness",
            "value": 80
        },
        {
            "kind": "keyboard",
            "value": 50
        },
        {
            "kind": "mic",
            "active": false
        },
        {
            "kind": "mic",
            "active": true
        },
        {
            "kind": "caps",
            "active": true
        },
        {
            "kind": "profile",
            "profile": "performance",
            "text": "Performance"
        },
        {
            "kind": "profile",
            "profile": "power-saver",
            "text": "Power saver"
        },
        {
            "kind": "track",
            "text": "Halcyon",
            "subtext": "Orbital"
        }
    ]

    // The toast states of the same story. The number is the index in sampleNotifications. A toast
    // without a progress stays until the user closes it.
    readonly property var sampleToasts: [
        {
            "notification": 2,
            "progress": 0.68
        },
        {
            "notification": 1
        },
        {
            "notification": 0,
            "progress": 0.42,
            "paused": true
        },
        {
            "notification": 2,
            "progress": 0.8,
            "hidePreview": true
        }
    ]

    readonly property var sampleNotifications: [
        {
            "id": 101,
            "appName": "Build Watcher",
            "summary": "Release artifacts ready",
            "body": "All four presets finished with zero warnings.",
            "appIcon": "checkmark",
            "urgency": 1,
            "unread": true,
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
            "actions": []
        },
        {
            "id": 104,
            "appName": "Build Watcher",
            "summary": "Nightly build started",
            "body": "Six presets are in the queue.",
            "appIcon": "checkmark",
            "urgency": 1,
            "unread": false,
            "actions": []
        }
    ]

    QtObject {
        id: mockNotificationBackend

        property bool serverActive: true
        property bool doNotDisturb: false
        property bool canUndo: false
        property int count: 4
        property int unreadCount: 2

        signal entriesChanged

        function presentation(unreadOnly: bool, byApp: bool, expandedGroups: var): var {
            void byApp;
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
            // The cards of one app are a stack. The first card has the ids, and the others follow
            // it directly while the stack is open.
            const row = (card, group) => ({
                        "key": "notif-" + card.id,
                        "kind": "notification",
                        "payload": Object.assign({}, card, group)
                    });
            for (const name of new Set(list.map(card => card.appName))) {
                const [first, ...others] = list.filter(card => card.appName === name);
                if (others.length === 0) {
                    rows.push(row(first, {}));
                    continue;
                }
                rows.push(row(first, {
                    "groupKey": name,
                    "groupIds": [first, ...others].map(card => card.id)
                }));
                if (expandedGroups.includes(name))
                    rows.push(...others.map(card => row(card, {})));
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

        function clearGroup(ids: var): void {
            story.lastAction = "Cleared a stack of " + ids.length;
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
                font.weight: Design.Metrics.weightBody
            }
        }
    }

    Variant {
        name: "OsdDrawerPanel: levels, states, power profile and track"
        surface: true

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                Repeater {
                    model: [0, 25, 72, 100]

                    delegate: ShellButton {
                        required property int modelData

                        text: "Volume " + modelData + "%"
                        highlighted: story.sampleVolume === modelData
                        onClicked: story.sampleVolume = modelData
                    }
                }
            }

            Flow {
                width: 820
                spacing: Tokens.spacing_m

                Repeater {
                    model: story.sampleDisplays

                    delegate: ShellSurface {
                        id: display

                        required property var modelData

                        width: panel.implicitWidth
                        height: panel.implicitHeight
                        shadowed: false

                        OsdDrawerPanel {
                            id: panel

                            kind: display.modelData.kind
                            value: display.modelData.value ?? story.sampleVolume
                            active: display.modelData.active ?? false
                            profile: display.modelData.profile ?? ""
                            text: display.modelData.text ?? ""
                            subtext: display.modelData.subtext ?? ""
                        }
                    }
                }
            }
        }
    }

    Variant {
        name: "ToastDrawerCard: arrival, urgent, paused under the pointer and hidden preview"
        surface: true

        Flow {
            width: 820
            spacing: Tokens.spacing_m

            Repeater {
                model: story.sampleToasts

                delegate: ShellSurface {
                    id: arrival

                    required property var modelData

                    width: card.implicitWidth
                    height: card.implicitHeight
                    shadowed: false

                    ToastDrawerCard {
                        id: card

                        notification: story.sampleNotifications[arrival.modelData.notification]
                        timeoutProgress: arrival.modelData.progress ?? -1
                        paused: arrival.modelData.paused ?? false
                        hidePreview: arrival.modelData.hidePreview ?? false
                        onOpenInboxRequested: story.lastAction = "Opened notification inbox"
                        onDismissRequested: id => story.lastAction = "Dismissed drawer toast " + id
                        onActionRequested: (id, key) => story.lastAction = "Activated " + key + " on drawer toast " + id
                    }
                }
            }
        }
    }

    Variant {
        name: "NotificationCard: unread, urgent and hidden preview"

        Flow {
            width: 840
            spacing: Tokens.spacing_l

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[0]
                backend: mockNotificationBackend
                onDismissRequested: story.lastAction = "Dismissed unread card"
            }

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[1]
                backend: mockNotificationBackend
                expanded: true
                onDismissRequested: story.lastAction = "Dismissed urgent card"
            }

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[2]
                backend: mockNotificationBackend
                previews: false
                onDismissRequested: story.lastAction = "Dismissed hidden-preview card"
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
