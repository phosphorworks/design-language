// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Files

// A panel shows a folder of this computer, of a server or of an archive in the same way. The icon
// at the start of the path is the place.
Story {
    Variant {
        name: "The places open from the icon of the place. A server that is not connected is dim."

        FilesWindow {
            overlay: "places"
        }
    }

    Variant {
        name: "A server in the right panel"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "placeIcon": "network",
                    "path": ["nas", "share", "phosphor"],
                    "tabs": ["nas"],
                    "free": "1.2 TB",
                    "freeLevel": 0.38,
                    "cursor": 3
                })
        }
    }

    Variant {
        name: "An archive is a folder. The path continues into it."

        FilesWindow {
            leftSide: ({
                    "placeIcon": "package",
                    "entries": FilesSamples.archive,
                    "path": ["Projects", "release-3.5.tar.zst"],
                    "tabs": ["release-3.5.tar.zst", "Downloads"],
                    "freeLevel": -1,
                    "cursor": 1
                })
        }
    }

    Variant {
        name: "A folder of a server loads"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "placeIcon": "network",
                    "path": ["nas", "share"],
                    "tabs": ["nas"],
                    "freeLevel": -1,
                    "view": "busy"
                })
        }
    }

    Variant {
        name: "A server that does not answer: what is true, and the one action"

        FilesWindow {
            side: "right"
            rightSide: ({
                    "placeIcon": "network",
                    "path": ["build-server"],
                    "tabs": ["build-server"],
                    "freeLevel": -1,
                    "view": "error",
                    "errorText": "build-server does not answer"
                })
        }
    }

    Variant {
        name: "Connect to a server"

        FilesWindow {
            overlay: "connect"
        }
    }
}
