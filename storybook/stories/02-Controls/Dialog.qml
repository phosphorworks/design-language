// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "A question, with the action as the name of the button"

        Item {
            width: 420
            height: 170

            Dialog {
                width: parent.width
                visible: true
                dim: false
                closePolicy: Popup.NoAutoClose
                title: "Delete the layout Wide left?"

                Text {
                    width: parent.width
                    text: "3 screens use this layout. They change to the default layout."
                    wrapMode: Text.Wrap
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                    font.weight: Metrics.weightBody
                }

                footer: DialogButtonBox {
                    Button {
                        text: "Cancel"
                        DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
                    }

                    Button {
                        text: "Delete"
                        DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
                    }
                }
            }
        }
    }

    Variant {
        name: "Opens above the page"

        Button {
            text: "Discard changes"
            onClicked: discard.open()

            Dialog {
                id: discard

                anchors.centerIn: Overlay.overlay
                modal: true
                title: "Discard the changes to Tiling?"
                standardButtons: Dialog.Cancel | Dialog.Discard
            }
        }
    }

    Variant {
        name: "A question as an item in a pane: the accent is on the action that the user asked for"

        DialogCard {
            width: 420
            title: "Close 2 tabs?"
            text: "cmake and ssh run in them. They stop when the tabs close."
            acceptText: "Close"
        }
    }

    Variant {
        name: "A program asks: the safe answer is Deny, and a third action is at the left"

        DialogCard {
            width: 460
            title: "Let nvim read the clipboard?"
            text: "nvim in the tab build asks for the text that you copied."
            defaultAnswer: "reject"
            rejectText: "Deny"
            acceptText: "Allow one time"
            extraText: "Allow always"
        }
    }

    Variant {
        name: "Content below the title, and a control at the left of the buttons"

        DialogCard {
            width: 460
            title: "New folder in Projects"
            acceptText: "Create"

            TextField {
                width: parent.width
                text: "screenshots"
                Accessible.name: "Name of the folder"
            }

            tools: CheckBox {
                text: "Open it"
                checked: true
            }
        }
    }

    Variant {
        name: "Buttons that do not fit side by side go below each other, with the safe answer last"

        Row {
            spacing: Metrics.gapLoose

            DialogCard {
                width: 300
                title: "Eine App hat ungesicherte Arbeit"
                defaultAnswer: "reject"
                rejectText: "Abbrechen"
                acceptText: "Trotzdem herunterfahren"
            }

            DialogCard {
                width: 320
                title: "Darf nvim die Zwischenablage lesen?"
                defaultAnswer: "reject"
                rejectText: "Ablehnen"
                acceptText: "Einmal zulassen"
                extraText: "Immer zulassen"
            }
        }
    }

    Variant {
        name: "The text size of the user: 90, 100 and 115 percent"

        Row {
            spacing: Metrics.gapLoose

            Repeater {
                model: [0.9, 1, 1.15]

                DialogCard {
                    required property real modelData

                    width: 340
                    textScale: modelData
                    title: "Package Updater is blocking the restart"
                    text: "It installs updates of the system."
                    defaultAnswer: "reject"
                    acceptText: "Restart anyway"
                }
            }
        }
    }
}
