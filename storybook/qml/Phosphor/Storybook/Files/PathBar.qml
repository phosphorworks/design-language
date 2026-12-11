// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design
import Phosphor.Storybook.Apps

// The path of a panel of the file manager. The bar always shows the full path, from the place to
// the folder of the panel. The place is the icon at the start, and it opens the list of places.
//
// Each part of the path is a button that goes to that folder. The arrow after a part opens the
// list of the folders in it. When the path is wider than the bar, the parts in the middle go into
// the button with three dots. The first part and the last parts stay. `limit` is the number of parts
// that the bar shows.
//
// A press on the empty part of the bar changes the bar into a field with the path as text. All
// of the text is selected. Ctrl and L do the same, and so does a slash or a tilde that the user
// types in the panel. The field completes the name of a folder. Return goes to the path, and
// Escape shows the parts again.
//
// The user selects how the bar shows the path. With `always`, the bar is always the field with
// the path as text. Without it, the bar shows the parts, and a press opens the field. The menu of
// the bar and the list of commands change this setting.
//
// `path` is the list of the parts. A part is a name, or { text, icon } for a part with an icon,
// for example an archive. `text` is the path as the field shows it. `chip` names how the app
// reaches a server. `mode` is the state of the bar. "edit", "complete" and "error" are states of
// the field. "folders" is the list of an arrow, and "hidden" is the list of the three dots.
// "menu" is the menu of the bar, and "drop" is files above a part.
//
// `at` is the part that "folders" and "drop" are for. `items` is the list that "folders" and
// "complete" show, and `message` is the cause of "error".
Item {
    id: root

    property var path: []
    property string placeIcon: "home"
    property string text
    property string chip
    property string mode
    property int at: 0
    property var items: []
    property string message
    property int limit: 4
    property bool always: false

    signal placesRequested
    signal picked(int index)

    readonly property Item placeItem: place
    readonly property bool editing: always || ["edit", "complete", "error"].includes(mode)
    readonly property var _parts: path.map((entry, index) => Object.assign({
            "index": index
        }, typeof entry === "string" ? {
            "text": entry
        } : entry))
    // The path as text. With no `text`, the parts give it.
    readonly property string _text: text !== "" ? text : (({
                "home": "/home/",
                "disk": "/run/media/nlavender/",
                "network": "sftp://"
            })[placeIcon] ?? "/") + _parts.map(entry => entry.text).join("/")
    readonly property int _limit: Math.max(2, limit)
    readonly property bool _folded: _parts.length > _limit
    // The first part and the last parts stay. The parts between them are in the list of the dots.
    readonly property var _shown: _folded ? [_parts[0]].concat(_parts.slice(_parts.length - (_limit - 1))) : _parts
    readonly property var _hidden: _folded ? _parts.slice(1, _parts.length - (_limit - 1)) : []
    implicitHeight: Metrics.controlHeight

    // One part of the path, or the arrow after it.
    component Step: T.AbstractButton {
        id: step

        property string iconName
        property bool strong: false
        property bool lit: false

        implicitWidth: label.implicitWidth + (glyph.visible ? glyph.width + Metrics.space4 : 0) + 2 * Metrics.space6
        implicitHeight: Metrics.targetMin
        hoverEnabled: true
        scale: down ? Metrics.pressScaleSmall : 1

        Behavior on scale {
            SnapSpring {
                epsilon: 0.002
            }
        }

        Accessible.role: Accessible.Button
        Accessible.name: text

        background: Rectangle {
            radius: Metrics.radiusInner
            color: step.lit ? Theme.selected : step.hovered ? Theme.hover : "transparent"
            border.width: step.lit ? Metrics.lineWidth : 0
            border.color: Theme.focus

            Behavior on color {
                Tint {}
            }

            FocusRing {
                target: step
                around: parent.radius
            }
        }

        contentItem: Item {
            Icon {
                id: glyph

                x: Metrics.space6
                anchors.verticalCenter: parent.verticalCenter
                visible: step.iconName !== ""
                name: step.iconName
                size: Metrics.iconSmall
                color: step.strong ? Theme.text : Theme.muted
            }

            Text {
                id: label

                x: Metrics.space6 + (glyph.visible ? glyph.width + Metrics.space4 : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: step.text
                color: step.strong ? Theme.text : Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: step.strong ? Metrics.weightStrong : Metrics.weightBody
            }
        }
    }

    Row {
        id: steps

        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        IconButton {
            id: place

            anchors.verticalCenter: parent.verticalCenter
            iconName: root.placeIcon
            text: "Places"
            color: Theme.text
            onClicked: root.placesRequested()
        }

        Chip {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.chip !== "" && !root.editing
            text: root.chip
        }

        Repeater {
            model: root.editing ? [] : root._shown

            Row {
                id: part

                required property int index
                required property var modelData
                readonly property bool last: modelData.index === root._parts.length - 1
                readonly property bool open: root.mode === "folders" && root.at === modelData.index - 1

                anchors.verticalCenter: parent.verticalCenter

                // In a long path, the first part has its arrow and then the button with three dots.
                // That button has the parts that the bar does not show.
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root._folded && part.index === 1

                    // The arrow of the first part, which is before the dots.
                    IconButton {
                        readonly property bool open: root.mode === "folders" && root.at === 0

                        anchors.verticalCenter: parent.verticalCenter
                        implicitWidth: Metrics.targetMin
                        iconName: open ? "chevronDown" : "chevronRight"
                        text: "Folders in " + root._parts[0].text
                        color: open ? Theme.accent : Theme.muted

                        TerminalMenu {
                            y: parent.height + Metrics.space6
                            visible: parent.open
                            entries: root.items.map(name => ({
                                        "text": name,
                                        "icon": "folder",
                                        "checked": name === root._parts[1].text ? true : undefined
                                    }))
                        }
                    }

                    IconButton {
                        id: dots

                        anchors.verticalCenter: parent.verticalCenter
                        iconName: "more"
                        text: "Parts of the path that the bar does not show"
                        color: root.mode === "hidden" ? Theme.accent : Theme.muted

                        // The parts that the bar does not show, from the place down.
                        TerminalMenu {
                            y: parent.height + Metrics.space6
                            visible: root.mode === "hidden"
                            entries: root._hidden.map(entry => ({
                                        "text": entry.text,
                                        "icon": "folder"
                                    }))
                        }
                    }
                }

                // The arrow before a part lists the folders of the part before it.
                IconButton {
                    id: arrow

                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Metrics.targetMin
                    iconName: part.open ? "chevronDown" : "chevronRight"
                    text: "Folders in " + (part.modelData.index === 0 ? "the place" : root._parts[part.modelData.index - 1].text)
                    color: part.open ? Theme.accent : Theme.muted

                    // The folders in the part before the arrow. The check is on the folder of
                    // the path.
                    TerminalMenu {
                        y: parent.height + Metrics.space6
                        visible: part.open
                        entries: root.items.map(name => ({
                                    "text": name,
                                    "icon": "folder",
                                    "checked": name === part.modelData.text ? true : undefined
                                }))
                    }
                }

                Step {
                    anchors.verticalCenter: parent.verticalCenter
                    text: part.modelData.text
                    iconName: part.modelData.icon ?? ""
                    strong: part.last
                    lit: root.mode === "drop" && root.at === part.modelData.index
                    onClicked: root.picked(part.modelData.index)
                }
            }
        }
    }

    // The path as text. All of the text is selected, so the first key replaces it.
    TextField {
        id: field

        anchors.left: steps.right
        anchors.leftMargin: Metrics.space4
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: Metrics.controlHeight
        visible: root.editing
        text: root._text
        font.family: Metrics.fontMono
        font.pixelSize: Metrics.textLabel
        persistentSelection: true
        Accessible.name: "Path of the panel"
        Component.onCompleted: {
            if (root.mode === "edit")
                selectAll();
        }

        // The edge of the field that has the keyboard, or of a path that the app cannot open.
        Rectangle {
            anchors.fill: parent
            visible: ["edit", "complete", "error"].includes(root.mode)
            radius: Metrics.radiusControl + 2
            color: "transparent"
            border.width: Metrics.lineWidth
            border.color: root.mode === "error" ? Theme.danger : Theme.focus
        }
    }

    // The folders that complete the text, or the cause of an error.
    TerminalMenu {
        x: field.x
        y: parent.height + Metrics.space4
        visible: root.mode === "complete"
        entries: root.items.map((name, index) => ({
                    "text": name,
                    "icon": "folder",
                    "current": index === 0
                }))
    }

    Rectangle {
        x: field.x
        y: parent.height + Metrics.space4
        visible: root.mode === "error"
        width: cause.width + 2 * Metrics.space12
        height: Metrics.controlHeight + Metrics.space4
        radius: Metrics.radiusControl
        color: Theme.card
        border.width: Metrics.lineWidth
        border.color: Theme.line

        Accessible.role: Accessible.AlertMessage
        Accessible.name: causeText.text

        Row {
            id: cause

            x: Metrics.space12
            anchors.verticalCenter: parent.verticalCenter
            spacing: Metrics.space8

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "error"
                size: Metrics.iconSmall
                color: Theme.danger
            }

            Text {
                id: causeText

                anchors.verticalCenter: parent.verticalCenter
                text: root.message
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textLabel
            }
        }
    }

    // The menu of the bar.
    TerminalMenu {
        x: Math.max(0, parent.width - width - Metrics.space20 * 2)
        y: parent.height - Metrics.space4
        visible: root.mode === "menu"
        entries: [
            {
                "text": "Copy the path",
                "icon": "copy"
            },
            {
                "text": "Paste a path and go",
                "icon": "paste"
            },
            {
                "text": "Edit the path",
                "icon": "edit",
                "keys": ["Ctrl", "L"]
            },
            {
                "text": "Show the path as text",
                "icon": "text",
                "checked": root.always
            },
            {
                "line": true
            },
            {
                "text": "Open in a new tab",
                "icon": "tabNew"
            },
            {
                "text": "Open in the other panel",
                "icon": "swap"
            },
            {
                "text": "Open a terminal here",
                "icon": "terminal"
            }
        ]
    }

    // What a drop on the lit part does.
    Chip {
        x: steps.x + steps.width + Metrics.space8
        anchors.verticalCenter: parent.verticalCenter
        visible: root.mode === "drop"
        tone: "accent"
        text: "Copy 3 items to " + (root._parts[root.at] ?? ({})).text
    }
}
