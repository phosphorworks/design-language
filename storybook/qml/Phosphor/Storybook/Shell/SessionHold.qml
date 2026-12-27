// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The dialog when an app or a program of the system holds an action that ends the session. The power
// menu closes, and the dialog shows above the shade, as AuthDialog does.
//
// `action` is the name of the row in the menu: "Log out", "Restart" or "Shut down". `holders` has a
// `name` and a `reason` for each app or program that holds it. Both can be empty. `system` is true
// for a program of the system.
//
// The title names the first holder and counts the others, and the reason below is of the first one.
// So the caller gives them in this order: programs of the system, then apps, and in each group those
// with a reason first. A name has at most 60 characters and a reason at most 200, both on one line.
// The title wraps and is never cut.
// The list has at least one holder. The dialog closes when the last one lets go.
//
// Cancel is the safe answer. Return and Escape take it. Call `forceActiveFocus()` when the dialog
// shows.
DialogCard {
    id: root

    property string action: "Log out"
    property var holders: []

    // An app chooses its name and its reason freely. A character that changes the direction of the text or
    // that does not show could make the message say something else, so it goes. U+200C and U+200D join
    // letters and stay inside a word.
    function _short(text: string, most: int): string {
        const shown = text.replace(/[\u0000-\u0008\u000E-\u001F\u007F-\u009F\u00AD\u034F\u061C\u115F\u1160\u180E\u200B\u200E\u200F\u202A-\u202E\u2060-\u206F\u3164\uFFA0]|\uDB40[\uDC00-\uDC7F]/g, "");
        const line = shown.replace(/\s+/g, " ").replace(/^[ \u200C\u200D]+|[ \u200C\u200D]+$/g, "");
        // Array.from() would cut a letter of two units into halves.
        const letters = line.match(/[\uD800-\uDBFF][\uDC00-\uDFFF]|[^]/g) ?? [];
        return letters.length > most ? letters.slice(0, most - 1).join("").trim() + "…" : line;
    }
    // Keeps the direction of a name inside the name.
    function _isolated(name: string): string {
        return name ? "\u2068" + name + "\u2069" : "";
    }

    readonly property string _reason: _short(holders[0]?.reason ?? "", 200)
    readonly property string _who: {
        const first = holders[0];
        const name = _isolated(_short(first?.name ?? "", 60)) || (first?.system ? "A program" : "An app");
        const more = holders.length - 1;
        if (more < 1)
            return name;
        if (holders.slice(1).some(holder => holder.system))
            return name + " and " + more + (more === 1 ? " other" : " others");
        return name + " and " + more + (more === 1 ? " more app" : " more apps");
    }
    // A program of the system has no work of the user, and a reason can tell something else.
    readonly property bool _isUnsavedWork: holders.every(holder => !holder.system && !_short(holder.reason ?? "", 200))
    readonly property string _noun: ({
            "Log out": "logout",
            "Restart": "restart",
            "Shut down": "shutdown"
        })[action]

    width: 380
    color: Theme.shellSurface
    title: {
        const several = holders.length > 1;
        if (_isUnsavedWork)
            return _who + (several ? " have" : " has") + " unsaved work";
        return _who + (several ? " are" : " is") + " blocking the " + _noun;
    }
    text: _reason
    defaultAnswer: "reject"
    acceptText: action + " anyway"

    // The card has the keyboard when it opens, so a screen reader does not read the buttons.
    Accessible.description: (text ? text.replace(/[.!?…]?$/, end => end || ".") + " " : "") + "Press Return to cancel."
}
