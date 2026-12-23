// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "The first step of a new rule"

        FacetSettings {
            page: "rules"
            variant: "wizard"
            whole: true
        }
    }
}
