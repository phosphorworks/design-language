// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Two files with the same name. The chip is on the file that changed last."

        FileConflict {
            width: 420
            files: [
                {
                    "place": "Desktop",
                    "size": "640 B",
                    "time": "2026-12-10 08:31"
                },
                {
                    "place": "Documents",
                    "size": "702 B",
                    "time": "2026-12-10 09:15",
                    "newer": true
                }
            ]
        }
    }

    Variant {
        name: "A long folder name does not cover the chip"

        FileConflict {
            width: 420
            files: [
                {
                    "place": "Minutes of the design review",
                    "size": "1.2 MB",
                    "time": "2026-11-02 14:05",
                    "newer": true
                },
                {
                    "place": "Minutes of the design review, second draft",
                    "size": "1.1 MB",
                    "time": "2026-10-28 09:40"
                }
            ]
        }
    }
}
