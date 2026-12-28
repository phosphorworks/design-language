// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Limn

// Workspace states in Limn: welcome view with recent workspaces, distraction-free Zen mode,
// read-only viewer notice and narrow-window responsive layout.
Story {
    Variant {
        name: "Empty welcome workspace with quick actions, recent workspaces and shortcut hints"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            mode: "welcome"
            sidebarVisible: false
        }
    }

    Variant {
        name: "Distraction-free Zen focus mode hiding chrome and centering code"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 680
            zenMode: true
        }
    }

    Variant {
        name: "Read-only file state with warning banner, breadcrumb lock chip and status indicator"

        LimnWindow {
            implicitWidth: 1200
            implicitHeight: 640
            sidebarVisible: false
            readOnly: true
            bannerKind: "warning"
            bannerText: "This file is read-only. Unlock permissions to edit."
            bannerAction: "Edit anyway"
        }
    }

    Variant {
        name: "Narrow window responsive layout collapsing the sidebar, minimap and extra status fields"

        LimnWindow {
            implicitWidth: 520
            implicitHeight: 680
            compactWindow: true
        }
    }
}
