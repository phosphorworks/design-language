// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps

// The menus. A menu has one level and no submenu. It changes with the item below the pointer.
//
// The menu of a pane has three parts. The first part is for the item below the pointer: a link, a
// path, the output of a command or a selection. It shows only on that item, because the list of
// commands has no pointer. The second part is the clipboard, the search and the pane. It does not
// change, so each entry keeps its position. The last entry opens the list of commands, which has
// each other action with its keys. The button at the right end of the row of tabs opens the same
// list.
//
// The desktop draws the title bar, so it has no tab and no button of the terminal. The tabs are a
// row of the window.
//
// The menu of a tab acts on the tab below the pointer. The list of commands acts on the current
// tab only.
Story {
    Variant {
        name: "On text: 7 entries. Copy is off, because no text is selected."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 484
            focused: true
            strip: true
            overlay: "menu"
        }
    }

    Variant {
        name: "On a link: the two actions of the link are first"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 524
            focused: true
            strip: true
            overlay: "menu"
            overlayVariant: "link"
        }
    }

    Variant {
        name: "On a path: the same two positions open the file and copy its path"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 544
            focused: true
            strip: true
            overlay: "menu"
            overlayVariant: "path"
        }
    }

    Variant {
        name: "With a selection: the web search is first, and Copy is on"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 604
            focused: true
            strip: true
            overlay: "menu"
            overlayVariant: "selection"
        }
    }

    Variant {
        name: "On the output of a command: three actions for that output"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 624
            focused: true
            strip: true
            overlay: "menu"
            overlayVariant: "output"
        }
    }

    Variant {
        name: "The longest menu has 13 entries: a link in the output of a command, with a selection"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 664
            focused: true
            strip: true
            overlay: "menu"
            overlayVariant: "all"
        }
    }

    Variant {
        name: "The menu of the tab build, which is not the current tab. A check shows a setting that is on."

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 464
            focused: true
            strip: true
            overlay: "tabmenu"
        }
    }

    Variant {
        name: "The last entry and the button at the end of the row of tabs open the list of commands"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 484
            focused: true
            strip: true
            overlay: "palette"
        }
    }

    Variant {
        name: "One tab: the row stays, because it has the two buttons"

        TerminalWindow {
            implicitWidth: 760
            implicitHeight: 344
            focused: true
            strip: true
            tabs: ["shell-design"]
        }
    }
}
