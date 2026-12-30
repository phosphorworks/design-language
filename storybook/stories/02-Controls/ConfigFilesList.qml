// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Existing files, a read-only file and an entry without a path"

        ConfigFilesList {
            width: 560
            files: [
                {
                    "ownerId": "phosphor",
                    "ownerName": "Phosphor",
                    "filePath": "/home/sam/.config/phosphor/config.toml",
                    "canOpen": true
                },
                {
                    "ownerId": "lambent",
                    "ownerName": "Lambent",
                    "filePath": "/home/sam/.config/lambent/bar.toml",
                    "canOpen": true
                },
                {
                    "ownerId": "defaults",
                    "ownerName": "System defaults",
                    "filePath": "/usr/share/phosphor/defaults.toml",
                    "canOpen": false
                },
                {
                    "ownerId": "afterglow",
                    "ownerName": "Afterglow",
                    "filePath": "",
                    "canOpen": false
                }
            ]
        }
    }

    Variant {
        name: "Files with error banners and open actions"

        ConfigFilesList {
            width: 560
            title: "Configuration files"
            files: [
                {
                    "ownerId": "phosphor",
                    "ownerName": "Phosphor",
                    "filePath": "/home/sam/.config/phosphor/config.toml",
                    "hasError": true,
                    "error": "Line 14 in config.toml contains an unknown key. Fix the line. Save the file.",
                    "canOpen": true
                },
                {
                    "ownerId": "plasmazones",
                    "ownerName": "PlasmaZones",
                    "filePath": "/home/sam/.config/plasmazones/layouts.json",
                    "hasError": true,
                    "canOpen": false
                },
                {
                    "ownerId": "facet",
                    "ownerName": "Facet",
                    "filePath": "/home/sam/.config/facet/settings.json",
                    "canOpen": true
                }
            ]
        }
    }

    Variant {
        name: "No configuration files"

        ConfigFilesList {
            width: 560
            files: []
        }
    }
}
