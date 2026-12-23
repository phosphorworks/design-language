// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The questions that the settings app asks before it changes or removes something.
Story {
    Variant {
        name: "Restore each default value"

        FacetSettings {
            page: "general"
            dialog: "confirm"
            dialogVariant: "defaults"
        }
    }

    Variant {
        name: "Reset one page"

        FacetSettings {
            page: "snapping-windows"
            dialog: "confirm"
            dialogVariant: "page"
        }
    }

    Variant {
        name: "Reset a feature area, with the pages that are hidden"

        FacetSettings {
            page: "snapping-general"
            dialog: "confirm"
            dialogVariant: "area"
        }
    }

    Variant {
        name: "Discard the changes of one page"

        FacetSettings {
            page: "snapping-general"
            dialog: "confirm"
            dialogVariant: "discard"
        }
    }

    Variant {
        name: "Stop the daemon"

        FacetSettings {
            page: "general"
            dialog: "confirm"
            dialogVariant: "daemon"
        }
    }

    Variant {
        name: "Delete a layout"

        FacetSettings {
            page: "snapping-layouts"
            dialog: "confirm"
            dialogVariant: "layout"
        }
    }

    Variant {
        name: "Use a profile while changes are not saved"

        FacetSettings {
            page: "profiles"
            dialog: "confirm"
            dialogVariant: "profile"
        }
    }

    Variant {
        name: "Delete a profile"

        FacetSettings {
            page: "profiles"
            dialog: "confirm"
            dialogVariant: "delete-profile"
        }
    }

    Variant {
        name: "Replace a set"

        FacetSettings {
            page: "library"
            dialog: "confirm"
            dialogVariant: "set"
        }
    }

    Variant {
        name: "Apply a set"

        FacetSettings {
            page: "library"
            dialog: "confirm"
            dialogVariant: "apply-set"
        }
    }

    Variant {
        name: "Delete a set"

        FacetSettings {
            page: "library"
            dialog: "confirm"
            dialogVariant: "delete-set"
        }
    }

    Variant {
        name: "Close a rule that has changes"

        FacetSettings {
            page: "rules"
            dialog: "confirm"
            dialogVariant: "rule"
        }
    }

    Variant {
        name: "Rules that changed on the disk"

        FacetSettings {
            page: "rules"
            dialog: "confirm"
            dialogVariant: "rules"
        }
    }
}
