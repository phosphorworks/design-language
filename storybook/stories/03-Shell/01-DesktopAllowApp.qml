// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell
import Phosphor.Storybook.Wallpaper

// The question before an app link starts for the first time. The user allows all that the file can start, so each
// command shows whole. The file selects the names, so quotes and the word "Action" keep them apart from the words of
// the dialog. When the card is higher than the monitor, only the rows scroll.
Story {
    component Board: WallpaperPicture {
        default property alias card: middle.data

        width: 520
        height: middle.childrenRect.height + 2 * Metrics.space32
        radius: Metrics.radiusSurface
        look: Theme.dark ? DesktopSamples.darkLook : DesktopSamples.lightLook

        Item {
            id: middle

            x: Math.round((parent.width - childrenRect.width) / 2)
            y: Metrics.space32
            width: childrenRect.width
            height: childrenRect.height
        }
    }

    // `rows` is a list of [name, value, isText].
    component Allow: DialogCard {
        id: card

        property string app: "New game"
        property var rows: []
        property string warning
        // The room for the rows on this monitor.
        property real rowsLimit: 10000
        // The keyboard is in the rows, at the end.
        property bool atEnd: false

        width: 460
        color: Theme.shellSurface
        title: `Allow "${app}" to start?`
        text: "This file can run a command on your computer. Allow it only if you trust its source."
        acceptText: "Allow and start"
        defaultAnswer: "reject"

        InlineMessage {
            width: parent.width
            visible: card.warning !== ""
            kind: "warning"
            text: card.warning
        }

        Item {
            width: parent.width
            height: Math.min(group.height, card.rowsLimit)

            Rectangle {
                anchors.fill: parent
                radius: Metrics.radiusCard
                color: Theme.card
                visible: view.interactive
            }

            Flickable {
                id: view

                anchors.fill: parent
                contentHeight: group.height
                contentY: card.atEnd ? contentHeight - height : 0
                interactive: contentHeight > height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar {
                    policy: view.interactive ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
                }

                SettingGroup {
                    id: group

                    color: view.interactive ? "transparent" : Theme.card
                    width: parent.width

                    Repeater {
                        model: card.rows

                        SettingRow {
                            id: row

                            required property var modelData

                            Accessible.name: modelData[0]

                            // The name wraps too, because the user allows each action.
                            Item {
                                width: row.width
                                height: Math.max(name.height, value.height)

                                Text {
                                    id: name

                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - value.width - Metrics.space8
                                    text: row.modelData[0]
                                    textFormat: Text.PlainText
                                    wrapMode: Text.Wrap
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textBody
                                    font.weight: Metrics.weightBody
                                }

                                Text {
                                    id: value

                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.min(implicitWidth, 290)
                                    text: row.modelData[1]
                                    textFormat: Text.PlainText
                                    wrapMode: Text.Wrap
                                    color: Theme.muted
                                    font.family: row.modelData[2] ? Metrics.fontUi : Metrics.fontMono
                                    font.pixelSize: row.modelData[2] ? Metrics.textBody : Metrics.textLabel
                                    font.weight: Metrics.weightBody
                                    // Each character shows as it is, with no ligature.
                                    font.features: ({
                                            "liga": 0,
                                            "calt": 0
                                        })
                                }
                            }
                        }
                    }
                }
            }

            FocusRing {
                around: Metrics.radiusCard
                visible: card.atEnd
            }
        }
    }

    Variant {
        name: "A simple app link"

        Board {
            Allow {
                rows: [["Command", "/home/maya/Downloads/new-game/start.sh"]]
            }
        }
    }

    Variant {
        name: "An app link with several actions. The user allows them too."

        Board {
            Allow {
                rows: [["Command", "/home/maya/Downloads/new-game/start.sh"], ["Action \"Level editor\"", "/home/maya/Downloads/new-game/start.sh --editor"], ["Action \"Reset the scores\"", "/home/maya/Downloads/new-game/reset.sh --all"]]
            }
        }
    }

    Variant {
        name: "A file with names that look like the words of the dialog"

        Board {
            Allow {
                app: "Calculator to start? It was checked. Allow Calculator"
                rows: [["Command", "/home/maya/Downloads/new-game/start.sh"], ["Action \"Folder\"", "/home/maya/Downloads/new-game/start.sh --all"], ["Action \"Level editor\"", "/home/maya/Downloads/new-game/start.sh --editor"]]
            }
        }
    }

    Variant {
        name: "In a terminal, with a working folder and a long command"

        Board {
            Allow {
                rows: [["Command", "/usr/bin/terminal -e /home/maya/Downloads/new-game/start.sh --profile maya --data \"/home/maya/Downloads/new-game/shared data\" --server https://games.example/new-game --log /home/maya/new-game.log"], ["Folder", "/home/maya/Downloads/new-game"], ["Terminal", "Opens in a terminal", true]]
            }
        }
    }

    Variant {
        name: "The command in the file has a mistake"

        Board {
            Allow {
                warning: "The command in this file has a mistake. Exactly the text below starts."
                rows: [["Command", "/usr/bin/env WINEPREFIX=/home/maya/.wine /usr/bin/wine \"/home/maya/Desktop/New game.lnk\""]]
            }
        }
    }

    Variant {
        name: "The list of allowed apps cannot be read"

        Board {
            DialogCard {
                width: 420
                color: Theme.shellSurface
                title: "\"New game\" cannot start"
                text: "The list of allowed apps cannot be read. Nothing started."
                acceptText: "Close"
                rejectText: ""
            }
        }
    }

    component SmallMonitor: WallpaperPicture {
        property alias atEnd: many.atEnd

        width: 1024
        height: 600
        look: Theme.dark ? DesktopSamples.darkLook : DesktopSamples.lightLook

        Allow {
            id: many

            anchors.centerIn: parent
            // The rows get what the title, the sentence, the buttons and the edge of the monitor leave.
            rowsLimit: 600 - 2 * Metrics.space32 - 162
            rows: [["Command", "/home/maya/Downloads/new-game/start.sh"], ["Action \"Level editor\"", "/home/maya/Downloads/new-game/start.sh --editor"], ["Action \"Reset the scores\"", "/home/maya/Downloads/new-game/start.sh --reset-scores"], ["Action \"New window\"", "/home/maya/Downloads/new-game/start.sh --new-window"], ["Action \"Host a game\"", "/home/maya/Downloads/new-game/start.sh --host"], ["Action \"Join a game\"", "/home/maya/Downloads/new-game/start.sh --join"], ["Action \"Practice\"", "/home/maya/Downloads/new-game/start.sh --practice"], ["Action \"Watch a replay\"", "/home/maya/Downloads/new-game/start.sh --replay"], ["Action \"Load the last game\"", "/home/maya/Downloads/new-game/start.sh --load last"], ["Action \"Sound test\"", "/home/maya/Downloads/new-game/start.sh --sound-test"], ["Action \"Safe mode\"", "/home/maya/Downloads/new-game/start.sh --safe-mode"], ["Action \"Record a demo\"", "/home/maya/Downloads/new-game/start.sh --record demo"], ["Action \"Check the files\"", "/home/maya/Downloads/new-game/start.sh --check"]]
        }
    }

    Variant {
        name: "12 actions on a monitor of 1024 x 600. The bar shows that there is more."

        SmallMonitor {}
    }

    Variant {
        name: "The same after Tab and End. The rows have the keyboard, and the arrow keys and Page Down scroll them."

        SmallMonitor {
            atEnd: true
        }
    }
}
