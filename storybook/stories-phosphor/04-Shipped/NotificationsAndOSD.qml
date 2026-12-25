// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design as Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell as Shell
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
            "kind": "micLevel",
            "value": 64
        },
        {
            "kind": "micLevel",
            "value": 0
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
        },
        {
            "kind": "text",
            "icon": "camera",
            "text": "Screenshot saved"
        },
        {
            "kind": "text",
            "icon": "screen",
            "text": "The second monitor shows the same picture"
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

    function minutesAgo(minutes: int): date {
        return new Date(Date.now() - (minutes + 0.5) * 60000);
    }

    readonly property var sampleNotifications: [
        {
            "id": 101,
            "timestamp": story.minutesAgo(2),
            "appName": "Build Watcher",
            "summary": "Release artifacts ready",
            "body": "All four presets finished with zero warnings.",
            "appIcon": "checkmark",
            "urgency": 1,
            "actions": [
                {
                    "key": "open",
                    "label": "Open folder"
                }
            ]
        },
        {
            "id": 102,
            "timestamp": story.minutesAgo(18),
            "appName": "Security Monitor",
            "summary": "Authentication key expires soon",
            "body": "Rotate the workspace signing key within 24 hours.",
            "appIcon": "dialog-warning",
            "urgency": 2,
            "actions": [
                {
                    "key": "rotate",
                    "label": "Review key"
                }
            ]
        },
        {
            "id": 103,
            "timestamp": story.minutesAgo(60),
            "appName": "Mail",
            "summary": "Weekly design review notes",
            "body": "Updated token tables and screenshot checklist attached.",
            "appIcon": "mail-unread",
            "urgency": 1,
            "actions": []
        },
        {
            "id": 104,
            "timestamp": story.minutesAgo(300),
            "appName": "Build Watcher",
            "summary": "Nightly build started",
            "body": "Six presets are in the queue.",
            "appIcon": "checkmark",
            "urgency": 1,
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
            void unreadOnly;
            const list = story.sampleNotifications;
            const rows = [];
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
        name: "OsdDrawerPanel: levels, states, power profile, track and message"
        surface: true

        Column {
            spacing: Tokens.spacing_m

            Row {
                spacing: Tokens.spacing_s

                Repeater {
                    model: [0, 25, 72, 100]

                    delegate: Design.PushButton {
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

                    delegate: Shell.PanelFrame {
                        id: display

                        required property var modelData

                        OsdDrawerPanel {
                            kind: display.modelData.kind
                            value: display.modelData.value ?? story.sampleVolume
                            active: display.modelData.active ?? false
                            profile: display.modelData.profile ?? ""
                            text: display.modelData.text ?? ""
                            subtext: display.modelData.subtext ?? ""
                            icon: display.modelData.icon ?? ""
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

                delegate: Shell.PanelFrame {
                    id: arrival

                    required property var modelData

                    ToastDrawerCard {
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
        name: "NotificationCard: closed, urgent and hidden preview"

        Flow {
            width: 840
            spacing: Tokens.spacing_l

            NotificationCard {
                width: 396
                notification: story.sampleNotifications[0]
                backend: mockNotificationBackend
                onDismissRequested: story.lastAction = "Dismissed card"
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

            // The shell sets inDrawer: the shell body is the ground of the panel.
            Shell.PanelFrame {
                NotificationCenter {
                    width: implicitWidth
                    height: implicitHeight
                    inDrawer: true
                    backend: mockNotificationBackend
                    rulesModel: NotificationRulesModel {}
                    onCloseRequested: story.lastAction = "NotificationCenter close requested"
                }
            }

            Shell.PanelFrame {
                NotificationRulesPanel {
                    width: 344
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
