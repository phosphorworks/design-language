// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The launcher: one field, one row of filters, and the items that match. The panel has no title and
// no hint line. The list becomes shorter while the user types, and the panel follows it.
//
// With no text in the field, the list has the apps that the user pinned and then the windows of
// the workspace. A window and an action have their kind at the right of the row, so one list holds
// the three kinds. `pinned` and `windows` are the two parts of the start list. `filter` shows only
// one kind, and "emoji" opens the grid of the emoji provider.
Item {
    id: root

    property alias query: field.text
    property int index: 0
    property string filter: "all" // all, apps, windows, emoji
    property var apps: [
        {
            "icon": "terminal",
            "name": "Afterglow"
        },
        {
            "icon": "globe",
            "name": "Firefox"
        },
        {
            "icon": "folder",
            "name": "Files"
        },
        {
            "icon": "edit",
            "name": "Kate"
        },
        {
            "icon": "tune",
            "name": "Facet"
        },
        {
            "icon": "zones",
            "name": "Layout editor"
        },
        {
            "icon": "music",
            "name": "Music"
        },
        {
            "icon": "chat",
            "name": "Messages"
        }
    ]
    property var pinned: ["Afterglow", "Firefox", "Files"]
    property var windows: [
        {
            "icon": "edit",
            "name": "Shell.qml",
            "kind": "Window"
        },
        {
            "icon": "globe",
            "name": "Phosphor design language",
            "kind": "Window"
        }
    ]
    property var actions: [
        {
            "icon": "lock",
            "name": "Lock the screen",
            "kind": "Action"
        },
        {
            "icon": "tune",
            "name": "Float the window",
            "kind": "Action"
        }
    ]
    readonly property var matches: {
        const wanted = query.trim().toLowerCase();
        const kinds = {
            "all": wanted === "" ? apps.filter(app => pinned.includes(app.name)).concat(windows) : apps.concat(windows, actions),
            "apps": apps,
            "windows": windows
        };
        return (kinds[filter] ?? []).filter(item => item.name.toLowerCase().includes(wanted)).slice(0, 6);
    }

    signal launched(string name)

    function takeFocus() {
        if (emoji.item)
            emoji.item.takeFocus();
        else
            field.forceActiveFocus();
    }

    // The launcher starts with no text and with all kinds each time that it opens.
    function reset() {
        filter = "all";
        query = "";
        index = 0;
    }

    function _leaveEmoji(provider: string, text: string) {
        query = text;
        index = 0;
        filter = provider;
        takeFocus();
    }

    function _step(by: int) {
        index = Math.max(0, Math.min(matches.length - 1, index + by));
    }

    function _launch() {
        if (index >= 0 && index < matches.length)
            launched(matches[index].name);
    }

    width: 432
    height: implicitHeight
    implicitHeight: emoji.item ? emoji.item.implicitHeight : body.implicitHeight + Metrics.space8 + Metrics.pad

    // The emoji provider has the same field and the same row of filters.
    Loader {
        id: emoji

        // The filter or a colon before the text opens the grid. The text goes with it.
        active: root.filter === "emoji"

        onLoaded: {
            item.query = root.query;
            if (field.activeFocus)
                item.takeFocus();
        }

        sourceComponent: LauncherEmojiPanel {
            onProviderChanged: if (provider !== "emoji")
                Qt.callLater(root._leaveEmoji, provider, query)
        }
    }

    Column {
        id: body

        visible: !emoji.active
        x: Metrics.pad
        y: Metrics.space8
        width: root.width - 2 * Metrics.pad
        spacing: Metrics.gap

        SearchField {
            id: field

            width: parent.width
            placeholderText: "Search"
            onTextEdited: {
                root.index = 0;
                if (text.startsWith(":"))
                    root.filter = "emoji";
            }
            Keys.onDownPressed: root._step(1)
            Keys.onUpPressed: root._step(-1)
            Keys.onReturnPressed: root._launch()
            Keys.onEnterPressed: root._launch()
        }

        LauncherFilters {
            width: parent.width
            value: root.filter
            onPicked: value => {
                root.filter = value;
                root.index = 0;
                // The press gave the focus to the filter.
                root.takeFocus();
            }
        }

        Column {
            width: parent.width
            visible: root.matches.length > 0

            Repeater {
                model: root.matches

                LauncherRow {
                    required property int index
                    required property var modelData

                    width: body.width
                    entry: ({
                            "icon": modelData.icon,
                            "name": modelData.name,
                            "detail": modelData.kind ?? ""
                        })
                    isCurrent: index === root.index
                    onHoveredChanged: if (hovered)
                        root.index = index
                    onClicked: root.launched(modelData.name)
                }
            }
        }

        // A search with no result is an icon.
        Item {
            width: parent.width
            height: 2 * Metrics.listRowHeight
            visible: root.matches.length === 0 && root.query.trim() !== ""

            Icon {
                anchors.centerIn: parent
                name: "search"
                size: Metrics.iconLarge
                color: Theme.muted
                Accessible.role: Accessible.StaticText
                Accessible.name: "No match"
            }
        }
    }
}
