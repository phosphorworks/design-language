// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

// Notification rules editor for each app. Opens as a sub-view of the notification drawer and also
// fits inside a settings page without a back button.
Story {
    Variant {
        name: "Rules for four apps"

        PanelFrame {
            NotificationRulesPanel {}
        }
    }

    Variant {
        name: "Editing a rule: popup duration"

        PanelFrame {
            NotificationRulesPanel {
                editing: "Build runner"
            }
        }
    }

    Variant {
        name: "Editing a silent rule"

        PanelFrame {
            NotificationRulesPanel {
                editing: "Discord"
            }
        }
    }

    Variant {
        name: "Add rule: recent apps"

        PanelFrame {
            NotificationRulesPanel {
                mode: "add"
            }
        }
    }

    Variant {
        name: "Add rule: custom app name"

        PanelFrame {
            NotificationRulesPanel {
                mode: "add"
                addQuery: "org.mozilla.Thunderbird"
            }
        }
    }

    Variant {
        name: "No rules"

        PanelFrame {
            NotificationRulesPanel {
                rules: []
            }
        }
    }

    Variant {
        name: "Long app name, without a back button"

        PanelFrame {
            NotificationRulesPanel {
                canGoBack: false
                rules: [
                    {
                        "app": "org.freedesktop.ContinuousIntegrationRunner",
                        "appId": "org.freedesktop.ContinuousIntegrationRunner",
                        "icon": "terminal",
                        "tone": "blue",
                        "suppress": false,
                        "timeout": 10000
                    },
                    {
                        "app": "Discord",
                        "appId": "discord",
                        "icon": "chat",
                        "tone": "purple",
                        "suppress": true,
                        "timeout": -1
                    }
                ]
            }
        }
    }
}
