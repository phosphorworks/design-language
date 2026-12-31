// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// The builder of the rows of a settings page. A page calls `page()`, then one function for each section and each row,
// in the order of the page. `sections` is the result, and SettingsPage shows it. Each kind of row is one function, so
// the same kind of setting looks the same on each page.
//
// The last argument of each function is optional. A row can have:
//   id           the keys of the setting in the configuration of its owner, with a space between two keys
//   module       the module that must be in the window
//   mode         the placement mode of a row, a column or a line, or a list of modes. It goes away when each is off
//   everyMode    true for a list of the placement modes. It has only the modes that are on
//   turns        the placement mode that the switch of the row turns on
//   disabled     true for a row that does not apply now
//   changed      the value that the "changed" state shows
//   changedFor   the state that shows the changed value, in place of "changed", or a list of states
//   variant      the state of the page that shows the row, or a list of states
//   unless       the state of the page that hides the row, or a list of states
//   action       the text of a button after the control
//   menu         what the button of a row of buttons opens: `text` is the name of the menu, and `entries` has each { id, label, icon }
//   missing      true for a value that is not installed
//   off          the text for the lowest value of a slider, for example "Off"
//   zero         the text for 0 on a slider that starts below 0, for example "Off" after "Automatic"
//   last         the text for the highest value of a slider, for example "Never"
//   needs        the state of the page that enables the row, because it needs a different setting. Not for a row with rows
//   wraps        true for a row of chips that goes on below when it is too wide
//   adding       the text in the open field of a row of chips. `problem` is the message below the field
//   sorted       true for a row that the user moves in its list
// A section can have:
//   toggle   the state of the switch in its heading. `id` has its key
//   screens  true for a section that has values for each screen
//   only     true for a section that has no value for all screens
//   module   the module that must be in the window
//   source   the name of the app or the page that the section comes from
//   planned  true for a section that no app has now
//   variant  the state of the page that shows the section
//   unless   the state of the page that hides the section, or a list of states
QtObject {
    // The placement modes. A new mode is one more entry here, and one more column on each page where it has a value.
    // Monocle is the example of a mode from a package of its own.
    readonly property var modes: [
        {
            "id": "snapping",
            "text": "Snapping"
        },
        {
            "id": "tiling",
            "text": "Tiling"
        },
        {
            "id": "scrolling",
            "text": "Scrolling"
        },
        {
            "id": "monocle",
            "text": "Monocle"
        }
    ]

    // True when a window with these modules, modes and state has the row or the section.
    function shows(part: var, apps: var, active: var, state: string): bool {
        return (part.module === undefined || apps.includes(part.module)) && (part.variant === undefined || [].concat(part.variant).includes(state)) && (part.unless === undefined || ![].concat(part.unless).includes(state)) && (part.mode === undefined || [].concat(part.mode).some(mode => active.includes(mode)));
    }

    // The functions that add rows to `rows`.
    function _rows(rows: var): var {
        const add = (kind, text, spec, more) => {
            rows.push(Object.assign({
                "kind": kind,
                "text": text
            }, spec, more));
        };
        return {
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
            // A small count, or a length in a column.
            "count": (text, from, to, value, more) => add("numbers", text, {
                    "fields": [[text, from, to, 1, value, more?.unit ?? ""]]
                }, more),
            // The accent colors of the palette.
            "swatches": (text, more) => add("swatches", text, {}, more),
            // `fields` has one [name, from, to, step, value, suffix] for each number of the row.
            "numbers": (text, fields, more) => add("numbers", text, {
                    "fields": fields
                }, more),
            // Two to four fixed values, or five with one more placement mode.
            "choice": (text, options, value, more) => add("choice", text, {
                    "options": options,
                    "value": value
                }, more),
            // Five or more values, or values from the system.
            "list": (text, options, index, more) => add("list", text, {
                    "options": options,
                    "index": index
                }, more),
            // Automatic takes the color `theme` of the theme.
            "color": (text, theme, more) => add("color", text, {
                    "auto": true,
                    "theme": theme
                }, more),
            "font": (text, value, more) => add("buttons", text, {
                    "actions": [value]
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
            "path": (text, value, placeholder, more) => add("field", text, {
                    "value": value,
                    "placeholder": placeholder,
                    "action": "Browse"
                }, more),
            // An item of a list. The button removes it.
            "item": (text, more) => add("item", text, {}, more),
            "buttons": (text, actions, more) => add("buttons", text, {
                    "actions": actions
                }, more),
            // A button that opens the page that has the setting.
            "link": (text, target, more) => add("link", text, {
                    "target": target
                }, more),
            // A value that the page shows and the user does not change here.
            "state": (text, value, more) => add("state", text, {
                    "value": value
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
                }, more),
            // A part of a tablet: left, top, width and height, in percent.
            "area": (text, part, more) => add("area", text, {
                    "part": part
                }, more),
            // One setting that has a value for each part, for example for each placement mode. `lines` gets the same
            // functions, and adds one column for each part.
            "columns": (text, lines, more) => {
                const inner = [];
                lines(_rows(inner));
                add("columns", text, {
                    "rows": inner
                }, more);
            },
            // As `columns`, with a line for each part. It is for parts that need a wide control, and for a list of
            // parts that can be long.
            "group": (text, lines, more) => {
                const inner = [];
                lines(_rows(inner));
                add("group", text, {
                    "rows": inner,
                    "open": more?.closed !== true
                }, more);
            },
            // Settings that few users change. The row is closed.
            "more": (text, lines, more) => {
                const inner = [];
                lines(_rows(inner));
                add("group", text, {
                    "rows": inner,
                    "open": false
                }, more);
            }
        };
    }

    function page(): var {
        const sections = [];
        const into = {
            push: row => sections[sections.length - 1].rows.push(row)
        };
        return Object.assign(_rows(into), {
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
            // What the last section shows when its list has no items. `menu` is as for a row.
            "empty": (icon, text, action, menu) => {
                sections[sections.length - 1].empty = {
                    "icon": icon,
                    "text": text,
                    "action": action ?? "",
                    "menu": menu
                };
            }
        });
    }
}
