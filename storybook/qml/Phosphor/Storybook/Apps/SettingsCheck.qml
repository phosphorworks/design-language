// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The check of the words, the units and the keys of the settings. The render tests fail when a story prints a warning,
// so FacetSettings prints each defect in a capture. `rows()` checks the data of all pages, and `item()` checks the
// texts that one window shows.
QtObject {
    // A word on the left is not for the user. The word on the right takes its place.
    readonly property var _words: [[/\bmonitors?\b/i, "screen"], [/\boutputs?\b/i, "screen"], [/\bdisplays?\b/i, "screen"], [/\btitlebars?\b/i, "title bar"], [/\bOSDs?\b/, "on-screen display"], [/\bSuper\b/, "Meta"], [/\bmaster\b/i, "main area"], [/\bsticky\b/i, "on all workspaces"], [/\bautotil/i, "tiling"], [/\bvirtual desktops?\b/i, "workspace"], [/\bun(snap|tile|float)/i, "floating"], [/\bserver-side|client-side\b/i, "who draws the title bar"], [/\bfocus-follows-mouse\b/i, "focus follows mouse"], [/\b(rounding|roundness)\b/i, "corner radius"], [/\btransient\b/i, "dialog"], [/\bcompositor\b/i, "Phosphor or KWin"], [/\bdaemon\b/i, "the name of the app"], [/\.\.\.$/, "…"]]
    // In these phrases, a word of the list is correct. The engine of QML finds no match for a lookbehind, so the check
    // removes the phrases first.
    readonly property var _phrases: /\b(sound|default|command) outputs?\b|\bbottom on output\b|\bon-screen displays?\b|\bout of\b/gi
    // A capital letter after the first word is correct in these words only.
    readonly property var _names: ["Afterglow", "Agent", "Alt", "Asian", "Bluetooth", "Bold", "CPU", "Ctrl", "Discord", "Do", "DP-1", "DP-2", "East", "Facet", "Fleet", "GPU", "HDMI-A-1", "HDR", "HTML", "ICC", "ID", "IP", "JSON", "KDE", "KWin", "Lambent", "Lock", "Luau", "Manrope", "Meta", "Monstercat", "Mullion", "Num", "Phosphor", "Plasma", "PlasmaZones", "RGB", "SDR", "SSH", "Sample", "Shift", "Steam", "Trackball", "URL", "US", "Unicode", "VRR", "Wi-Fi", "X11", "XKB"]
    // A label is a short noun phrase in the normal order: "Blur quality", not "Quality of the blur". These labels are
    // clearer with "of".
    readonly property var _of: ["Number of workspaces", "Number of tiled windows", "Next window of same app", "Previous window of same app", "Names of other windows", "Color of other zones", "Opacity of other zones"]
    // A word on the left has a known word in the settings of other desktops.
    readonly property var _known: [[/\bown\b/i, "Custom, or the name of the thing"], [/\bof now\b/i, "Current"], [/^(Smallest|Lowest|Shortest)\b(?! window$)/, "Minimum"], [/^(Largest|Highest|Longest|Most)\b(?! window$)/, "Maximum"], [/\bwheel (up|down)\b/i, "Scroll up or Scroll down"], [/\bwhile you\b/i, "while …ing"]]
    readonly property var _units: ["", "%", "px", "px/s", "ms", "s", "min", "pt", "K", "Hz", "/s", "fps", "nits", "°", "MiB", "lines", "columns", "rows", "X", "Y"]

    // The defects in one text for the user. A text of the user, for example a name of a layout, is not checked.
    function text(value: string): var {
        const out = [];
        const rest = value.replace(_phrases, "");
        for (const [bad, good] of _words) {
            if (bad.test(rest))
                out.push(`"${value}" has ${rest.match(bad)[0]}. Use: ${good}`);
        }
        const words = value.replace(/"[^"]*"/g, "").replace(/[(),]/g, "").split(/[\s+/]+/).slice(1);
        const capital = words.find(word => /^[A-Z]/.test(word) && word.length > 1 && !_names.includes(word));
        if (capital !== undefined && !/[.:>\/] /.test(value))
            out.push(`"${value}" is not in sentence case: ${capital}`);
        if (/[^.]\.$/.test(value) && !/[.] /.test(value) && value.split(" ").length < 6)
            out.push(`"${value}" ends with a full stop`);
        return out;
    }

    // The defects in a label: the name of a row, a section, a page or an action.
    function label(value: string): var {
        const out = text(value);
        if (/ of /.test(value.replace(_phrases, "")) && !_of.includes(value))
            out.push(`"${value}" is not in the normal order. Write the noun last, for example Blur quality`);
        for (const [bad, good] of _known) {
            if (bad.test(value))
                out.push(`"${value}" has ${value.match(bad)[0]}. Use: ${good}`);
        }
        return out;
    }

    // A row that has the title of its section says nothing new.
    function _repeats(value: string, section: string): var {
        return value !== "" && value.toLowerCase() === section.toLowerCase() ? [`"${value}" repeats the title of its section`] : [];
    }

    function _unit(row: var): var {
        const out = [];
        if (!_units.includes(row.suffix))
            out.push(`"${row.text}" has the unit ${row.suffix}`);
        const time = /\b(duration|delay|wait)\b/i.test(row.text);
        if (time && !["ms", "s", "min"].includes(row.suffix))
            out.push(`"${row.text}" is a time, and its unit is ${row.suffix || "missing"}`);
        if (row.suffix === "ms" && row.to > 10000)
            out.push(`"${row.text}" goes to ${row.to} ms. Use s or min`);
        if (/\b(radius|gap|thickness)\b/i.test(row.text) && row.suffix !== "px")
            out.push(`"${row.text}" is a length, and its unit is ${row.suffix || "missing"}`);
        if (/\b(opacity|strength)\b/i.test(row.text) && !["%", "px"].includes(row.suffix))
            out.push(`"${row.text}" is a part, and its unit is ${row.suffix || "missing"}`);
        if (row.value < row.from || row.value > row.to)
            out.push(`"${row.text}" has a value out of its range`);
        return out;
    }

    // A list and a choice show one of their options. The state "changed" shows one more value.
    function _values(row: var): var {
        const out = [];
        const bad = value => row.kind === "list" ? !(Number.isInteger(value) && value >= 0 && value < row.options.length) : row.kind === "choice" ? !row.options.includes(value) : row.kind === "switch" ? typeof value !== "boolean" : row.kind === "slider" ? !(value >= row.from && value <= row.to) : false;
        const value = row.kind === "list" ? row.index : row.kind === "switch" ? row.on : row.value;
        if (row.kind !== "slider" && row.turns === undefined && bad(value))
            out.push(`"${row.text}" has the value ${value}, which it cannot have`);
        if (row.changed !== undefined && (bad(row.changed) || row.changed === value))
            out.push(`"${row.text}" changes to ${row.changed}, which it cannot have or already has`);
        for (const [name, from, to, step, number, suffix] of row.kind === "numbers" ? row.fields : [])
            out.push(..._unit({
                "text": row.text === name ? name : `${row.text}, ${name}`,
                "from": from,
                "to": to,
                "value": number,
                "suffix": suffix
            }));
        return out;
    }

    // The defects in the data of the pages. `pages` has the sections of each page, and `targets` has the names of the
    // pages that a link can open.
    function rows(pages: var, targets: var): var {
        const out = [];
        const labels = {};
        for (const [page, sections] of Object.entries(pages)) {
            const say = defects => defects.forEach(defect => out.push(`${page}: ${defect}`));
            const seen = {};
            const keys = (id, name, module) => {
                for (const key of (id ?? "").split(" ").filter(key => key !== "")) {
                    // The first letter is the owner of the key: placement, compositor, Lambent or Afterglow.
                    if (!/^(P|C|L|A|new):[\w.\/-]+$/.test(key))
                        say([`"${name}" has the key ${key}, which is not correct`]);
                    // A key has one place. Two rows of one page can share a key that has more than one value. The
                    // same row can also be in a tab for each desktop.
                    const other = labels[key];
                    const apart = other !== undefined && other.module !== undefined && module !== undefined && other.module !== module;
                    if (other !== undefined && !apart && other.page !== page && !(other.name === name && other.page.split("/")[0] === page.split("/")[0]))
                        say([`the key ${key} is also in ${other.page}`]);
                    labels[key] = {
                        "page": page,
                        "name": name,
                        "module": module
                    };
                }
            };
            const visit = (row, section, parent, inherited) => {
                const name = parent === "" ? row.text : `${parent}, ${row.text}`;
                if (row.kind !== "item")
                    say(label(row.text).concat(_repeats(row.text, section.text)));
                (row.kind === "choice" || row.kind === "list" ? row.options : []).forEach(option => say(text(option).filter(defect => !defect.includes("sentence case"))));
                // "Enable" is the switch of a section. "Hide while typing" is the known name of a behavior.
                if (row.kind === "switch" && /^(Enable .|(Disable|Hide)\b(?!.* (while|when|after|from) )|(Show|Allow|Use|Don't|No|Turn)\b)/.test(row.text))
                    say([`"${row.text}" is the name of a switch and starts with a verb`]);
                if (row.kind === "choice" && (row.options.length < 2 || row.options.length > 5))
                    say([`"${row.text}" is a choice of ${row.options.length} values`]);
                say(_values(row));
                for (const word of [row.target, row.action].concat(row.kind === "buttons" ? row.actions : []).filter(word => word !== undefined))
                    say(text(word));
                if (row.kind === "link" && !targets.includes(row.target))
                    say([`"${row.text}" opens ${row.target}, which is not in the sidebar`]);
                if (row.kind === "slider")
                    say(_unit(row));
                // The same name can be in two sections, and in two states of the page.
                const place = `${section.text}/${name}/${row.variant ?? section.variant ?? ""}/${row.module ?? ""}`;
                if (row.kind !== "item" && seen[place])
                    say([`"${name}" is there two times`]);
                seen[place] = true;
                const isSetting = !["item", "link", "state", "buttons", "group"].includes(row.kind);
                // The parts of a setting can share the key of the setting.
                const covered = row.id !== undefined || inherited || (row.kind === "columns" && row.rows.every(line => line.id !== undefined));
                if (isSetting && !covered && section.planned !== true)
                    say([`"${name}" has no key`]);
                keys(row.id, name, row.module ?? section.module);
                (row.rows ?? []).forEach(line => visit(line, section, row.text, row.id !== undefined || inherited));
            };
            for (const section of sections) {
                say(label(section.text));
                keys(section.id, section.text, section.module);
                section.rows.forEach(row => visit(row, section, "", section.id !== undefined && section.toggle === undefined));
            }
        }
        return out;
    }

    // The pages and the tabs that have no row on a desktop with some of the modes. `special` has the pages that have a
    // file of their own.
    function blank(entries: var, pages: var, special: var): var {
        const out = [];
        const sets = SettingsSpec.modes.map(mode => mode.id).reduce((all, mode) => all.concat(all.map(set => set.concat(mode))), [[]]);
        for (const modules of [["placement", "plasmazones", "mullion", "afterglow"], ["placement", "phosphor", "lambent", "mullion", "afterglow"]]) {
            for (const modes of sets) {
                const has = part => SettingsSpec.shows(part, modules, modes, "") && (part.rows === undefined || part.note !== undefined || part.empty !== undefined || part.rows.some(has));
                const visit = entry => {
                    (entry.children ?? []).forEach(visit);
                    for (const tab of entry.id === undefined ? [] : entry.tabs ?? [""]) {
                        const id = `${entry.id}/${tab}`;
                        if (special.includes(id) || special.includes(entry.id))
                            continue;
                        if (!(pages[id] ?? pages[entry.id] ?? []).some(has))
                            out.push(`${id} is blank with ${modules[1]} and the modes ${modes.join(", ") || "none"}`);
                    }
                };
                entries(modules, modes).forEach(visit);
            }
        }
        return out;
    }

    // The pages that no entry of the sidebar opens, and the texts of the sidebar, of the rules and of the shortcuts.
    // `tree` has the entries, `special` has the pages that have a file of their own.
    function names(tree: var, pages: var, special: var, lists: var): var {
        const out = [];
        const open = [];
        const visit = entry => {
            out.push(...label(entry.text));
            (entry.children ?? []).forEach(visit);
            if (entry.id === undefined)
                return;
            for (const tab of entry.tabs ?? [""]) {
                const name = tab.text ?? tab;
                const id = name === "" ? entry.id : `${entry.id}/${name}`;
                out.push(...label(name));
                open.push(id, entry.id);
                if (![id, entry.id].some(key => pages[key] !== undefined || special.includes(key)))
                    out.push(`${id} has no page`);
            }
        };
        tree.forEach(visit);
        Object.keys(pages).filter(page => !open.includes(page)).forEach(page => out.push(`no entry opens ${page}`));
        for (const list of lists) {
            const ids = [];
            for (const group of list) {
                out.push(...label(group.text));
                for (const [id, name] of group.rows) {
                    out.push(...label(name));
                    if (ids.includes(id))
                        out.push(`${id} is there two times`);
                    ids.push(id);
                }
            }
        }
        return out;
    }

    // The faults that `rows()` does not find in a page with one fault of each kind. The result is empty when the check
    // works.
    function misses(): var {
        const page = (row, more) => ({
                    "a": [Object.assign({
                            "text": "Section",
                            "rows": [].concat(row)
                        }, more)]
                });
        const toggle = {
            "kind": "switch",
            "text": "Blur",
            "on": true,
            "id": "P:a.b"
        };
        const slider = {
            "kind": "slider",
            "text": "Duration",
            "from": 0,
            "to": 500,
            "value": 10,
            "suffix": "ms",
            "id": "P:a.c"
        };
        const faults = {
            "a forbidden word": page(Object.assign({}, toggle, {
                "text": "Blur on this monitor"
            })),
            "a forbidden word that is correct in a phrase": page(Object.assign({}, toggle, {
                "text": "Blur on each output"
            })),
            "a capital letter": page(Object.assign({}, toggle, {
                "text": "Blur The Window"
            })),
            "a verb": page(Object.assign({}, toggle, {
                "text": "Enable blur"
            })),
            "a label that is not in the normal order": page(Object.assign({}, toggle, {
                "text": "Quality of the blur"
            })),
            "a word that has a known word": page(Object.assign({}, toggle, {
                "text": "Own colors"
            })),
            "a row with the title of its section": page(Object.assign({}, toggle, {
                "text": "Section"
            })),
            "a wrong unit": page(Object.assign({}, slider, {
                "suffix": "px"
            })),
            "a value out of its range": page(Object.assign({}, slider, {
                "value": 501
            })),
            "a value that a list does not have": page({
                "kind": "list",
                "text": "Edge",
                "options": ["Top", "Bottom"],
                "index": 2,
                "id": "P:a.e"
            }),
            "a changed value that is the default": page(Object.assign({}, toggle, {
                "changed": true
            })),
            "a wrong unit of a number": page({
                "kind": "numbers",
                "text": "Outer gap",
                "fields": [["Top", 0, 50, 1, 8, "%"]],
                "id": "P:a.f"
            }),
            "a link to no page": page({
                "kind": "link",
                "text": "Animation",
                "target": "Nowhere"
            }),
            "a part with no key": page({
                "kind": "group",
                "text": "Shadow",
                "rows": [Object.assign({}, toggle, {
                        "id": undefined
                    })]
            }),
            "no key": page({
                "kind": "switch",
                "text": "Blur",
                "on": true
            }),
            "a key with a space": page(Object.assign({}, toggle, {
                "id": "P:a.b c"
            })),
            "a row two times": page([toggle, Object.assign({}, toggle, {
                    "id": "P:a.d"
                })]),
            "a key on two pages": Object.assign(page(toggle), {
                "b": [
                    {
                        "text": "Section",
                        "rows": [Object.assign({}, toggle, {
                                "text": "Shadow"
                            })]
                    }
                ]
            })
        };
        const out = Object.keys(faults).filter(name => rows(faults[name], []).length === 0).map(name => `the check does not find ${name}`);
        const entries = () => [
                {
                    "id": "a"
                }
            ];
        if (blank(entries, {
            "a": [
                {
                    "mode": "snapping",
                    "rows": []
                }
            ]
        }, []).length === 0)
            out.push("the check does not find a blank page");
        return out.concat(rows(page([toggle, slider]), []).map(defect => `the check finds a defect in a correct page: ${defect}`));
    }

    // The defects in the names of the rows, the sections and the buttons that an item shows.
    function item(root: Item): var {
        const out = [];
        const visit = (child, section) => {
            const named = child instanceof SettingSection ? child.text : section;
            if (child instanceof SettingRow || child instanceof ExpandRow)
                out.push(...label(child.text), ..._repeats(child.text, section));
            else if (child instanceof SettingSection)
                out.push(...label(child.text));
            else if (child instanceof InlineMessage || child instanceof Button || child instanceof EmptyState)
                out.push(...text(child.text));
            for (const next of child.children)
                visit(next, named);
        };
        visit(root, "");
        return out;
    }
}
