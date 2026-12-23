// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design

// The check of the words, the units and the keys of the settings. The render tests fail when a story prints a warning,
// so FacetSettings prints each defect in a capture. `rows()` checks the data of all pages, and `item()` checks the
// texts that one window shows.
QtObject {
    // A word on the left is not for the user. The word on the right takes its place.
    readonly property var _words: [[/\bmonitors?\b/i, "screen"], [/(?<!sound |default )\boutputs?\b(?! of a command)/i, "screen"], [/(?<!on-screen )\bdisplays?\b/i, "screen"], [/\btitlebars?\b/i, "title bar"], [/\bOSDs?\b/, "on-screen display"], [/\bSuper\b/, "Meta"], [/\bmaster\b/i, "main area"], [/\bsticky\b/i, "on all workspaces"], [/\bautotil/i, "tiling"], [/\bvirtual desktops?\b/i, "workspace"], [/\bun(snap|tile|float)/i, "floating"], [/\bserver-side|client-side\b/i, "who draws the title bar"], [/\bfocus[- ]follows[- ]mouse\b/i, "focus follows the mouse"], [/\b(rounding|roundness)\b/i, "corner radius"], [/\btransient\b/i, "dialog"], [/\bcompositor\b/i, "Phosphor or KWin"], [/\bdaemon\b/i, "the name of the app"], [/\.\.\.$/, "…"]]
    // A capital letter after the first word is correct in these words only.
    readonly property var _names: ["Afterglow", "Agent", "Alt", "Asian", "Bluetooth", "CPU", "Ctrl", "Discord", "Do", "DP-1", "DP-2", "East", "Facet", "Fleet", "GPU", "HDMI-A-1", "HDR", "HTML", "ICC", "ID", "IP", "JSON", "KDE", "KWin", "Lambent", "Lock", "Luau", "Meta", "Monstercat", "Mullion", "Num", "Phosphor", "Plasma", "PlasmaZones", "RGB", "SSH", "Sample", "Shift", "Steam", "Trackball", "URL", "US", "Unicode", "VRR", "Wi-Fi", "X11", "XKB"]
    readonly property var _units: ["", "%", "px", "px/s", "ms", "s", "min", "pt", "K", "Hz", "/s", "fps", "nits", "°", "MiB", "lines", "X", "Y"]

    // The defects in one text for the user. A text of the user, for example a name of a layout, is not checked.
    function text(value: string): var {
        const out = [];
        for (const [bad, good] of _words) {
            if (bad.test(value))
                out.push(`"${value}" has ${value.match(bad)[0]}. Use: ${good}`);
        }
        const words = value.replace(/"[^"]*"/g, "").replace(/[(),]/g, "").split(/[\s+/]+/).slice(1);
        const capital = words.find(word => /^[A-Z]/.test(word) && word.length > 1 && !_names.includes(word));
        if (capital !== undefined && !/[.:>\/] /.test(value))
            out.push(`"${value}" is not in sentence case: ${capital}`);
        if (/[^.]\.$/.test(value) && !/[.] /.test(value) && value.split(" ").length < 6)
            out.push(`"${value}" ends with a full stop`);
        return out;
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

    // The defects in the data of the pages. `pages` has the sections of each page.
    function rows(pages: var): var {
        const out = [];
        const labels = {};
        for (const [page, sections] of Object.entries(pages)) {
            const say = defects => defects.forEach(defect => out.push(`${page}: ${defect}`));
            const seen = {};
            const visit = (row, section, parent) => {
                const name = parent === "" ? row.text : `${parent}, ${row.text}`;
                if (row.kind !== "item")
                    say(text(row.text));
                (row.kind === "choice" || row.kind === "list" ? row.options : []).forEach(option => say(text(option).filter(defect => !defect.includes("sentence case"))));
                if (row.kind === "switch" && /^(Enable|Disable|Show|Hide|Allow|Use|Don't|No|Turn)\b/.test(row.text))
                    say([`"${row.text}" is the name of a switch and starts with a verb`]);
                if (row.kind === "choice" && (row.options.length < 2 || row.options.length > 5))
                    say([`"${row.text}" is a choice of ${row.options.length} values`]);
                if (row.kind === "choice" && !row.options.includes(row.value))
                    say([`"${row.text}" has the value ${row.value}, which is not in its choices`]);
                if (row.kind === "slider")
                    say(_unit(row));
                // The same name can be in two sections, and in two states of the page.
                const place = `${section.text}/${name}/${row.variant ?? section.variant ?? ""}/${row.module ?? ""}`;
                if (row.kind !== "item" && seen[place])
                    say([`"${name}" is there two times`]);
                seen[place] = true;
                const isSetting = !["item", "link", "state", "buttons", "group"].includes(row.kind);
                if (isSetting && parent === "" && row.id === undefined && !(row.rows ?? []).some(line => line.id !== undefined) && section.planned !== true && section.id === undefined)
                    say([`"${name}" has no key`]);
                for (const key of (row.id ?? "").split(" ").filter(key => key !== "")) {
                    // A key has one place. Two rows of one page can share a key that has more than one value, and the
                    // same row can be in a tab for each desktop.
                    const other = labels[key];
                    if (other !== undefined && other.page !== page && !(other.name === name && other.page.split("/")[0] === page.split("/")[0]))
                        say([`the key ${key} is also in ${other.page}`]);
                    labels[key] = {
                        "page": page,
                        "name": name
                    };
                }
                (row.rows ?? []).forEach(line => visit(line, section, row.text));
            };
            for (const section of sections) {
                say(text(section.text));
                section.rows.forEach(row => visit(row, section, ""));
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
            out.push(...text(entry.text));
            (entry.children ?? []).forEach(visit);
            if (entry.id === undefined)
                return;
            for (const tab of entry.tabs ?? [""]) {
                const name = tab.text ?? tab;
                const id = name === "" ? entry.id : `${entry.id}/${name}`;
                out.push(...text(name));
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
                out.push(...text(group.text));
                for (const [id, name] of group.rows) {
                    out.push(...text(name));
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
            "id": "a.b"
        };
        const slider = {
            "kind": "slider",
            "text": "Duration",
            "from": 0,
            "to": 500,
            "value": 10,
            "suffix": "ms",
            "id": "a.c"
        };
        const faults = {
            "a forbidden word": page(Object.assign({}, toggle, {
                "text": "Blur on this monitor"
            })),
            "a capital letter": page(Object.assign({}, toggle, {
                "text": "Blur The Window"
            })),
            "a verb": page(Object.assign({}, toggle, {
                "text": "Enable blur"
            })),
            "a wrong unit": page(Object.assign({}, slider, {
                "suffix": "px"
            })),
            "a value out of its range": page(Object.assign({}, slider, {
                "value": 501
            })),
            "no key": page({
                "kind": "switch",
                "text": "Blur",
                "on": true
            }),
            "a row two times": page([toggle, Object.assign({}, toggle, {
                    "id": "a.d"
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
        const out = Object.keys(faults).filter(name => rows(faults[name]).length === 0).map(name => `the check does not find ${name}`);
        return out.concat(rows(page([toggle, slider])).map(defect => `the check finds a defect in a correct page: ${defect}`));
    }

    // The defects in the names of the rows, the sections and the buttons that an item shows.
    function item(root: Item): var {
        const out = [];
        const visit = child => {
            if (child instanceof SettingRow || child instanceof ExpandRow || child instanceof SettingSection || child instanceof InlineMessage || child instanceof EmptyState)
                out.push(...text(child.text));
            for (const next of child.children)
                visit(next);
        };
        visit(root);
        return out;
    }
}
