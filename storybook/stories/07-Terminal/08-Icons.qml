// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// The icon of each action of the terminal. The terminal uses Phosphor.Design.Icon from the one
// shared icon set, so its icons stay consistent across desktops and each action keeps its own
// glyph.
//
// A row has four parts: the icon, the action, the icon name in the set, and the former desktop
// icon name for reference. An empty reference column marks an action that had no desktop icon
// before. The name of an icon added for the terminal has the accent color.
Story {
    id: story

    // The icons that the set got for the terminal.
    readonly property var added: ["activity", "arrowDown", "arrowLeft", "arrowRight", "arrowUp", "broadcast", "chevronsDown", "chevronsUp", "clear", "clearHistory", "closeOthers", "closeRight", "code", "commands", "detach", "equalize", "error", "flag", "fontLarger", "fontReset", "fontSmaller", "hourglass", "package", "paneDown", "paneLeft", "paneRight", "paneUp", "panes", "plug", "resizeH", "resizeV", "rotateCcw", "rotateCw", "save", "script", "selectAll", "swap", "swapVertical", "tabNew", "tag", "toBottom", "toTop", "unplug", "windowNew", "zoomPane"]

    // One group of actions, with one row for each action.
    component IconTable: Column {
        id: table

        property var entries: []

        Repeater {
            model: table.entries

            Item {
                id: entry

                required property var modelData
                readonly property bool fresh: story.added.includes(modelData[0])

                width: 980
                height: Metrics.controlHeight

                Icon {
                    id: picture

                    anchors.verticalCenter: parent.verticalCenter
                    name: entry.modelData[0]
                    size: Metrics.iconSize
                }

                Text {
                    x: 36
                    anchors.verticalCenter: parent.verticalCenter
                    width: 330
                    elide: Text.ElideRight
                    text: entry.modelData[1]
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                    font.weight: Metrics.weightBody
                }

                // The name in the set. An icon that is new has the accent color.
                Text {
                    x: 390
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData[0]
                    color: entry.fresh ? Theme.accent : Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }

                Text {
                    x: 540
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x
                    elide: Text.ElideRight
                    text: entry.modelData[2]
                    color: Theme.muted
                    font.family: Metrics.fontMono
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                }
            }
        }
    }

    Variant {
        name: "The icons that the set got for the terminal, at the three sizes"

        Flow {
            width: 1072
            spacing: Metrics.space16

            Repeater {
                model: story.added

                Column {
                    id: sample

                    required property string modelData

                    width: 118
                    spacing: Metrics.space6

                    Row {
                        spacing: Metrics.space12

                        Icon {
                            name: sample.modelData
                            size: Metrics.iconLarge
                        }

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: sample.modelData
                            size: Metrics.iconSize
                        }

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: sample.modelData
                            size: Metrics.iconSmall
                        }
                    }

                    Text {
                        text: sample.modelData
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }
    }

    Variant {
        name: "Text and links: the actions for the text of a pane, and for a link or a path below the pointer"

        IconTable {
            entries: [["copy", "Copy", "edit-copy"], ["code", "Copy as HTML", "edit-copy"], ["paste", "Paste", "edit-paste"], ["selectAll", "Select All", "edit-select-all"], ["search", "Find…", "edit-find"], ["tag", "Select Text or File Reference", ""], ["keyboard", "Keyboard Copy Mode", ""], ["text", "Insert Unicode Character", ""], ["external", "Open Link", "internet-web-browser"], ["folder", "Open Folder", "folder-open"], ["file", "Open File", "document-open"], ["link", "Copy Path, Copy Link Address", "edit-copy-path, insert-link"], ["globe", "Search the Web", "internet-web-browser"], ["external", "Open a URL on Screen", ""], ["link", "Copy a URL on Screen", ""]]
        }
    }

    Variant {
        name: "Output and scrollback: the actions for the output of a command and for the history of a pane"

        IconTable {
            entries: [["copy", "Copy Command Output", "edit-copy"], ["selectAll", "Select Command Output", "edit-select-all"], ["eye", "Show Command Output in Pager", "document-preview"], ["eye", "View Last Command Output in Pager", ""], ["clear", "Clear Screen and Scrollback", "edit-clear-all"], ["clearHistory", "Clear Scrollback", "edit-clear-history"], ["save", "Save Scrollback…", "document-save-as"], ["restart", "Reset Terminal", "view-refresh"], ["lock", "Read-Only", "object-locked"], ["chevronsUp", "Scroll Page Up", ""], ["chevronsDown", "Scroll Page Down", ""], ["toTop", "Scroll to Top", ""], ["toBottom", "Scroll to Bottom", ""], ["chevronUp", "Jump to Previous Prompt", ""], ["chevronDown", "Jump to Next Prompt", ""]]
        }
    }

    Variant {
        name: "Panes: a split shows the side that gets the new pane. Each split direction has its own icon."

        IconTable {
            entries: [["panes", "Pane (the submenu)", "view-split-left-right"], ["paneRight", "Split Right", "view-split-left-right"], ["paneLeft", "Split Left", "view-split-left-right"], ["paneDown", "Split Down", "view-split-top-bottom"], ["paneUp", "Split Up", "view-split-top-bottom"], ["equalize", "Equalize Splits", "distribute-horizontal-equal"], ["zoomPane", "Zoom Pane", "zoom-fit-best"], ["edit", "Change Pane Title…", "document-edit"], ["folder", "Open File Manager Here", "system-file-manager"], ["broadcast", "Input to All Panes of the Tab", "edit-copy-path"], ["tabNew", "Move Pane to New Tab", "tab-new"], ["detach", "Move Pane to New Window", "window-new"], ["close", "Close Pane", "view-close"], ["closeOthers", "Close Other Panes", "view-close"], ["grid", "Pane Overview", ""], ["arrowLeft", "Focus Pane Left", ""], ["arrowRight", "Focus Pane Right", ""], ["arrowUp", "Focus Pane Above", ""], ["arrowDown", "Focus Pane Below", ""], ["swap", "Swap Pane Left, Right", ""], ["swapVertical", "Swap Pane Above, Below", ""], ["resizeH", "Resize Pane Left, Right", ""], ["resizeV", "Resize Pane Up, Down", ""], ["rotateCw", "Rotate Panes Clockwise", ""], ["rotateCcw", "Rotate Panes Counterclockwise", ""]]
        }
    }

    Variant {
        name: "Tabs: on the tab bar, the button for a new tab is the plus, and the button on a tab is the cross"

        IconTable {
            entries: [["tabs", "Tab (the submenu), Go to Tab 1 to 9", "tab-new"], ["tabNew", "New Tab", "tab-new, list-add"], ["edit", "Change Tab Title…", "document-edit"], ["drop", "Tab Color…", "color-management"], ["detach", "Detach Tab to New Window", "window-new"], ["arrowLeft", "Move Tab Left", "go-previous"], ["arrowRight", "Move Tab Right", "go-next"], ["close", "Close Tab", "tab-close, window-close"], ["closeOthers", "Close Other Tabs", "tab-close-other"], ["closeRight", "Close Tabs to the Right", "tab-close-other"], ["chevronRight", "Next Tab", ""], ["chevronLeft", "Previous Tab", ""], ["clock", "Last Used Tab", ""]]
        }
    }

    Variant {
        name: "Windows and sessions: a window connects to a session, so the icon of a session is a plug"

        IconTable {
            entries: [["window", "Window (the submenu)", "window-new"], ["windowNew", "New Window", "window-new"], ["edit", "Change Window Title…", "document-edit"], ["fullscreen", "Toggle Fullscreen", "view-fullscreen"], ["fontLarger", "Increase Font Size", "zoom-in"], ["fontSmaller", "Decrease Font Size", "zoom-out"], ["fontReset", "Reset Font Size", "zoom-original"], ["close", "Close Window", "window-close"], ["plug", "Session (the submenu)", "view-list-tree"], ["edit", "Rename Session…", "document-edit"], ["unplug", "Detach Session", "view-restore"], ["swap", "Switch Session…", "view-list-tree"], ["save", "Save Project…", ""], ["folder", "Switch Project…", ""]]
        }
    }

    Variant {
        name: "Notices, scripts and settings: the three notices of a pane had two icons, and each has its own now"

        IconTable {
            entries: [["bell", "Notify (the submenu)", "preferences-desktop-notification-bell"], ["flag", "Notify When the Next Command Finishes", "preferences-desktop-notification-bell"], ["activity", "Monitor for Activity", "preferences-desktop-notification"], ["hourglass", "Monitor for Silence", "preferences-desktop-notification"], ["commands", "Command Palette…", "system-run"], ["script", "Scripts (the submenu)", "dialog-scripts"], ["tune", "Config (the submenu)", "configure"], ["file", "Open Config File", "document-open"], ["sync", "Reload Config", "view-refresh"], ["palette", "Choose Theme…", "color-management"], ["package", "Packages…", "preferences-plugin"], ["layers", "Use Package Shaders…", ""], ["more", "Show Menu, Show Tab Menu", ""], ["keyboard", "End Script Key Mode", ""], ["close", "Cancel Overlay", ""]]
        }
    }

    Variant {
        name: "Marks and notifications: the marks were characters of the font. A program asks for a notification icon by name."

        IconTable {
            entries: [["chevronUp", "Find: the match before", "go-up"], ["chevronDown", "Find: the next match", "go-down"], ["close", "Find: close", "dialog-close"], ["check", "A command that is on, a task that is done", "✓"], ["close", "A task that failed", "✕"], ["chevronRight", "An entry that opens a submenu", "›"], ["error", "Notification: error", "dialog-error"], ["warning", "Notification: warning", "dialog-warning"], ["info", "Notification: info", "dialog-information"], ["help", "Notification: question, help", "dialog-question, help-contents"], ["folder", "Notification: file-manager", "system-file-manager"], ["activity", "Notification: system-monitor", "utilities-system-monitor"], ["edit", "Notification: text-editor", "accessories-text-editor"], ["afterglow", "The app", "org.phosphor_works.Afterglow"]]
        }
    }
}
