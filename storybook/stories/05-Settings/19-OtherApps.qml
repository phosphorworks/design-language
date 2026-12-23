// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The pages that the other apps of the suite add to Facet. They show where the settings of each
// app go. The pages of Lambent and Afterglow are a plan, because these apps have no module for
// Facet yet. The pages of Phosphor have its real settings.
Story {
    Variant {
        name: "Planned. Lambent: Notifications"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "notifications"
        }
    }

    Variant {
        name: "Planned. Lambent: Lock screen"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "lock-screen"
        }
    }

    Variant {
        name: "Planned. Lambent: Night light"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "night-light"
        }
    }

    Variant {
        name: "Phosphor: Keyboard"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "keyboard"
        }
    }

    Variant {
        name: "Phosphor: Pointer"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "pointer"
        }
    }

    Variant {
        name: "Planned. Afterglow: Font"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-font"
        }
    }

    Variant {
        name: "Planned. Afterglow: Colors"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-colors"
        }
    }

    Variant {
        name: "Planned. Afterglow: Window"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-window"
        }
    }

    Variant {
        name: "Planned. Afterglow: Behavior"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-behavior"
        }
    }

    Variant {
        name: "Planned. Afterglow: Keys"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-keys"
        }
    }

    Variant {
        name: "Planned. Afterglow: Mouse"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-mouse"
        }
    }

    Variant {
        name: "Planned. Afterglow: Links"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-links"
        }
    }

    Variant {
        name: "Planned. Afterglow: Notifications"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-notifications"
        }
    }

    Variant {
        name: "Planned. Afterglow: Quick terminal"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "terminal-quick"
        }
    }
}
