// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The registries of Lanthorn, the greeter of the suite, as a mockup: one for the widgets and one for the layouts. The
// real greeter has a typed factory registry for each, as the bar of the shell has.
//
// A widget is one part of the login screen: the clock, the account, a control of the bar. A
// layout is a QML file that puts widgets on the screen by their id (GreeterSlot). It never names
// the file of a widget. Thus a mod can replace a widget and keep the layout, or replace the
// layout and keep the widgets.
//
// An entry of `widgets` has `name`, `source`, `places` and `panel`. `places` tells where the
// widget can go: "bar", "free" or the two. `panel` is true for a widget that opens a panel.
//
// An entry of `layouts` has `name` and `source`. `minimum` is the smallest screen that the layout
// fits. `fails` is true for a mod that does not load. The mockup does not load such a file,
// because a QML error fails the test of the stories.
QtObject {
    property var widgets: ({})
    property var layouts: ({})

    // The ids in the sequence of their registration.
    readonly property list<string> widgetIds: Object.keys(widgets)
    readonly property list<string> layoutIds: Object.keys(layouts)

    function registerWidget(id: string, entry: var) {
        const next = Object.assign({}, widgets);
        next[id] = entry;
        widgets = next;
    }

    function registerLayout(id: string, entry: var) {
        const next = Object.assign({}, layouts);
        next[id] = entry;
        layouts = next;
    }

    function widget(id: string): var {
        return widgets[id] ?? null;
    }

    function layout(id: string): var {
        return layouts[id] ?? null;
    }

    // The widgets and the layouts of the greeter itself. A mod registers its own in the same way.
    Component.onCompleted: {
        const builtIn = [["clock", "Clock", "ClockWidget", ["free", "bar"], false], ["user", "Account", "UserWidget", ["free"], false], ["host", "Computer", "HostWidget", ["bar", "free"], false], ["status", "Status", "StatusWidget", ["bar", "free"], false], ["keyboard", "Keyboard layout", "KeyboardWidget", ["bar"], true], ["access", "Accessibility", "AccessWidget", ["bar"], true], ["session", "Session", "SessionWidget", ["bar"], true], ["power", "Power", "PowerWidget", ["bar"], true]];
        const found = {};
        for (const [id, name, file, places, panel] of builtIn)
            found[id] = {
                "name": name,
                "source": Qt.resolvedUrl("widgets/" + file + ".qml"),
                "places": places,
                "panel": panel
            };
        widgets = found;
        layouts = {
            "centered": {
                "name": "Centered",
                "source": Qt.resolvedUrl("layouts/Centered.qml"),
                "fails": false
            },
            "side": {
                "name": "Side panel",
                "source": Qt.resolvedUrl("layouts/Side.qml"),
                "minimum": Qt.size(720, 520),
                "fails": false
            },
            "minimal": {
                "name": "Minimal",
                "source": Qt.resolvedUrl("layouts/Minimal.qml"),
                "minimum": Qt.size(560, 420),
                "fails": false
            },
            // A sample mod with an error in its file.
            "tide": {
                "name": "Tide",
                "source": "",
                "fails": true
            }
        };
    }
}
