// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The General tab of Tiling, with a picture that shows the result of its rows.
Story {
    Variant {
        name: "The picture shows the result of the rows below it"

        FacetSettings {
            page: "tiling-general"
            whole: true
        }
    }

    Variant {
        name: "A value that is not the default"

        FacetSettings {
            page: "tiling-general"
            variant: "changed"
            dirty: true
            whole: true
        }
    }

    Variant {
        name: "The values of one screen"

        FacetSettings {
            page: "tiling-general"
            variant: "screen"
            whole: true
        }
    }

    Variant {
        name: "The parameters that the script of an algorithm gives"

        FacetSettings {
            page: "tiling-general"
            variant: "parameters"
            whole: true
        }
    }
}
