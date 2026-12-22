// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Greeter

// The widgets that the greeter registers. A layout puts a widget on the screen by its id. A mod
// can register a widget with a new id or replace one of these. Each variant shows one widget in
// a slot. A widget of the bar opens its panel only on a screen.
Story {
    id: story

    GreeterModel {
        id: greeterModel

        users: GreeterSamples.users
        animated: !Session.capture
    }

    Repeater {
        model: GreeterRegistry.widgetIds

        Variant {
            id: variant

            required property string modelData
            readonly property var entry: GreeterRegistry.widget(modelData)

            name: "\"" + modelData + "\": " + entry.name + ". Places: " + entry.places.join(", ") + (entry.panel ? ". It has a panel." : ".")
            surface: true

            GreeterSlot {
                widget: variant.modelData
                place: variant.entry.places[0]
                greeter: greeterModel
            }
        }
    }

    Variant {
        name: "\"clock\" on the bar"
        surface: true

        GreeterSlot {
            widget: "clock"
            place: "bar"
            greeter: greeterModel
        }
    }

    Variant {
        name: "\"user\" in the form \"list\""
        surface: true

        GreeterSlot {
            widget: "user"
            form: "list"
            greeter: greeterModel
        }
    }
}
