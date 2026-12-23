// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The builder of a settings page that has only rows. A page calls `page()`, then one function for each section and
// each row, in the order of the page. `sections` is the result, and PzSettingsPage shows it.
//
// The last argument of each function is optional. A row can have:
//   disabled     true for a row that does not apply now
//   modified     true for a value that is not the default
//   changed      the value, or `changedKeys` the shortcut, that the "changed" state shows
//   changedFor   one more state that shows the changed value
//   keys         a shortcut after the control
//   action       the text of a button after the control
//   off          true for a slider that shows Off at zero
//   first        the options of one more list before the control
// A section can have:
//   toggle   the state of the switch in its heading
//   monitor  true for a section that has values for each monitor
//   module   the module that must be in the window
//   source   the name of the app or the page that the section comes from
//   variant  the state of the page that shows the section
QtObject {
    function page(): var {
        const sections = [];
        const add = (kind, text, spec, more) => {
            sections[sections.length - 1].rows.push(Object.assign({
                "kind": kind,
                "text": text
            }, spec, more));
        };
        return {
            "sections": sections,
            "section": (text, more) => sections.push(Object.assign({
                    "text": text,
                    "rows": []
                }, more)),
            // A message below the heading of the last section. A section with no rows shows only its message.
            "note": (tone, text, action) => {
                sections[sections.length - 1].note = {
                    "tone": tone,
                    "text": text,
                    "action": action ?? ""
                };
            },
            "toggle": (text, on, more) => add("switch", text, {
                    "on": on
                }, more),
            "slider": (text, from, to, step, value, suffix, more) => add("slider", text, {
                    "from": from,
                    "to": to,
                    "step": step,
                    "value": value,
                    "suffix": suffix
                }, more),
            "spin": (text, from, to, step, value, suffix, more) => add("spin", text, {
                    "from": from,
                    "to": to,
                    "step": step,
                    "value": value,
                    "suffix": suffix
                }, more),
            // `fields` has one [name, from, to, step, value, suffix] for each number of the row.
            "numbers": (text, fields, more) => add("numbers", text, {
                    "fields": fields
                }, more),
            "combo": (text, options, index, more) => add("combo", text, {
                    "options": options,
                    "index": index
                }, more),
            "choice": (text, options, value, more) => add("segmented", text, {
                    "options": options,
                    "value": value
                }, more),
            // A color of the color scheme when there is no value.
            "color": (text, value, more) => add("color", text, {
                    "auto": value === undefined,
                    "color": value
                }, more),
            "triggers": (text, triggers, more) => add("triggers", text, {
                    "triggers": triggers
                }, more),
            "shortcut": (text, keys, more) => add("shortcut", text, {
                    "keys": keys
                }, more),
            "field": (text, value, placeholder, more) => add("field", text, {
                    "value": value,
                    "placeholder": placeholder
                }, more),
            // A field and the button that adds its text to a list.
            "entry": (text, placeholder, action, more) => add("field", text, {
                    "placeholder": placeholder,
                    "action": action
                }, more),
            // An item of a list. The button removes it.
            "item": (text, more) => add("item", text, {}, more),
            "buttons": (text, actions, more) => add("buttons", text, {
                    "actions": actions
                }, more),
            "curve": (text, value, more) => add("curve", text, {
                    "value": value
                }, more),
            "chips": (text, values, more) => add("chips", text, {
                    "values": values
                }, more),
            // The nine positions on a screen, by row. `index` is the current one.
            "position": (text, index, more) => add("position", text, {
                    "index": index
                }, more)
        };
    }
}
