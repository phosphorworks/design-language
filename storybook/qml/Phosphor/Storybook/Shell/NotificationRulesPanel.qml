// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T
import Phosphor.Design

// Rules for notifications of each app. Opens from the notification drawer as a sub-view, or sits
// inside a settings page with `canGoBack` off. Each rule controls popup suppression and popup
// duration, matching the contract of `ToastHost.rules.evaluate(toast)`.
Column {
    id: root

    property bool canGoBack: true
    // "list" shows the rules list and inline editor. "add" opens the app picker.
    property string mode: "list"
    // The app name with an open inline editor. Empty closes each card.
    property string editing: ""
    property bool showSearch: false
    property alias filterQuery: filterField.text
    property alias addQuery: addField.text

    // Each rule: { app, appId, icon, tone, suppress, timeout }.
    // timeout: -1 uses the default expiry, 0 stays until dismissed, positive values are milliseconds.
    property var rules: [
        {
            "app": "Discord",
            "appId": "discord",
            "icon": "chat",
            "tone": "purple",
            "suppress": true,
            "timeout": -1
        },
        {
            "app": "Build runner",
            "appId": "org.phosphor.BuildRunner",
            "icon": "terminal",
            "tone": "blue",
            "suppress": false,
            "timeout": 3000
        },
        {
            "app": "Calendar",
            "appId": "org.gnome.Calendar",
            "icon": "calendar",
            "tone": "green",
            "suppress": false,
            "timeout": 0
        },
        {
            "app": "Slack",
            "appId": "slack",
            "icon": "tray",
            "tone": "blue",
            "suppress": false,
            "timeout": -1
        }
    ]

    // Apps that sent notifications recently and can take a rule with one press.
    property var recentApps: [
        {
            "app": "Firefox",
            "appId": "firefox",
            "icon": "globe",
            "tone": "blue"
        },
        {
            "app": "Afterglow",
            "appId": "org.phosphor.Afterglow",
            "icon": "terminal",
            "tone": "purple"
        },
        {
            "app": "Files",
            "appId": "org.phosphor.Files",
            "icon": "folder",
            "tone": "blue"
        },
        {
            "app": "Music",
            "appId": "org.gnome.Music",
            "icon": "music",
            "tone": "purple"
        },
        {
            "app": "Backup",
            "appId": "org.phosphor.Backup",
            "icon": "disk",
            "tone": "amber"
        }
    ]

    signal back
    signal ruleChanged(string app, bool suppress, int timeout)
    signal ruleRemoved(string app)
    signal ruleAdded(string app)

    readonly property real _inner: width - 2 * Metrics.pad
    readonly property var _filteredRules: {
        const term = filterQuery.trim().toLowerCase();
        if (term === "")
            return rules;
        return rules.filter(item => item && ((item.app ?? "").toLowerCase().includes(term) || (item.appId ?? "").toLowerCase().includes(term)));
    }
    readonly property var _availableRecent: {
        const term = addQuery.trim().toLowerCase();
        return recentApps.filter(candidate => {
            if (!candidate || !(candidate.app ?? ""))
                return false;
            if (rules.some(rule => _sameApp(rule, candidate)))
                return false;
            if (term === "")
                return true;
            return candidate.app.toLowerCase().includes(term) || (candidate.appId ?? "").toLowerCase().includes(term);
        });
    }
    readonly property bool _canAddCustom: {
        const trimmed = addQuery.trim();
        if (trimmed === "")
            return false;
        const probe = {
            "app": trimmed,
            "appId": trimmed
        };
        if (rules.some(rule => _sameApp(rule, probe)))
            return false;
        if (_availableRecent.some(item => _sameApp(item, probe)))
            return false;
        return true;
    }

    function _sameApp(a: var, b: var): bool {
        if (!a || !b)
            return false;
        const aApp = (a.app ?? "").trim().toLowerCase();
        const bApp = (b.app ?? "").trim().toLowerCase();
        const aId = (a.appId ?? "").trim().toLowerCase();
        const bId = (b.appId ?? "").trim().toLowerCase();
        if (aApp !== "" && (aApp === bApp || (bId !== "" && aApp === bId)))
            return true;
        if (aId !== "" && (aId === bId || (bApp !== "" && aId === bApp)))
            return true;
        return false;
    }

    function _toneColor(name: string): color {
        return Theme[name] ?? Theme.accent;
    }

    function _summary(rule: var): string {
        if (!rule)
            return "Default";
        if (rule.suppress)
            return "Silent · History only";
        if (rule.timeout === 0)
            return "Popup · Stay on screen";
        if (rule.timeout > 0)
            return "Popup · " + Math.round(rule.timeout / 1000) + " s";
        return "Default";
    }

    function _setRule(appName: string, suppress: bool, timeout: int) {
        const next = [];
        for (let i = 0; i < rules.length; ++i) {
            const item = rules[i];
            if (item && item.app === appName) {
                next.push({
                    "app": item.app,
                    "appId": item.appId ?? "",
                    "icon": item.icon ?? "bell",
                    "tone": item.tone ?? "blue",
                    "suppress": suppress,
                    "timeout": timeout
                });
            } else {
                next.push(item);
            }
        }
        rules = next;
        ruleChanged(appName, suppress, timeout);
    }

    function _removeRule(appName: string) {
        rules = rules.filter(item => item && item.app !== appName);
        if (editing === appName)
            editing = "";
        if (rules.length === 0)
            filterQuery = "";
        ruleRemoved(appName);
    }

    function _addRule(candidate: var) {
        if (!candidate || !(candidate.app ?? "").trim())
            return;
        if (rules.some(item => _sameApp(item, candidate)))
            return;
        const entry = {
            "app": candidate.app.trim(),
            "appId": (candidate.appId ?? "").trim(),
            "icon": candidate.icon ?? "bell",
            "tone": candidate.tone ?? "blue",
            "suppress": false,
            "timeout": -1
        };
        rules = [entry].concat(rules);
        editing = entry.app;
        filterQuery = "";
        addQuery = "";
        mode = "list";
        ruleAdded(entry.app);
    }

    function _addCustom(rawName: string) {
        const trimmed = rawName.trim();
        if (trimmed === "")
            return;
        _addRule({
            "app": trimmed,
            "appId": trimmed,
            "icon": "bell",
            "tone": "blue"
        });
    }

    width: 344
    padding: Metrics.pad
    topPadding: Metrics.space8
    spacing: Metrics.gap

    Column {
        id: listView

        width: root._inner
        spacing: Metrics.gap
        visible: root.mode === "list"

        PanelHeader {
            width: parent.width
            canGoBack: root.canGoBack
            text: "Notification rules"
            onBack: root.back()

            IconButton {
                visible: root.rules.length > 0
                iconName: "plus"
                text: "Add rule"
                onClicked: {
                    root.editing = "";
                    root.addQuery = "";
                    root.mode = "add";
                }
            }
        }

        SearchField {
            id: filterField

            width: parent.width
            visible: root.rules.length > 0 && (root.showSearch || root.rules.length > 5 || text !== "")
            placeholderText: "Filter apps"
        }

        Repeater {
            model: root._filteredRules

            Rectangle {
                id: card

                required property var modelData
                readonly property var _rule: modelData ?? ({})
                readonly property string _app: _rule.app ?? ""
                readonly property bool _suppress: Boolean(_rule.suppress)
                readonly property int _timeout: _rule.timeout ?? -1
                readonly property bool open: _app !== "" && root.editing === _app
                readonly property color toneColor: root._toneColor(_rule.tone ?? "")

                width: listView.width
                implicitHeight: cardColumn.implicitHeight + 2 * Metrics.space10
                radius: Metrics.radiusCard
                color: Theme.card
                border.width: open ? Metrics.lineWidth : 0
                border.color: Theme.line

                Column {
                    id: cardColumn

                    x: Metrics.pad
                    y: Metrics.space10
                    width: parent.width - 2 * Metrics.pad
                    spacing: Metrics.space10

                    Item {
                        id: cardHeader

                        width: parent.width
                        height: Math.max(Metrics.listRowHeight - Metrics.space8, Metrics.space32, textColumn.implicitHeight)

                        T.AbstractButton {
                            id: rowButton

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: if (card._app !== "")
                                root.editing = card.open ? "" : card._app

                            Accessible.role: Accessible.Button
                            Accessible.name: card._app
                            Accessible.description: card.open ? "Open" : "Closed"

                            contentItem: Item {
                                Rectangle {
                                    id: badge

                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Metrics.space32
                                    height: Metrics.space32
                                    radius: Metrics.radiusControl
                                    color: card._suppress ? Theme.track : Theme.tint(card.toneColor, 0.18)

                                    Behavior on color {
                                        enabled: !Session.capture

                                        Tint {}
                                    }

                                    Icon {
                                        anchors.centerIn: parent
                                        name: card._rule.icon ?? "bell"
                                        size: Metrics.iconSize
                                        color: card._suppress ? Theme.muted : card.toneColor
                                    }
                                }

                                Column {
                                    id: textColumn

                                    anchors.left: badge.right
                                    anchors.leftMargin: Metrics.space10
                                    anchors.right: parent.right
                                    anchors.rightMargin: popupSwitch.width + chevron.width + 2 * Metrics.space8
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: Metrics.space2

                                    Text {
                                        width: parent.width
                                        text: card._app
                                        textFormat: Text.PlainText
                                        elide: Text.ElideRight
                                        color: Theme.text
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textBody
                                        font.weight: Metrics.weightStrong
                                    }

                                    Text {
                                        width: parent.width
                                        text: root._summary(card._rule)
                                        textFormat: Text.PlainText
                                        elide: Text.ElideRight
                                        color: Theme.muted
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textLabel
                                        font.weight: Metrics.weightBody
                                    }
                                }

                                Icon {
                                    id: chevron

                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "chevronRight"
                                    size: Metrics.iconSmall
                                    color: rowButton.hovered ? Theme.text : Theme.muted
                                    rotation: card.open ? 90 : 0

                                    Behavior on rotation {
                                        enabled: !Session.capture

                                        SnapSpring {}
                                    }
                                }
                            }

                            background: Rectangle {
                                anchors.fill: parent
                                anchors.margins: -Metrics.space4
                                radius: Metrics.radiusControl
                                color: rowButton.hovered ? Theme.hover : "transparent"

                                Behavior on color {
                                    enabled: !Session.capture

                                    Tint {}
                                }

                                FocusRing {
                                    target: rowButton
                                    around: parent.radius
                                }
                            }
                        }

                        Switch {
                            id: popupSwitch

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.iconSmall + Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            checked: !card._suppress
                            onToggled: if (card._app !== "")
                                root._setRule(card._app, !checked, card._timeout)

                            Accessible.name: card._app + " popups"
                        }
                    }

                    Loader {
                        id: editorLoader

                        width: parent.width
                        active: card.open
                        visible: active

                        sourceComponent: Column {
                            width: cardColumn.width
                            spacing: Metrics.space10

                            Rectangle {
                                width: parent.width
                                height: Metrics.lineWidth
                                color: Theme.line
                            }

                            Column {
                                width: parent.width
                                spacing: Metrics.space6

                                Text {
                                    text: "Delivery"
                                    color: Theme.muted
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightBody
                                }

                                Segmented {
                                    label: "Delivery"
                                    options: [
                                        {
                                            "value": false,
                                            "text": "Show popup"
                                        },
                                        {
                                            "value": true,
                                            "text": "Silent (history only)"
                                        }
                                    ]
                                    value: card._suppress
                                    onPicked: value => {
                                        if (card._app !== "")
                                            root._setRule(card._app, value, card._timeout);
                                    }
                                }
                            }

                            Column {
                                width: parent.width
                                spacing: Metrics.space6
                                enabled: !card._suppress
                                opacity: enabled ? 1 : Theme.disabled

                                Behavior on opacity {
                                    enabled: !Session.capture

                                    Fade {}
                                }

                                Text {
                                    text: "Duration"
                                    color: Theme.muted
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textLabel
                                    font.weight: Metrics.weightBody
                                }

                                Segmented {
                                    enabled: !card._suppress
                                    label: "Duration"
                                    options: [
                                        {
                                            "value": -1,
                                            "text": "Default"
                                        },
                                        {
                                            "value": 3000,
                                            "text": "3 s"
                                        },
                                        {
                                            "value": 5000,
                                            "text": "5 s"
                                        },
                                        {
                                            "value": 10000,
                                            "text": "10 s"
                                        },
                                        {
                                            "value": 0,
                                            "text": "Stay"
                                        }
                                    ]
                                    value: card._timeout
                                    onPicked: value => {
                                        if (card._app !== "")
                                            root._setRule(card._app, card._suppress, value);
                                    }
                                }
                            }

                            Item {
                                width: parent.width
                                height: Math.max(removeButton.implicitHeight, doneButton.implicitHeight)

                                Button {
                                    id: removeButton

                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    flat: true
                                    text: "Remove rule"
                                    onClicked: if (card._app !== "")
                                        root._removeRule(card._app)
                                }

                                Button {
                                    id: doneButton

                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    highlighted: true
                                    text: "Done"
                                    onClicked: root.editing = ""
                                }
                            }
                        }
                    }
                }
            }
        }

        // Empty list: a calm bell icon and the one action that adds a rule.
        Column {
            width: parent.width
            topPadding: Metrics.space16
            bottomPadding: Metrics.space16
            spacing: Metrics.space12
            visible: root.rules.length === 0

            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "bell"
                size: Metrics.iconLarge
                color: Theme.muted
                opacity: 0.5
            }

            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Add rule"
                onClicked: {
                    root.addQuery = "";
                    root.mode = "add";
                }
            }
        }

        // Filter found no matching rules.
        Item {
            width: parent.width
            height: Metrics.rowHeight + Metrics.space16
            visible: root.rules.length > 0 && root._filteredRules.length === 0

            Icon {
                anchors.centerIn: parent
                name: "search"
                size: Metrics.iconLarge
                color: Theme.muted
                opacity: 0.5
            }
        }
    }

    Column {
        id: addView

        width: root._inner
        spacing: Metrics.gap
        visible: root.mode === "add"

        PanelHeader {
            width: parent.width
            canGoBack: true
            text: "Add rule"
            onBack: {
                root.addQuery = "";
                root.mode = "list";
            }
        }

        SearchField {
            id: addField

            width: parent.width
            placeholderText: "App name or desktop ID"
            onAccepted: {
                if (root._canAddCustom)
                    root._addCustom(text);
                else if (root._availableRecent.length > 0)
                    root._addRule(root._availableRecent[0]);
            }
        }

        // One-click card for a typed app name or desktop ID.
        Rectangle {
            width: parent.width
            implicitHeight: customRow.implicitHeight + 2 * Metrics.space10
            radius: Metrics.radiusCard
            color: Theme.card
            visible: root._canAddCustom

            Item {
                id: customRow

                x: Metrics.pad
                y: Metrics.space10
                width: parent.width - 2 * Metrics.pad
                implicitHeight: Math.max(Metrics.space32, customAddButton.implicitHeight)

                Rectangle {
                    id: customBadge

                    anchors.verticalCenter: parent.verticalCenter
                    width: Metrics.space32
                    height: Metrics.space32
                    radius: Metrics.radiusControl
                    color: Theme.tint(Theme.accent, 0.18)

                    Icon {
                        anchors.centerIn: parent
                        name: "bell"
                        size: Metrics.iconSize
                        color: Theme.accent
                    }
                }

                Text {
                    anchors.left: customBadge.right
                    anchors.leftMargin: Metrics.space10
                    anchors.right: customAddButton.left
                    anchors.rightMargin: Metrics.space8
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.addQuery.trim()
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textBody
                    font.weight: Metrics.weightStrong
                }

                Button {
                    id: customAddButton

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    highlighted: true
                    text: "Add"
                    onClicked: root._addCustom(root.addQuery)
                }
            }
        }

        Text {
            x: Metrics.padRow
            visible: root._availableRecent.length > 0
            text: "Recent apps"
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textCaption
            font.weight: Metrics.weightBody
        }

        Column {
            width: parent.width
            spacing: Metrics.space2
            visible: root._availableRecent.length > 0

            Repeater {
                model: root._availableRecent

                T.AbstractButton {
                    id: candidateRow

                    required property var modelData
                    readonly property var _entry: modelData ?? ({})
                    readonly property string _app: _entry.app ?? ""
                    readonly property color toneColor: root._toneColor(_entry.tone ?? "")

                    width: addView.width
                    implicitHeight: Metrics.listRowHeight
                    hoverEnabled: true
                    onClicked: if (_app !== "")
                        root._addRule(_entry)

                    Accessible.role: Accessible.Button
                    Accessible.name: "Add " + _app

                    contentItem: Item {
                        Rectangle {
                            id: candidateBadge

                            x: Metrics.padRow
                            anchors.verticalCenter: parent.verticalCenter
                            width: Metrics.targetMin
                            height: Metrics.targetMin
                            radius: Metrics.radiusInner
                            color: Theme.tint(candidateRow.toneColor, 0.18)

                            Icon {
                                anchors.centerIn: parent
                                name: candidateRow._entry.icon ?? "bell"
                                size: Metrics.iconSmall
                                color: candidateRow.toneColor
                            }
                        }

                        Text {
                            anchors.left: candidateBadge.right
                            anchors.leftMargin: Metrics.space10
                            anchors.right: addGlyph.left
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            text: candidateRow._app
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: Theme.text
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textRow
                            font.weight: Metrics.weightBody
                        }

                        Icon {
                            id: addGlyph

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.padRow
                            anchors.verticalCenter: parent.verticalCenter
                            name: "plus"
                            size: Metrics.iconSmall
                            color: candidateRow.hovered ? Theme.text : Theme.muted
                        }
                    }

                    background: Rectangle {
                        radius: Metrics.radiusControl
                        color: candidateRow.hovered ? Theme.hover : "transparent"

                        Behavior on color {
                            enabled: !Session.capture

                            Tint {}
                        }

                        FocusRing {
                            target: candidateRow
                            around: parent.radius
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: Metrics.rowHeight + Metrics.space16
            visible: root._availableRecent.length === 0 && !root._canAddCustom

            Icon {
                anchors.centerIn: parent
                name: "check"
                size: Metrics.iconLarge
                color: Theme.muted
                opacity: 0.5
            }
        }
    }
}
