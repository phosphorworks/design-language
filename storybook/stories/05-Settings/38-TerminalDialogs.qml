// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The dialogs of the pages of Afterglow.
Story {
    Variant {
        name: "The patterns of the link hints"

        FacetSettings {
            page: "terminal-mouse"
            dialog: "terminal"
            dialogVariant: "patterns"
        }
    }

    Variant {
        name: "A new pattern"

        FacetSettings {
            page: "terminal-mouse"
            dialog: "terminal"
            dialogVariant: "patterns-new"
        }
    }

    Variant {
        name: "A pattern with a mistake"

        FacetSettings {
            page: "terminal-mouse"
            dialog: "terminal"
            dialogVariant: "patterns-mistake"
        }
    }

    Variant {
        name: "No patterns"

        FacetSettings {
            page: "terminal-mouse"
            dialog: "terminal"
            dialogVariant: "patterns-empty"
        }
    }

    Variant {
        name: "The sources of the packages"

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "sources"
        }
    }

    Variant {
        name: "A new source"

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "sources-new"
        }
    }

    Variant {
        name: "A source with a mistake"

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "sources-mistake"
        }
    }

    Variant {
        name: "No sources"

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "sources-empty"
        }
    }

    Variant {
        name: "The permissions of a package. The switch is on only after \"Allow\"."

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "approve"
        }
    }

    Variant {
        name: "A package with many permissions"

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "approve-many"
        }
    }

    Variant {
        name: "An update asks for one more permission"

        FacetSettings {
            page: "terminal-permissions"
            dialog: "terminal"
            dialogVariant: "approve-update"
        }
    }
}
