// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Greeter

// Each state of Lanthorn, the greeter of the suite, in the layout "centered" with the built-in wallpaper. The colors are
// the colors of the scheme, so the toolbar shows the light mode and the dark mode.
Story {
    id: story

    component Screen: GreeterScreen {
        width: 800
        height: 540
        greeter.animated: !Session.capture
    }

    Variant {
        name: "One account"

        Screen {}
    }

    Variant {
        name: "Three accounts. The current account is large and has the accent color."

        Screen {
            greeter.users: GreeterSamples.users
            greeter.current: 1
        }
    }

    Variant {
        name: "Forty accounts. The row shows four, and the button opens the full list."

        Screen {
            greeter.users: GreeterSamples.many(40)
            greeter.current: 2
        }
    }

    Variant {
        name: "The full list, with a search and \"Other account\""

        Screen {
            greeter.users: GreeterSamples.many(40)
            greeter.current: 2
            greeter.page: "all"
        }
    }

    Variant {
        name: "A typed user name, for a computer that hides its accounts"

        Screen {
            greeter.users: []
            greeter.entry: "name"
            greeter.typedName: "maya"
        }
    }

    Variant {
        name: "A password, with Caps Lock"

        Screen {
            greeter.draft: "correct horse"
            greeter.capsLock: true
        }
    }

    Variant {
        name: "PAM checks the answer"

        Screen {
            greeter.draft: "correct horse"
            greeter.phase: "checking"
        }
    }

    Variant {
        name: "A second prompt of PAM: a code, after the password"

        Screen {
            greeter.users: GreeterSamples.users
            greeter.current: 1
            greeter.done: ["Password"]
            greeter.prompt: ({
                    "kind": "visible",
                    "text": "Verification code"
                })
            greeter.message: "Enter the code from the authenticator app."
            greeter.draft: "4821"
        }
    }

    Variant {
        name: "A wrong password. PAM gives the attempts that stay, and a chip shows them."

        Screen {
            greeter.phase: "error"
            greeter.attemptsLeft: 2
        }
    }

    Variant {
        name: "A wrong password, when PAM gives no number"

        Screen {
            greeter.phase: "error"
        }
    }

    Variant {
        name: "A locked account, with the time that stays. The other accounts stay in use."

        Screen {
            greeter.users: GreeterSamples.users
            greeter.current: 2
            greeter.phase: "locked"
            greeter.lockedFor: 600
        }
    }

    Variant {
        name: "The sessions. An X11 session shows its kind."

        Screen {
            greeter.panel: "session"
        }
    }

    Variant {
        name: "The keyboard layouts"

        Screen {
            greeter.panel: "keyboard"
            greeter.keyboard: 1
        }
    }

    Variant {
        name: "The accessibility settings"

        Screen {
            greeter.panel: "access"
            greeter.highContrast: true
        }
    }

    Variant {
        name: "Large text"

        Screen {
            greeter.largeText: true
        }
    }

    Variant {
        name: "The power actions"

        Screen {
            greeter.panel: "power"
        }
    }

    Variant {
        name: "Shut down waits for its second press"

        Screen {
            greeter.panel: "power"
            greeter.asking: "Shut down"
        }
    }

    Variant {
        name: "A small screen, 480 by 320. The clock is on the bar, and the bar has fewer widgets."

        Screen {
            width: 480
            height: 320
        }
    }

    Variant {
        name: "The password is correct"

        Screen {
            greeter.draft: "correct horse"
            greeter.phase: "open"
        }
    }

    Variant {
        name: "The safe layout. The layout of a mod did not load."

        Screen {
            layout: "tide"
        }
    }
}
