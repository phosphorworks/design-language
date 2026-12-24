// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "Three notifications"

        PanelFrame {
            InboxPanel {}
        }
    }

    Variant {
        name: "No notifications"

        PanelFrame {
            InboxPanel {
                items: []
            }
        }
    }

    Variant {
        name: "No notifications, do not disturb"

        PanelFrame {
            InboxPanel {
                items: []
                quiet: true
                onQuietTurnedOff: quiet = false
            }
        }
    }

    Variant {
        name: "A stack opens: each card of one sender"

        PanelFrame {
            InboxPanel {
                openStack: 0
            }
        }
    }

    Variant {
        name: "An answer from the card"

        PanelFrame {
            InboxPanel {
                answering: 0
            }
        }
    }

    Variant {
        name: "The text is hidden: the sender and the number of cards"

        PanelFrame {
            InboxPanel {
                hidden: true
            }
        }
    }

    Variant {
        name: "After Clear: one button brings the cards back"

        PanelFrame {
            InboxPanel {
                cleared: true
            }
        }
    }

    Variant {
        name: "A different app shows the notifications"

        PanelFrame {
            InboxPanel {
                other: true
            }
        }
    }
}
