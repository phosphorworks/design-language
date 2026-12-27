// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell

Story {
    Variant {
        name: "Actions"

        PanelFrame {
            PowerPanel {}
        }
    }

    Variant {
        name: "An action that stops work: the first press lights its row, and the second press does it"

        PanelFrame {
            PowerPanel {
                asking: "Restart"
            }
        }
    }

    Variant {
        name: "An app has unsaved work"

        Grid {
            columns: 2
            spacing: Metrics.gapLoose

            SessionHold {
                action: "Log out"
                holders: [
                    {
                        "name": "Text Editor"
                    }
                ]
            }

            SessionHold {
                action: "Restart"
                holders: [
                    {
                        "name": "Text Editor"
                    }
                ]
            }

            SessionHold {
                action: "Shut down"
                holders: [
                    {
                        "name": "Text Editor"
                    }
                ]
            }
        }
    }

    Variant {
        name: "A program gives a reason, and the title tells what it blocks"

        Grid {
            columns: 2
            spacing: Metrics.gapLoose

            SessionHold {
                action: "Log out"
                holders: [
                    {
                        "name": "Disc Burner",
                        "reason": "Writes a disc"
                    }
                ]
            }

            SessionHold {
                action: "Restart"
                holders: [
                    {
                        "name": "Package Updater",
                        "reason": "Installs updates of the system",
                        "system": true
                    }
                ]
            }

            SessionHold {
                action: "Shut down"
                holders: [
                    {
                        "name": "Package Updater",
                        "reason": "Installs updates of the system",
                        "system": true
                    }
                ]
            }
        }
    }

    Variant {
        name: "Several hold the action: a program of the system comes first"

        Grid {
            columns: 2
            spacing: Metrics.gapLoose

            SessionHold {
                action: "Log out"
                holders: [
                    {
                        "name": "Text Editor"
                    },
                    {
                        "name": "Image Editor"
                    },
                    {
                        "name": "Notes"
                    }
                ]
            }

            SessionHold {
                action: "Restart"
                holders: [
                    {
                        "name": "Package Updater",
                        "reason": "Installs updates of the system",
                        "system": true
                    },
                    {
                        "name": "Text Editor"
                    },
                    {
                        "name": "Notes"
                    }
                ]
            }

            SessionHold {
                action: "Shut down"
                holders: [
                    {
                        "name": "Package Updater",
                        "reason": "Installs updates of the system",
                        "system": true
                    },
                    {
                        "name": "Backup",
                        "system": true
                    },
                    {
                        "name": "Text Editor"
                    }
                ]
            }
        }
    }

    Variant {
        name: "One more holder, and a program of the system that gives no reason"

        Grid {
            columns: 2
            spacing: Metrics.gapLoose

            SessionHold {
                action: "Log out"
                holders: [
                    {
                        "name": "Disc Burner",
                        "reason": "Writes a disc"
                    },
                    {
                        "name": "Text Editor"
                    }
                ]
            }

            SessionHold {
                action: "Restart"
                holders: [
                    {
                        "name": "Package Updater",
                        "reason": "Installs updates of the system",
                        "system": true
                    },
                    {
                        "name": "Backup",
                        "system": true
                    }
                ]
            }

            SessionHold {
                action: "Shut down"
                holders: [
                    {
                        "name": "Backup",
                        "system": true
                    }
                ]
            }
        }
    }

    Variant {
        name: "Without a name, and the longest text"

        Grid {
            columns: 2
            spacing: Metrics.gapLoose

            SessionHold {
                action: "Log out"
                holders: [
                    {}
                ]
            }

            SessionHold {
                action: "Restart"
                holders: [
                    {
                        "system": true
                    }
                ]
            }

            SessionHold {
                action: "Shut down"
                holders: [
                    {
                        "name": "Remote Desktop Connection to the Computer in the Office on the Second Floor",
                        "reason": "Copies 1,204 files from the computer in the office to the folder Documents. A stop now leaves some of the files incomplete, and the next copy then starts again from the first file. It has 12 minutes left",
                        "system": true
                    },
                    {
                        "name": "Backup",
                        "system": true
                    },
                    {
                        "name": "Text Editor"
                    }
                ]
            }
        }
    }

    Variant {
        name: "Volume key"

        PanelFrame {
            OsdPanel {}
        }
    }

    Variant {
        name: "Brightness key"

        PanelFrame {
            OsdPanel {
                icon: "sun"
                value: 0.8
            }
        }
    }

    Variant {
        name: "Muted"

        PanelFrame {
            OsdPanel {
                icon: "volumeMute"
                value: 0
            }
        }
    }

    Variant {
        name: "A computer that cannot hibernate has no row for it"

        PanelFrame {
            PowerPanel {
                without: ["Hibernate"]
            }
        }
    }

    Variant {
        name: "The microphone key"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    icon: "micOff"
                    text: "Microphone"
                    on: false
                }
            }

            PanelFrame {
                OsdPanel {
                    icon: "microphone"
                    text: "Microphone"
                }
            }
        }
    }

    Variant {
        name: "Caps Lock"

        Column {
            spacing: Metrics.gapLoose

            PanelFrame {
                OsdPanel {
                    icon: "capsLock"
                    text: "Caps Lock"
                }
            }

            PanelFrame {
                OsdPanel {
                    icon: "capsLock"
                    text: "Caps Lock"
                    on: false
                }
            }
        }
    }
}
