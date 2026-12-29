// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The settings of Afterglow, the terminal. The pages are the same on each desktop.
Story {
    Variant {
        name: "Font"

        FacetSettings {
            page: "terminal-font"
            whole: true
        }
    }

    Variant {
        name: "Colors: a new terminal has the colors of the desktop"

        FacetSettings {
            page: "terminal-colors"
            whole: true
        }
    }

    Variant {
        name: "Window"

        FacetSettings {
            page: "terminal-window"
            whole: true
        }
    }

    Variant {
        name: "Behavior"

        FacetSettings {
            page: "terminal-behavior"
            whole: true
        }
    }

    Variant {
        name: "Mouse and links"

        FacetSettings {
            page: "terminal-mouse"
            whole: true
        }
    }

    Variant {
        name: "Permissions"

        FacetSettings {
            page: "terminal-permissions"
            whole: true
        }
    }

    Variant {
        name: "Privacy"

        FacetSettings {
            page: "terminal-privacy"
            whole: true
        }
    }

    Variant {
        name: "Effects"

        FacetSettings {
            page: "terminal-effects"
            whole: true
        }
    }

    Variant {
        name: "Sessions"

        FacetSettings {
            page: "terminal-sessions"
            whole: true
        }
    }

    Variant {
        name: "Quick terminal"

        FacetSettings {
            page: "terminal-quick"
            whole: true
        }
    }

    Variant {
        name: "Values that are not the default, and a change to apply"

        FacetSettings {
            page: "terminal-font"
            variant: "changed"
            dirty: true
            whole: true
        }
    }

    Variant {
        name: "Colors: values that are not the default"

        FacetSettings {
            page: "terminal-colors"
            variant: "changed"
            whole: true
        }
    }

    Variant {
        name: "Window: values that are not the default"

        FacetSettings {
            page: "terminal-window"
            variant: "changed"
            whole: true
        }
    }

    Variant {
        name: "Effects: values that are not the default"

        FacetSettings {
            page: "terminal-effects"
            variant: "changed"
            whole: true
        }
    }
}
