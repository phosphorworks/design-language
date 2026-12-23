// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

Story {
    Variant {
        name: "The picture shows the result of the controls below it"

        FacetSettings {
            page: "tiling-general"
            whole: true
        }
    }

    Variant {
        name: "A value that is not the default"

        FacetSettings {
            whole: true
            page: "tiling-general"
            variant: "changed"
            dirty: true
        }
    }

    Variant {
        name: "The settings of one monitor"

        FacetSettings {
            page: "tiling-general"
            variant: "monitor"
            whole: true
        }
    }
}
