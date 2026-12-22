// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// A place for one widget in a layout. The layout gives the id of the widget, and the registry
// gives the file. A layout never names the file of a widget.
//
// `place` is "bar" for a slot on the bar and "free" for each other slot. `form` selects a form
// of the widget, for example "list" for the account. With `stretch`, the widget gets the width of
// the slot. Without it, the slot gets the size of the widget. A widget with an id that is not in
// the registry leaves the slot empty, and the rest of the layout stays.
//
//   GreeterSlot { widget: "clock"; greeter: layout.greeter }
Item {
    id: slot

    property string widget
    property GreeterModel greeter
    property string place: "free"
    property string form
    property bool stretch: false
    readonly property Item item: loader.item
    readonly property bool empty: loader.status !== Loader.Ready

    function _load() {
        const entry = GreeterRegistry.widget(widget);
        if (!entry || !greeter) {
            loader.source = "";
            return;
        }
        loader.setSource(entry.source, {
            "greeter": greeter,
            "place": place,
            "form": form
        });
    }

    implicitWidth: loader.item ? loader.item.implicitWidth : 0
    implicitHeight: loader.item ? loader.item.implicitHeight : 0
    onWidgetChanged: _load()
    onGreeterChanged: _load()
    onFormChanged: if (loader.item)
        loader.item.form = form
    onPlaceChanged: if (loader.item)
        loader.item.place = place

    Loader {
        id: loader

        anchors.verticalCenter: slot.place === "bar" ? parent.verticalCenter : undefined
    }

    Binding {
        target: loader.item
        property: "width"
        when: slot.stretch && loader.item !== null
        value: slot.width
    }
}
