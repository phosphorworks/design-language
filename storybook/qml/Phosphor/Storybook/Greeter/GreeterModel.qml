// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick

// The state of Lanthorn, the greeter of the suite, and the one object that a widget gets. A widget reads it and calls
// its functions. A widget never talks to greetd or to PAM.
//
// The prompt follows the messages of greetd. A "secret" or a "visible" message is a prompt with
// a field. An "info" or an "error" message is `message`. PAM can ask more than one question, and
// it does not tell how many. Thus the model has the questions that the user answered (`done`) and
// the question that waits (`prompt`), and no total.
QtObject {
    id: model

    property date now: new Date(2026, 8, 12, 10, 24)
    property string host: GreeterSamples.host

    // ── The accounts ────────────────────────────────────────────────────────
    property var users: [GreeterSamples.users[0]]
    property int current: 0
    // "list" shows the accounts. "name" asks for the user name, for a computer that hides them
    // or for an account that is not in the list.
    property string entry: "list"
    property string typedName
    // The page of the account widget: "main", or "all" for the full list with a search.
    property string page: "main"
    readonly property var account: entry === "list" && current >= 0 && current < users.length ? users[current] : null

    // ── The conversation with PAM ───────────────────────────────────────────
    // "idle", "checking", "error", "locked" or "open".
    property string phase: "idle"
    property var prompt: ({
            "kind": "secret",
            "text": "Password"
        })
    // The prompts that the user answered, as their texts.
    property list<string> done: []
    property string message
    // "info" or "error".
    property string messageKind: "info"
    // The attempts that stay before the account locks, or -1 when PAM does not tell.
    property int attemptsLeft: -1
    // The time that the account stays locked, in seconds.
    property int lockedFor: 0
    property bool capsLock: false
    // The text of the field. The greeter clears it after each attempt.
    property string draft

    // ── The config of the admin ─────────────────────────────────────────────
    // An account shows the look that its user exported. The export is the choice of the user, and
    // this switch of the admin turns each such look off.
    property bool accountLooks: true

    // ── The controls ────────────────────────────────────────────────────────
    property var sessions: GreeterSamples.sessions
    property int session: 0
    property var keyboards: GreeterSamples.keyboards
    property int keyboard: 0
    property bool largeText: false
    property bool highContrast: false
    property bool screenReader: false
    property bool screenKeyboard: false
    property bool reducedMotion: false
    property int battery: 82
    property bool network: true
    // The power action that waits for its second press.
    property string asking

    // ── The panel ───────────────────────────────────────────────────────────
    // The id of the widget whose panel is open, or no text.
    property string panel
    readonly property Item panelSource: _parts[panel] ? _parts[panel].chip : null
    readonly property Component panelContent: _parts[panel] ? _parts[panel].content : null
    property var _parts: ({})

    // False while a capture shows one frame: a spring then starts at its end.
    property bool animated: true
    // "greeter", or "session" after the login: the widgets leave and the session starts.
    property string stage: "greeter"

    // The user pressed Return in the field, or pressed the button of the field.
    signal submitted(string text)
    signal powerChosen(string name)
    // A wrong answer. The account widget moves its field.
    signal refused

    // A new answer takes the error state away.
    onDraftChanged: if (phase === "error" && draft !== "")
        phase = "idle"

    function pick(index: int) {
        if (phase === "checking" || phase === "open")
            return;
        entry = "list";
        page = "main";
        if (index === current)
            return;
        current = index;
        reset();
    }

    function askName() {
        entry = "name";
        page = "main";
        typedName = "";
        reset();
    }

    // A new conversation: the first prompt, an empty field and no message.
    function reset() {
        draft = "";
        done = [];
        message = "";
        attemptsLeft = -1;
        prompt = {
            "kind": "secret",
            "text": "Password"
        };
        const minutes = account ? account.locked : 0;
        lockedFor = minutes * 60;
        phase = minutes > 0 ? "locked" : "idle";
    }

    function submit() {
        if (phase === "checking" || phase === "open" || phase === "locked")
            return;
        submitted(draft);
    }

    function toggle(id: string) {
        panel = panel === id ? "" : id;
        asking = "";
    }

    // A widget with a panel gives its control and the content of its panel.
    function attach(id: string, chip: Item, content: Component) {
        const next = Object.assign({}, _parts);
        next[id] = {
            "chip": chip,
            "content": content
        };
        _parts = next;
    }

    function detach(id: string, chip: Item) {
        if (!_parts[id] || _parts[id].chip !== chip)
            return;
        const next = Object.assign({}, _parts);
        delete next[id];
        _parts = next;
    }
}
