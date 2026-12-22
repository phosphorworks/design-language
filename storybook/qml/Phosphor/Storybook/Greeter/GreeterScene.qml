// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// Lanthorn, the greeter of the suite, on one screen, to use. Below the screen are the choices of a mod: the layout and
// the look. The look "Account" is the look that each account exported, so a different account
// gives a different picture and different colors. A look shows before the login only by the
// choice of its user, and the admin can turn the looks of accounts off. "Looks of accounts" is that
// switch of the admin.
//
// The scene answers as PAM does. A password that is empty, or the word "wrong", is a wrong
// password. The third wrong password locks the account. The account of Tomas has a second prompt.
// The account of Ines is locked. A correct answer starts the session.
//
// `demo` plays one move, for a story about motion: "open", "switch", "auth", "failure" or
// "handoff". "Replay" plays it again. "Motion" sets the reduced motion of the system for the
// scene, and `reduced` starts the scene with it. `chooser` adds the choice of the move.
//
// The scene gives the colors of its look to Theme (GreeterPalette).
Item {
    id: scene

    property bool fill: true
    property string layout: "centered"
    // "account", the id of a look, or no text for the built-in wallpaper.
    property string look: "account"
    property string demo
    property bool reduced: false
    // Shows the choice of the move, for a story that plays each move.
    property bool chooser: false

    readonly property string _look: look === "account" ? (model.account && model.accountLooks ? model.account.look : "") : look
    property var _script: []
    readonly property bool _still: Session.capture

    // The answer of PAM to the text of the field.
    function _answer(text: string) {
        model.phase = "checking";
        check._wrong = text === "" || text === "wrong";
        check.restart();
    }

    function _judge(wrong: bool) {
        if (wrong) {
            model.draft = "";
            model.attemptsLeft = (model.attemptsLeft < 0 ? 3 : model.attemptsLeft) - 1;
            if (model.attemptsLeft === 0) {
                model.lockedFor = 600;
                model.phase = "locked";
            } else {
                model.phase = "error";
            }
            model.refused();
            return;
        }
        const steps = model.account ? model.account.steps : 1;
        if (steps > model.done.length + 1) {
            model.done = model.done.concat([model.prompt.text]);
            model.prompt = {
                "kind": "visible",
                "text": "Verification code"
            };
            model.message = "Enter the code from the authenticator app.";
            model.draft = "";
            model.phase = "idle";
            return;
        }
        model.message = "";
        model.phase = "open";
        if (demo !== "auth")
            handoff.restart();
    }

    // The state before a demo, or the state of the scene to use.
    function _reset() {
        steps.stop();
        check.stop();
        handoff.stop();
        model.animated = false;
        model.users = GreeterSamples.users;
        model.entry = "list";
        model.page = "main";
        model.panel = "";
        model.current = demo === "auth" ? 1 : 0;
        model.reset();
        screen.stage = demo === "open" && !_still ? "boot" : "greeter";
        if (demo === "handoff") {
            model.draft = "correct horse";
            model.phase = "open";
        }
        model.animated = !_still;
    }

    // The steps of a demo: the time before each step at the normal speed, and the step.
    function _steps(): var {
        const list = [];
        const type = text => {
            for (let i = 1; i <= text.length; ++i) {
                const part = text.slice(0, i);
                list.push([i === 1 ? 600 : 70, () => model.draft = part]);
            }
        };
        switch (demo) {
        case "open":
            list.push([600, () => screen.stage = "greeter"]);
            break;
        case "switch":
            list.push([800, () => model.pick(1)]);
            list.push([1500, () => model.pick(2)]);
            list.push([1500, () => model.pick(0)]);
            break;
        case "auth":
            type("correct horse");
            list.push([300, () => model.submit()]);
            list.push([1400, () => {}]);
            type("482193");
            list.push([300, () => model.submit()]);
            break;
        case "failure":
            type("wrong");
            list.push([300, () => model.submit()]);
            list.push([2200, () => model.draft = "c"]);
            break;
        case "handoff":
            list.push([800, () => screen.stage = "session"]);
            break;
        }
        return list;
    }

    // One frame cannot show a move, so a capture shows the state after the demo.
    function _end() {
        switch (demo) {
        case "switch":
            model.pick(1);
            break;
        case "auth":
            model.done = ["Password"];
            model.prompt = {
                "kind": "visible",
                "text": "Verification code"
            };
            model.message = "Enter the code from the authenticator app.";
            break;
        case "failure":
            model.attemptsLeft = 2;
            model.phase = "error";
            break;
        case "handoff":
            screen.stage = "session";
            break;
        }
    }

    function replay() {
        _reset();
        if (demo === "")
            return;
        _script = _steps();
        steps._at = 0;
        steps._wait = _script[0][0];
        steps.start();
    }

    // The control below the screen and the tile of the accessibility panel are one setting.
    onReducedChanged: {
        Motion.reduced = reduced;
        model.reducedMotion = reduced;
    }
    onLayoutChanged: model.panel = ""
    Component.onCompleted: {
        Motion.reduced = reduced;
        model.reducedMotion = reduced;
        if (_still) {
            _reset();
            _end();
        } else {
            replay();
        }
    }
    // The reduced motion is a value of a singleton. It lives longer than the scene.
    Component.onDestruction: Motion.reduced = false

    GreeterPalette {
        look: scene._look
        animated: model.animated
        wash: screen.washNow
    }

    GreeterModel {
        id: model

        onSubmitted: text => scene._answer(text)
        onPowerChosen: panel = ""
        onReducedMotionChanged: scene.reduced = reducedMotion
    }

    Timer {
        id: steps

        property int _at: 0
        property int _wait: 0

        interval: _wait * Motion.slow
        onTriggered: {
            scene._script[_at][1]();
            ++_at;
            if (_at < scene._script.length) {
                _wait = scene._script[_at][0];
                start();
            }
        }
    }

    // The time that PAM needs for one answer.
    Timer {
        id: check

        property bool _wrong: false

        interval: 900 * Motion.slow
        onTriggered: scene._judge(_wrong)
    }

    // The check shows for a short time before the session starts.
    Timer {
        id: handoff

        interval: 500 * Motion.slow
        onTriggered: screen.stage = "session"
    }

    GreeterScreen {
        id: screen

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: controls.top
        anchors.bottomMargin: Metrics.gapLoose
        greeter: model
        layout: scene.layout
        look: scene._look
    }

    Row {
        id: controls

        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Metrics.gapLoose
        spacing: Metrics.gapLoose

        Segmented {
            id: layoutChoice

            visible: scene.demo === ""
            label: "Layout"
            options: GreeterRegistry.layoutIds.map(id => ({
                        "value": id,
                        "text": GreeterRegistry.layout(id).name
                    }))
            value: scene.layout
            onPicked: value => {
                scene.layout = value;
                layoutChoice.value = Qt.binding(() => scene.layout);
            }
        }

        Segmented {
            id: lookChoice

            visible: scene.demo === ""
            label: "Look"
            options: [
                {
                    "value": "account",
                    "text": "Account"
                },
                {
                    "value": "",
                    "text": "Built-in"
                },
                {
                    "value": "dusk",
                    "text": "Dusk"
                },
                {
                    "value": "reef",
                    "text": "Reef"
                },
                {
                    "value": "dune",
                    "text": "Dune"
                }
            ]
            value: scene.look
            onPicked: value => {
                scene.look = value;
                lookChoice.value = Qt.binding(() => scene.look);
            }
        }

        // The switch of the admin for the looks of accounts.
        Segmented {
            id: looksChoice

            visible: scene.demo === "" && scene.look === "account"
            label: "Looks of accounts"
            options: [
                {
                    "value": true,
                    "text": "On"
                },
                {
                    "value": false,
                    "text": "Off"
                }
            ]
            value: model.accountLooks
            onPicked: value => {
                model.accountLooks = value;
                looksChoice.value = Qt.binding(() => model.accountLooks);
            }
        }

        Segmented {
            id: moveChoice

            visible: scene.chooser
            label: "Move"
            options: [
                {
                    "value": "open",
                    "text": "Open"
                },
                {
                    "value": "switch",
                    "text": "User switch"
                },
                {
                    "value": "auth",
                    "text": "Authentication"
                },
                {
                    "value": "failure",
                    "text": "Failure"
                },
                {
                    "value": "handoff",
                    "text": "Handoff"
                }
            ]
            value: scene.demo
            onPicked: value => {
                scene.demo = value;
                moveChoice.value = Qt.binding(() => scene.demo);
                scene.replay();
            }
        }

        Segmented {
            id: motionChoice

            label: "Motion"
            options: [
                {
                    "value": "full",
                    "text": "Full motion"
                },
                {
                    "value": "reduced",
                    "text": "Reduced motion"
                }
            ]
            value: scene.reduced ? "reduced" : "full"
            onPicked: value => {
                scene.reduced = value === "reduced";
                motionChoice.value = Qt.binding(() => scene.reduced ? "reduced" : "full");
            }
        }

        Button {
            // A press does not take the keys from the field.
            focusPolicy: Qt.TabFocus
            visible: scene.demo !== "" || screen.stage === "session"
            text: scene.demo !== "" ? "Replay" : "Log out"
            onClicked: scene.replay()
        }
    }
}
