// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The window of the Afterglow terminal: the frame of each Phosphor app, the tabs, the panes and
// the surfaces that open on top of them. It is a mockup: the text is fixed and no key runs a
// program.
//
// The desktop draws the title bar: a plain bar with the title of the window and the window
// buttons. The tabs are a row of the window below that bar, and the row has no window buttons.
// The suite does not own the frame of a window, so the title bar has no tab and no button of the
// terminal. Tabs in the title bar can come back with the Phosphor compositor
// (phosphorworks/workspace#6). A tab is a name, or { text, status, value, chip, chipTone }.
//
// A surface that the terminal draws in its window is not glass. The compositor puts no blur
// behind it, so the text of the terminal would show through it.
//
// `panes` is "one", "two" or "three", and `pane` is the pane that takes the keys. `overlay` puts
// one surface on top: "palette", "find", "confirm", "link", "title", "paste", "clipboard",
// "select", "menu", "tabmenu", "unicode", "hints" or "mode". It also accepts "download",
// "upload", "write", "read", "transfer", "update" or "whatsnew". `overlayVariant` selects a state
// of that surface.
//
// The menu of a pane has one level. Its first entries are for the item below the pointer, and
// `overlayVariant` names that item: "link", "path", "selection", "output" or "all". "download",
// "upload", "write" and "read" are the questions before a file transfer. "transfer" is the card
// that shows a transfer after the answer.
WindowFrame {
    id: root

    property var tabs: ["shell-design", "build", "logs"]
    property int tab: 0
    property string panes: "one"
    property int pane: 0
    property bool paneTitles: false
    property bool tabBarVisible: true
    property bool unseenUpdate: false
    property string overlay
    property string overlayVariant
    // Each line is a list of [color name, text]. An empty line is a gap.
    property var lines: [[["rose", "❯ "], ["text", "cmake --build build"]], [["cyan", "[128/128] "], ["text", "Linking phosphor-storybook"]], [], [["rose", "❯ "], ["text", "ctest --preset standalone"]], [["green", "✓ "], ["muted", "prose"]], [["green", "✓ "], ["muted", "stories-render-dark"]], [["green", "✓ "], ["muted", "stories-render-light"]], [], [["cyan", "100% tests passed"]], [], [["rose", "❯ "]]]

    signal tabPicked(int index)

    readonly property var _tabs: tabs.map(entry => typeof entry === "string" ? ({
                "text": entry
            }) : entry)
    readonly property var _boxes: panes === "three" ? [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]] : panes === "two" ? [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]] : [[0, 0, 1, 1]]
    readonly property var _paneNames: [
        {
            "title": "nvim",
            "status": ""
        },
        {
            "title": "cmake",
            "status": "working"
        },
        {
            "title": "prod-db",
            "status": "blocked",
            "chip": "ssh",
            "chipTone": "warning"
        }
    ]
    readonly property var _links: [[["rose", "❯ "], ["text", "gh pr list"]], [["muted", "#32  "], ["cyan", "github.com/phosphorworks/phosphor-components/pull/32", "A"]], [["muted", "#41  "], ["cyan", "github.com/phosphorworks/phosphor-shell-libs/pull/41", "S"]], [["muted", "docs "], ["cyan", "phosphor-works.org/afterglow", "D"]], [], [["rose", "❯ "]]]
    // The commands of a script. Its author can tell what a command does: the list shows that for the
    // current command, on a line below the list.
    readonly property var _scriptCommands: [
        {
            "text": "Deploy to staging",
            "description": "Builds this branch and sends it to the staging server",
            "icon": "script",
            "detail": "Script"
        },
        {
            "text": "Follow the deploy log",
            "description": "Opens a split below this pane, connects to each server of the group and shows the log until you close the split",
            "icon": "script",
            "detail": "Script"
        },
        {
            "text": "Cancel the deploy",
            "icon": "script",
            "detail": "Script"
        }
    ]
    readonly property int _described: ["described", "describedLong", "describedNone"].indexOf(overlayVariant)
    // The commands in their groups. The list shows the groups while its field is empty.
    readonly property var commands: [
        {
            "text": "New tab",
            "icon": "tabNew",
            "keys": ["Ctrl", "Shift", "T"],
            "group": "Tabs"
        },
        {
            "text": "Change tab title",
            "icon": "edit",
            "group": "Tabs"
        },
        {
            "text": "Split to the right",
            "icon": "paneRight",
            "keys": ["Ctrl", "Shift", "E"],
            "group": "Panes"
        },
        {
            "text": "Split down",
            "icon": "paneDown",
            "keys": ["Ctrl", "Shift", "O"],
            "group": "Panes"
        },
        {
            "text": "Split with the same width",
            "icon": "equalize",
            "group": "Panes"
        },
        {
            "text": "Find",
            "icon": "search",
            "keys": ["Ctrl", "Shift", "F"],
            "group": "Text"
        },
        {
            "text": "Open settings file",
            "icon": "file",
            "keys": ["Ctrl", "Shift", ","],
            "group": "Settings"
        },
        {
            "text": "What's new",
            "icon": "info",
            "detail": root.unseenUpdate ? "New" : "",
            "group": "Settings"
        },
        {
            "text": "Deploy to staging",
            "icon": "script",
            "detail": "Script",
            "group": "Scripts"
        }
    ]

    readonly property bool _asks: ["download", "upload", "write", "read"].includes(overlay)
    readonly property bool _onLink: overlayVariant === "link" || overlayVariant === "all"
    readonly property bool _onOutput: overlayVariant === "output" || overlayVariant === "all"
    readonly property bool _selection: overlayVariant === "selection" || overlayVariant === "all"
    // The corner of the menu is at the pointer, on the item that the first entries name.
    readonly property var _menuAt: ({
            "link": [236, 42],
            "path": [250, 104],
            "selection": [252, 162],
            "output": [150, 128],
            "all": [236, 42]
        })[overlayVariant] ?? [150, 60]
    readonly property var _paneMenu: (_onLink ? [
            {
                "text": "Open link",
                "icon": "external"
            },
            {
                "text": "Copy address",
                "icon": "link"
            },
            {
                "line": true
            }
        ] : overlayVariant === "path" ? [
            {
                "text": "Open file",
                "icon": "file"
            },
            {
                "text": "Copy path",
                "icon": "link"
            },
            {
                "line": true
            }
        ] : []).concat(_onOutput ? [
        {
            "text": "Copy output",
            "icon": "copy"
        },
        {
            "text": "Select output",
            "icon": "selectAll"
        },
        {
            "text": "Show output in pager",
            "icon": "eye"
        },
        {
            "line": true
        }
    ] : []).concat(_selection ? [
        {
            "text": "Search the web",
            "icon": "globe"
        },
        {
            "line": true
        }
    ] : []).concat([
        {
            "text": "Copy",
            "icon": "copy",
            "keys": ["Ctrl", "Shift", "C"],
            "off": !_selection
        },
        {
            "text": "Paste",
            "icon": "paste",
            "keys": ["Ctrl", "Shift", "V"]
        },
        {
            "text": "Find",
            "icon": "search",
            "keys": ["Ctrl", "Shift", "F"]
        },
        {
            "line": true
        },
        {
            "text": "Split to the right",
            "icon": "paneRight",
            "keys": ["Ctrl", "Shift", "E"]
        },
        {
            "text": "Split down",
            "icon": "paneDown",
            "keys": ["Ctrl", "Shift", "O"]
        },
        {
            "text": "Close pane",
            "icon": "close",
            "keys": ["Ctrl", "Shift", "W"]
        },
        {
            "line": true
        },
        {
            "text": "Commands",
            "icon": "commands",
            "keys": ["Ctrl", "Shift", "P"]
        }
    ])
    readonly property var _tabMenu: [
        {
            "text": "Change tab title",
            "icon": "edit"
        },
        {
            "text": "Tab color",
            "icon": "drop"
        },
        {
            "text": "Move to new window",
            "icon": "detach"
        },
        {
            "line": true
        },
        {
            "text": "Type in all panes",
            "icon": "broadcast",
            "checked": true
        },
        {
            "line": true
        },
        {
            "text": "Close",
            "icon": "close",
            "keys": ["Ctrl", "Shift", "Q"]
        },
        {
            "text": "Close other tabs",
            "icon": "closeOthers"
        },
        {
            "text": "Close tabs to the right",
            "icon": "closeRight"
        }
    ]
    // The text of the pane for a menu: a link, a path, a selection and the output of a command.
    readonly property var _menuLines: [[["rose", "❯ "], ["text", "gh pr view 32"]], [["muted", "url   "], ["cyan", "github.com/phosphorworks/phosphor-components/pull/32", undefined, _onLink ? "link" : undefined]], [], [["rose", "❯ "], ["text", "ctest --preset standalone"]], [["danger", "✗ "], ["muted", "prose  "], ["cyan", "storybook/stories/07-Terminal/06-Menus.qml:12", undefined, overlayVariant === "path" ? "link" : undefined]], [["green", "✓ "], ["muted", "stories-render-dark"]], [["green", "✓ "], ["muted", "stories-render-light"]], [["text", "67% tests passed, "], ["text", "1 tests failed", undefined, _selection ? "selected" : undefined], ["text", " out of 3"]], [], [["rose", "❯ "]]]
    // The text of the pane for a file transfer: the command that asks for it.
    readonly property var _transferLines: [[["rose", "❯ "], ["text", "ssh deploy"]], [["cyan", "deploy "], ["rose", "❯ "], ["text", ({
                        "download": "it2dl report.pdf",
                        "upload": "it2ul",
                        "write": "aglow transfer site/ /home/sam/site/",
                        "read": "aglow transfer --direction=receive ~/.config/afterglow/ ~/notes.txt ."
                    })[overlay] ?? (_card.icon === "upload" ? "it2ul" : "it2dl report.pdf")]]]
    readonly property var _shown: overlay === "menu" && overlayVariant !== "" ? _menuLines : _asks || overlay === "transfer" ? _transferLines : lines
    // The card of a transfer, for each state.
    readonly property var _card: ({
            "": {
                "text": "report.pdf",
                "detail": "2.1 of 4.2 MiB",
                "rate": "1.4 MiB/s",
                "value": 0.5
            },
            "unknown": {
                "text": "report.pdf",
                "detail": "2.1 MiB",
                "rate": "1.4 MiB/s"
            },
            "done": {
                "text": "report.pdf",
                "detail": "The file is in Downloads.",
                "status": "done",
                "action": "Show in folder"
            },
            "failed": {
                "text": "report.pdf",
                "detail": "Afterglow did not save the file. The data stopped at 2.1 of 4.2 MiB.",
                "status": "failed"
            },
            "picker": {
                "icon": "upload",
                "text": "Files for ssh",
                "detail": "Choose the files in the file picker.",
                "status": "blocked"
            },
            "saveas": {
                "icon": "download",
                "text": "report.pdf",
                "detail": "Choose the name in the file picker.",
                "status": "blocked"
            },
            "sent": {
                "icon": "upload",
                "text": "3 files",
                "detail": "ssh has the files.",
                "status": "done"
            },
            "refused": {
                "icon": "upload",
                "text": "3 files",
                "detail": "Afterglow did not send the files. They are 31 MiB after compression, and the limit is 16 MiB.",
                "status": "failed"
            }
        })[overlayVariant] ?? ({})

    implicitWidth: 560
    implicitHeight: 384
    icon: "terminal"
    title: "Afterglow"
    // The desktop draws the title bar, so the tabs are a row of the window. The right end of the
    // row has the button for a new tab and the button for the list of commands. That list is the
    // path of the mouse to each other action.
    WindowRow {
        id: stripRow

        visible: root.tabBarVisible
        width: parent.width
        addVisible: true

        TabStrip {
            addVisible: false
            model: root._tabs
            current: root.tab
            onPicked: index => root.tabPicked(index)
        }

        tools: IconButton {
            iconName: "commands"
            text: "Commands"
        }
    }

    Item {
        id: area

        y: stripRow.visible ? stripRow.height : 0
        width: parent.width
        height: parent.height - y

        Repeater {
            model: root._boxes

            TerminalPane {
                required property int index
                required property var modelData

                x: Math.round(modelData[0] * area.width)
                y: Math.round(modelData[1] * area.height)
                width: Math.round(modelData[2] * area.width) - (modelData[0] + modelData[2] < 1 ? 1 : 0)
                height: Math.round(modelData[3] * area.height) - (modelData[1] + modelData[3] < 1 ? 1 : 0)
                lines: root.overlay === "hints" ? root._links : index !== 0 ? root.lines.slice(3) : root._shown
                hints: root.overlay === "hints"
                active: index === root.pane && root.focused
                framed: root._boxes.length > 1
                title: root.paneTitles && root._boxes.length > 1 ? root._paneNames[index].title : ""
                status: root._paneNames[index].status
                chip: root._paneNames[index].chip ?? ""
                chipTone: root._paneNames[index].chipTone ?? "neutral"
            }
        }

        // The line between two panes is the space that the panes leave.
        Rectangle {
            anchors.fill: parent
            z: -1
            color: Theme.line
        }

        // The mode of the keys, at the bottom right. It names the mode and shows the keys that the
        // user pressed. The list of shortcuts has the keys of each mode.
        Osd {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Metrics.space12
            visible: root.overlay === "mode"
            color: Theme.card
            iconName: "keyboard"
            text: root.overlayVariant === "copy" ? "Copy" : root.overlayVariant === "panes" ? "Panes" : "Resize"

            trailing: Row {
                spacing: Metrics.space4

                Repeater {
                    model: root.overlayVariant === "" ? ["Ctrl", "Space"] : []

                    Keycap {
                        required property string modelData

                        text: modelData
                    }
                }
            }
        }

        // The state that a script gives, at the bottom left.
        Osd {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: Metrics.space12
            visible: root.overlay === "mode" && root.overlayVariant === ""
            color: Theme.card
            text: "deploy"

            trailing: Chip {
                text: "3 of 5"
            }
        }

        // The field for a character that the user gives by its number.
        Surface {
            x: Metrics.padCard + 20
            y: 46
            visible: root.overlay === "unicode"
            color: Theme.card
            padding: Metrics.space8
            radius: Metrics.radiusControl

            Row {
                spacing: Metrics.space10

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "U+2318"
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textRow
                    font.weight: Metrics.weightBody
                }

                Text {
                    // No weight: a symbol has none.
                    anchors.verticalCenter: parent.verticalCenter
                    text: "⌘"
                    color: Theme.text
                    font.pixelSize: Metrics.textHeading
                }
            }
        }

        FindBar {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.space8
            y: Metrics.space8
            visible: root.overlay === "find"
            width: Math.min(460, parent.width - 2 * Metrics.space8)
            query: root.overlayVariant === "empty" ? "" : root.overlayVariant === "none" ? "zed" : "stories"
            count: root.overlayVariant === "none" || root.overlayVariant === "stale" ? 0 : 2
            index: 1
            busy: root.overlayVariant === "busy"
            stale: root.overlayVariant === "stale"
            regex: root.overlayVariant === "regex"
        }

        // The menu of a pane. It has one level. The first entries are for the item below the
        // pointer, and they show only there. Each other action is in the list of commands.
        OpenMenu {
            x: root._menuAt[0]
            y: root._menuAt[1]
            visible: root.overlay === "menu"
            entries: root._paneMenu
        }

        // The menu of a tab acts on the tab below the pointer, which is not always the current tab.
        OpenMenu {
            x: 236
            y: Metrics.space4
            visible: root.overlay === "tabmenu"
            entries: root._tabMenu
        }

        // The shade is below a surface that takes the keys.
        Rectangle {
            anchors.fill: parent
            visible: ["palette", "select", "confirm", "link", "title", "paste", "clipboard", "whatsnew"].includes(root.overlay) || root._asks
            color: Theme.shade
        }

        // The list of commands, and the list from which a script lets the user select. They are
        // the same surface as the launcher of the shell.
        Surface {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.1)
            visible: root.overlay === "palette" || root.overlay === "select"
            color: Theme.card
            width: Math.min(520, parent.width - 2 * Metrics.space16)
            height: list.implicitHeight + 2 * padding

            Palette {
                id: list

                width: parent.width
                height: implicitHeight
                rows: 6
                placeholderText: root.overlay === "select" ? "Session" : "Command"
                query: root._described >= 0 ? "deploy" : root.overlayVariant === "search" ? "split" : root.overlayVariant === "none" ? "zed" : root.overlayVariant === "update" ? "new" : ""
                current: root._described >= 0 ? root._described : root.overlayVariant === "search" || root.overlayVariant === "update" ? 1 : 0
                model: root.overlay === "select" ? [
                    {
                        "text": "prod-db",
                        "icon": "cloud",
                        "detail": "ssh"
                    },
                    {
                        "text": "staging",
                        "icon": "cloud",
                        "detail": "ssh"
                    },
                    {
                        "text": "local",
                        "icon": "terminal"
                    }
                ] : (root._described >= 0 ? root._scriptCommands : root.commands).filter(command => command.text.toLowerCase().includes(query.toLowerCase()))
            }
        }

        DialogCard {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.14)
            visible: ["confirm", "link", "title", "paste", "clipboard"].includes(root.overlay)
            width: Math.min(440, parent.width - 2 * Metrics.space16)
            title: ({
                    "confirm": "Close 2 tabs?",
                    "link": "Open this link?",
                    "title": "Name of the tab",
                    "paste": "Paste 3 lines?",
                    "clipboard": "Let nvim read the clipboard?"
                })[root.overlay] ?? ""
            text: ({
                    "confirm": "cmake and ssh run in them. They stop when the tabs close.",
                    "link": "The link opens with the app for mailto.",
                    "paste": "The program does not expect a paste, so each line runs when it arrives."
                })[root.overlay] ?? ""
            // A program asks for the clipboard, so the safe answer is to deny.
            defaultAnswer: root.overlay === "clipboard" ? "reject" : "accept"
            acceptText: ({
                    "confirm": "Close",
                    "link": "Open",
                    "title": "Save",
                    "paste": "Paste",
                    "clipboard": "Allow one time"
                })[root.overlay] ?? ""
            rejectText: root.overlay === "clipboard" ? "Deny" : "Cancel"
            extraText: root.overlay === "clipboard" ? "Allow always" : ""

            TextField {
                width: parent.width
                visible: root.overlay === "title"
                text: "build"
                Accessible.name: "Name of the tab"
            }

            // The text that the paste holds, or the target of the link.
            Rectangle {
                width: parent.width
                height: preview.height + 2 * Metrics.space10
                visible: root.overlay === "paste" || root.overlay === "link"
                radius: Metrics.radiusControl
                color: Theme.field

                Text {
                    id: preview

                    x: Metrics.space12
                    y: Metrics.space10
                    width: parent.width - 2 * Metrics.space12
                    text: root.overlay === "link" ? "mailto:team@phosphor-works.org" : "cd build\nrm -rf CMakeCache.txt\ncmake .."
                    wrapMode: Text.WrapAnywhere
                    color: Theme.text
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                    lineHeight: Metrics.lineBody
                    lineHeightMode: Text.FixedHeight
                }
            }
        }

        TerminalTransferDialog {
            anchors.horizontalCenter: parent.horizontalCenter
            // The command that asks stays in view above the question.
            y: Metrics.space8 + 2 * (Metrics.textSize("lineBody", 1) + Metrics.space2) + Metrics.space12
            visible: root._asks
            width: Math.min(root.overlay === "write" || root.overlay === "read" ? 520 : 460, parent.width - 2 * Metrics.space16)
            kind: root._asks ? root.overlay : "download"
            variant: root.overlayVariant
        }

        DialogCard {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.08)
            visible: root.overlay === "whatsnew"
            width: Math.min(600, parent.width - 2 * Metrics.space16)
            title: "What's new"
            acceptText: "Close"
            rejectText: ""

            ReleaseNotes {
                width: parent.width
                height: Math.min(340, area.height - 160)
                releases: ReleaseSamples.unseen(ReleaseSamples.afterglow.map(release => Object.assign({}, release, {
                        "name": ""
                    })).concat([
                    {
                        "version": "1.6.0",
                        "date": "2026-10-28",
                        "highlights": ["New: Choose Color Scheme sets the window chrome palette", "New: Close Tabs to the Left in the tab menu and command palette"]
                    }
                ]), 1)
            }
        }

        // First start after an update in a standalone app: a quiet toast that does not take keys.
        Toast {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Metrics.space12
            shown: root.overlay === "update"
            duration: 0
            text: "Updated to 1.6.1"
            actionText: "What's new"
        }

        TaskRow {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: Metrics.space12
            visible: root.overlay === "transfer"
            card: true
            iconName: root._card.icon ?? "download"
            text: root._card.text ?? ""
            detail: root._card.detail ?? ""
            rate: root._card.rate ?? ""
            status: root._card.status ?? "working"
            value: root._card.value ?? -1
            actionText: root._card.action ?? ""
        }
    }
}
