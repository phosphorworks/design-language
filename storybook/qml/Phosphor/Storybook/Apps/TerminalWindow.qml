// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Phosphor.Design

// The window of the Afterglow terminal: the frame of each Phosphor app, the tabs, the panes and
// the surfaces that open on top of them. It is a mockup: the text stays static and no key runs a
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
// `panes` is "one", "two" or "three", and `pane` is the pane that takes the keys. `paneHeaders`
// shows compact pane header bars, and `paneMaximized` expands the active pane while keeping the
// split count. `flushTabs` hides the title bar and puts Fitts-friendly tabs on the top edge.
// `dropZone` previews tab-to-pane docking, and `promoteDrop` previews pane-to-tab promotion.
// `overlay` puts one surface on top: "palette", "find", "confirm", "link", "title", "paste",
// "clipboard", "select", "menu", "tabmenu", "unicode", "hints" or "mode". It also accepts
// "download", "upload", "write", "read", "transfer", "update" or "whatsnew". `overlayVariant`
// selects a state of that surface.
//
// The menu of a pane has one level. Its first entries are for the item below the pointer, and
// `overlayVariant` names that item: "link", "path", "selection", "output" or "all". "download",
// "upload", "write" and "read" are the questions before a file transfer. "transfer" is the card
// that shows a transfer after the answer.
Rectangle {
    id: root

    property string icon: "terminal"
    property string title: "Afterglow"
    property bool focused: false
    property bool buttons: true
    property bool titleBarVisible: !flushTabs
    property bool flushTabs: false
    property var tabs: ["shell-design", "build", "logs"]
    property int tab: 0
    property string panes: "one"
    property int pane: 0
    property bool paneTitles: false
    property bool paneHeaders: false
    property bool paneMaximized: false
    property bool tabBarVisible: true
    property bool unseenUpdate: false
    property bool redactionActive: false
    property bool redactionBar: false
    property int redactionPresetCount: 5
    property int redactionSavedCount: 3
    property list<string> redactionTemporaryPatterns: []
    property string redactionDraft: ""
    property string redactionError: ""
    property string dropZone: ""
    property int dropPane: 0
    property string dropLabel: ""
    property bool promoteDrop: false
    property string overlay
    property string overlayVariant
    // Each line is a list of [color name, text]. An empty line is a gap.
    property var lines: [[["rose", "❯ "], ["text", "cmake --build build"]], [["cyan", "[128/128] "], ["text", "Linking phosphor-storybook"]], [], [["rose", "❯ "], ["text", "ctest --preset standalone"]], [["green", "✓ "], ["muted", "prose"]], [["green", "✓ "], ["muted", "stories-render-dark"]], [["green", "✓ "], ["muted", "stories-render-light"]], [], [["cyan", "100% tests passed"]], [], [["rose", "❯ "]]]

    readonly property real titleHeight: Metrics.compact ? 30 : 36

    signal tabPicked(int index)

    readonly property var _tabs: tabs.map(entry => typeof entry === "string" ? ({
                "text": entry
            }) : entry)
    readonly property int _splitCount: panes === "three" ? 3 : panes === "two" ? 2 : 1
    readonly property var _boxes: paneMaximized ? [[0, 0, 1, 1]] : panes === "three" ? [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]] : panes === "two" ? [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]] : [[0, 0, 1, 1]]
    readonly property var _paneNames: [
        {
            "title": "nvim",
            "detail": "~/code/afterglow · zsh",
            "status": ""
        },
        {
            "title": "cmake",
            "detail": "~/code/afterglow/build · zsh",
            "status": "working"
        },
        {
            "title": "prod-db",
            "detail": "/srv/prod · ssh",
            "status": "blocked",
            "chip": "ssh",
            "chipTone": "warning"
        }
    ]
    readonly property real _promoteTabWidth: {
        const count = Math.max(1, root._tabs ? root._tabs.length : 1);
        const gap = Metrics.space2;
        return Math.max(110, Math.min(220, (stripRow.room - (count - 1) * gap) / count));
    }
    readonly property var _confirmProcesses: overlay === "confirm" && overlayVariant === "tab" ? [
        {
            "command": "cmake --build build",
            "detail": "Running",
            "status": "working",
            "active": true
        },
        {
            "command": "ssh prod-db",
            "detail": "Waiting for input",
            "status": "blocked",
            "active": true
        },
        {
            "command": "nvim",
            "detail": "Idle",
            "status": "",
            "active": false
        }
    ] : overlay === "confirm" && overlayVariant === "pane" ? [
        {
            "command": "cmake --build build",
            "detail": "~/code/afterglow · Running",
            "status": "working",
            "active": true
        }
    ] : []

    function _syncDropIndex() {
        const count = root.tabs ? root.tabs.length : 0;
        windowTabs.dropIndex = root.promoteDrop ? Math.min(2, count) : -1;
    }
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
    radius: Metrics.radiusSurface
    color: Theme.surface
    border.width: focused ? Metrics.focusWidth : Metrics.lineWidth
    border.color: focused ? Theme.accent : Theme.line

    Component.onCompleted: _syncDropIndex()
    onPromoteDropChanged: _syncDropIndex()
    onTabsChanged: _syncDropIndex()

    Behavior on border.color {
        Tint {}
    }

    // Standard desktop title bar when titleBarVisible is true.
    Item {
        id: titleBar

        visible: root.titleBarVisible
        x: root.border.width
        y: root.border.width
        width: root.width - 2 * root.border.width
        height: visible ? root.titleHeight : 0

        Icon {
            id: titleGlyph

            x: Metrics.padCard - root.border.width
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon
            size: Metrics.iconSmall
            color: root.focused ? Theme.text : Theme.muted
        }

        Text {
            anchors.left: root.icon !== "" ? titleGlyph.right : parent.left
            anchors.leftMargin: root.icon !== "" ? Metrics.iconGap : Metrics.padCard
            anchors.right: titleButtons.left
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: root.focused ? Theme.text : Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightStrong

            Behavior on color {
                Tint {}
            }
        }

        Row {
            id: titleButtons

            anchors.right: parent.right
            anchors.rightMargin: Metrics.space8
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space2

            IconButton {
                visible: root.buttons
                iconName: "minimize"
                text: qsTr("Minimize")
            }

            IconButton {
                visible: root.buttons
                iconName: "maximize"
                text: qsTr("Maximize")
            }

            IconButton {
                visible: root.buttons
                iconName: "close"
                text: qsTr("Close")
            }
        }
    }

    Item {
        id: body

        x: root.border.width
        y: root.titleBarVisible ? titleBar.y + titleBar.height : root.border.width
        width: root.width - 2 * root.border.width
        height: root.height - y - root.border.width
        clip: true
        layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: bodyMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        // The desktop draws the title bar, so the tabs are a row of the window. The right end of
        // the row has the button for a new tab and the button for the list of commands. That list is the
        // path of the mouse to each other action.
        WindowRow {
            id: stripRow

            visible: root.tabBarVisible && !root.flushTabs
            width: parent.width
            addVisible: true

            TabStrip {
                id: windowTabs

                addVisible: false
                model: root._tabs
                current: root.tab
                onPicked: index => root.tabPicked(index)
            }

            tools: [
                Chip {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.redactionActive && !root.redactionBar
                    iconName: "eyeOff"
                    text: "Redaction"
                    tone: "accent"
                },
                IconButton {
                    iconName: "commands"
                    text: "Commands"
                }
            ]
        }

        // Flush top-edge Fitts-friendly tab strip with zero top inset when the title bar hides.
        Rectangle {
            id: flushTabBar

            visible: root.tabBarVisible && root.flushTabs
            width: parent.width
            height: visible ? Math.max(Metrics.targetMin, Metrics.controlHeight) + Metrics.space4 : 0
            topLeftRadius: root.titleBarVisible ? 0 : Math.max(0, root.radius - root.border.width)
            topRightRadius: topLeftRadius
            color: Theme.sidebar

            Accessible.role: Accessible.ToolBar
            Accessible.name: "Tabs"

            Row {
                anchors.left: parent.left
                anchors.right: flushRightTools.left
                anchors.rightMargin: Metrics.space6
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                spacing: 0
                clip: true

                Accessible.role: Accessible.PageTabList

                Repeater {
                    model: root._tabs

                    Item {
                        id: flushTab

                        required property int index
                        required property var modelData
                        readonly property bool isCurrent: index === root.tab
                        readonly property real _leadWidth: (flushStatus.visible ? flushStatus.width + Metrics.space6 : 0) + (flushChip.visible ? flushChip.width + Metrics.space6 : 0)
                        readonly property real _naturalWidth: _leadWidth + flushTabLabel.implicitWidth + 2 * Metrics.space12

                        width: Math.max(120, Math.min(200, _naturalWidth))
                        height: parent.height
                        clip: true
                        activeFocusOnTab: true

                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.text ?? ""
                        Accessible.selected: isCurrent

                        Keys.onSpacePressed: event => {
                            root.tabPicked(flushTab.index);
                            event.accepted = true;
                        }
                        Keys.onReturnPressed: event => {
                            root.tabPicked(flushTab.index);
                            event.accepted = true;
                        }
                        Keys.onEnterPressed: event => {
                            root.tabPicked(flushTab.index);
                            event.accepted = true;
                        }

                        Rectangle {
                            anchors.fill: parent
                            topLeftRadius: flushTab.index === 0 ? flushTabBar.topLeftRadius : 0
                            color: flushTab.isCurrent ? Theme.card : flushHover.hovered ? Theme.hover : "transparent"

                            Behavior on color {
                                Tint {}
                            }
                        }

                        // Active accent bar flush to y = 0 for top-edge pointer targeting.
                        Rectangle {
                            visible: flushTab.isCurrent
                            x: flushTab.index === 0 ? Math.round(flushTabBar.topLeftRadius * 0.45) : 0
                            width: parent.width - x
                            height: Metrics.markerWidth
                            color: Theme.accent
                        }

                        Row {
                            id: flushTabRow

                            anchors.centerIn: parent
                            spacing: Metrics.space6

                            StatusMark {
                                id: flushStatus

                                anchors.verticalCenter: parent.verticalCenter
                                visible: (flushTab.modelData.status ?? "") !== ""
                                status: flushTab.modelData.status ?? ""
                                value: flushTab.modelData.value ?? -1
                            }

                            Chip {
                                id: flushChip

                                anchors.verticalCenter: parent.verticalCenter
                                visible: (flushTab.modelData.chip ?? "") !== ""
                                text: flushTab.modelData.chip ?? ""
                                tone: flushTab.modelData.chipTone ?? "neutral"
                            }

                            Text {
                                id: flushTabLabel

                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.min(implicitWidth, Math.max(0, flushTab.width - 2 * Metrics.space12 - flushTab._leadWidth))
                                elide: Text.ElideRight
                                text: flushTab.modelData.text ?? ""
                                textFormat: Text.PlainText
                                color: flushTab.isCurrent ? Theme.text : Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: flushTab.isCurrent ? Metrics.weightStrong : Metrics.weightBody
                            }
                        }

                        FocusRing {
                            target: flushTab
                            anchors.margins: Metrics.space2
                            radius: Metrics.radiusInner
                            visible: flushTab.activeFocus
                        }

                        HoverHandler {
                            id: flushHover
                        }

                        TapHandler {
                            onTapped: root.tabPicked(flushTab.index)
                        }
                    }
                }
            }

            Row {
                id: flushRightTools

                anchors.right: parent.right
                anchors.rightMargin: Metrics.space6
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space2

                Chip {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.redactionActive && !root.redactionBar
                    iconName: "eyeOff"
                    text: "Redaction"
                    tone: "accent"
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "plus"
                    text: "New tab"
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "commands"
                    text: "Commands"
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: Metrics.lineWidth
                color: Theme.line
            }
        }

        // Slim docked Redaction bar for temporary screen-sharing rules. It sits above the panes
        // so terminal output stays visible without floating chrome covering the top lines.
        TerminalRedactionBar {
            id: redactionStrip

            y: stripRow.visible ? stripRow.height : flushTabBar.visible ? flushTabBar.height : 0
            width: parent.width
            visible: root.redactionBar
            docked: true
            active: root.redactionActive
            presetCount: root.redactionPresetCount
            savedCount: root.redactionSavedCount
            temporaryPatterns: root.redactionTemporaryPatterns
            draft: root.redactionDraft
            errorText: root.redactionError
        }

        Item {
            id: area

            y: (stripRow.visible ? stripRow.height : flushTabBar.visible ? flushTabBar.height : 0) + (redactionStrip.visible ? redactionStrip.height : 0)
            width: parent.width
            height: Math.max(0, parent.height - y)

            Repeater {
                model: root._boxes

                TerminalPane {
                    required property int index
                    required property var modelData
                    readonly property int _paneIndex: root.paneMaximized ? Math.max(0, Math.min(root.pane, root._paneNames.length - 1)) : index
                    readonly property var _meta: root._paneNames[_paneIndex]

                    x: Math.round(modelData[0] * area.width)
                    y: Math.round(modelData[1] * area.height)
                    width: Math.round(modelData[2] * area.width) - (modelData[0] + modelData[2] < 1 ? 1 : 0)
                    height: Math.round(modelData[3] * area.height) - (modelData[1] + modelData[3] < 1 ? 1 : 0)
                    lines: root.overlay === "hints" ? root._links : _paneIndex !== 0 ? root.lines.slice(3) : root._shown
                    hints: root.overlay === "hints"
                    active: (root.paneMaximized || index === root.pane) && root.focused
                    framed: root._splitCount > 1
                    showHeader: (root.paneHeaders || root.paneMaximized) && root._splitCount > 1
                    title: (root.paneTitles || root.paneHeaders || root.paneMaximized) && root._splitCount > 1 ? _meta.title : ""
                    detail: (root.paneHeaders || root.paneMaximized) && root._splitCount > 1 ? (_meta.detail ?? "") : ""
                    status: _meta.status
                    chip: _meta.chip ?? ""
                    chipTone: _meta.chipTone ?? "neutral"
                    maximized: root.paneMaximized && root._splitCount > 1
                    splitTotal: root._splitCount
                    dropZone: _paneIndex === root.dropPane ? root.dropZone : ""
                    dropLabel: _paneIndex === root.dropPane ? root.dropLabel : ""
                    draggingOut: root.promoteDrop && _paneIndex === root.pane
                    showDetachHint: root.promoteDrop && _paneIndex === root.pane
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
                y: Math.round(parent.height * (root._confirmProcesses.length > 0 ? 0.11 : 0.14))
                visible: ["confirm", "link", "title", "paste", "clipboard"].includes(root.overlay)
                width: Math.min(root._confirmProcesses.length > 0 ? 460 : 440, parent.width - 2 * Metrics.space16)
                title: root.overlay === "confirm" ? (root.overlayVariant === "pane" ? "Close this pane?" : root.overlayVariant === "tab" ? "Close tab (3 panes)?" : "Close 2 tabs?") : ({
                        "link": "Open this link?",
                        "title": "Name of the tab",
                        "paste": "Paste 3 lines?",
                        "clipboard": "Let nvim read the clipboard?"
                    })[root.overlay] ?? ""
                text: root.overlay === "confirm" ? (root.overlayVariant === "pane" ? "cmake runs in this pane. The other 2 panes in this tab stay open." : root.overlayVariant === "tab" ? "Two commands run in this tab. Closing the tab stops all 3 panes." : "cmake and ssh run in them. They stop when the tabs close.") : ({
                        "link": "The link opens with the app for mailto.",
                        "paste": "The program does not expect a paste, so each line runs when it arrives."
                    })[root.overlay] ?? ""
                // A program asks for the clipboard, so the safe answer is to deny.
                defaultAnswer: root.overlay === "clipboard" ? "reject" : "accept"
                acceptText: root.overlay === "confirm" ? (root.overlayVariant === "pane" ? "Close pane" : root.overlayVariant === "tab" ? "Close tab" : "Close") : ({
                        "link": "Open",
                        "title": "Save",
                        "paste": "Paste",
                        "clipboard": "Allow one time"
                    })[root.overlay] ?? ""
                rejectText: root.overlay === "clipboard" ? "Deny" : "Cancel"
                extraText: root.overlay === "clipboard" ? "Allow always" : ""

                // Active command list for scoped single-pane or multi-pane tab close dialogs.
                Rectangle {
                    width: parent.width
                    height: processCol.implicitHeight + 2 * Metrics.space8
                    visible: root._confirmProcesses.length > 0
                    radius: Metrics.radiusControl
                    color: Theme.field

                    Column {
                        id: processCol

                        x: Metrics.space10
                        y: Metrics.space8
                        width: parent.width - 2 * Metrics.space10
                        spacing: Metrics.space6

                        Repeater {
                            model: root._confirmProcesses

                            Item {
                                id: procRow

                                required property var modelData

                                width: parent.width
                                height: Math.max(Metrics.space20, Metrics.lineLabel)

                                Row {
                                    anchors.left: parent.left
                                    anchors.right: procDetail.left
                                    anchors.rightMargin: Metrics.space8
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: Metrics.space8
                                    clip: true

                                    StatusMark {
                                        id: procStatus

                                        visible: (procRow.modelData.status ?? "") !== ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        status: procRow.modelData.status ?? ""
                                    }

                                    Icon {
                                        id: procIcon

                                        visible: (procRow.modelData.status ?? "") === ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: "terminal"
                                        size: Metrics.space12
                                        color: Theme.muted
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: Math.min(implicitWidth, Math.max(0, parent.width - (procStatus.visible ? procStatus.width : procIcon.width) - Metrics.space8))
                                        elide: Text.ElideRight
                                        text: procRow.modelData.command ?? ""
                                        textFormat: Text.PlainText
                                        color: procRow.modelData.active === true ? Theme.text : Theme.muted
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textLabel
                                        font.weight: procRow.modelData.active === true ? Metrics.weightStrongMono : Metrics.weightBody
                                    }
                                }

                                Text {
                                    id: procDetail

                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.min(implicitWidth, Math.round(procRow.width * 0.45))
                                    elide: Text.ElideMiddle
                                    text: procRow.modelData.detail ?? ""
                                    textFormat: Text.PlainText
                                    color: Theme.muted
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textCaption
                                    font.weight: Metrics.weightBody
                                }
                            }
                        }
                    }
                }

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

        // Floating promote-to-tab ghost pill aligned with the TabStrip drop line.
        Rectangle {
            id: promoteGhost

            readonly property int _dropAt: Math.min(2, root._tabs ? root._tabs.length : 0)
            readonly property real _maxWidth: Math.max(0, body.width - 2 * Metrics.space12)

            visible: root.promoteDrop && stripRow.visible
            x: Math.max(Metrics.space12, Math.min(Metrics.space8 + _dropAt * (root._promoteTabWidth + Metrics.space2) + Metrics.space4, body.width - width - Metrics.space12))
            y: stripRow.y + (stripRow.height - height) / 2
            width: Math.min(ghostIcon.width + Metrics.space6 + ghostLabel.implicitWidth + 2 * Metrics.space10, _maxWidth)
            height: Metrics.controlHeight
            radius: Metrics.radiusControl
            color: Theme.card
            border.width: Metrics.focusWidth
            border.color: Theme.target
            clip: true

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.tint(Theme.target, 0.16)
            }

            Row {
                id: ghostRow

                anchors.centerIn: parent
                spacing: Metrics.space6

                Icon {
                    id: ghostIcon

                    anchors.verticalCenter: parent.verticalCenter
                    name: "tabs"
                    size: Metrics.space12
                    color: Theme.target
                }

                Text {
                    id: ghostLabel

                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, Math.max(0, promoteGhost.width - 2 * Metrics.space10 - ghostIcon.width - Metrics.space6))
                    elide: Text.ElideRight
                    text: "Promote " + (root._paneNames[Math.max(0, Math.min(root.pane, root._paneNames.length - 1))].title ?? "pane")
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightStrong
                }
            }
        }
    }

    Rectangle {
        id: bodyMask

        width: body.width
        height: body.height
        visible: false
        layer.enabled: true
        topLeftRadius: root.titleBarVisible ? 0 : Math.max(0, root.radius - root.border.width)
        topRightRadius: topLeftRadius
        bottomLeftRadius: Math.max(0, root.radius - root.border.width)
        bottomRightRadius: bottomLeftRadius
        color: Theme.text
    }

    // Outer frame border painted above content so square panes never cover the rim.
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: root.border.width
        border.color: root.border.color
    }
}
