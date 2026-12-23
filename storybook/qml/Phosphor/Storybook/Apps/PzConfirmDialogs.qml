// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The questions of the settings app, with the text of the app. `variant` selects one.
DialogCard {
    id: root

    property string variant: "defaults"

    readonly property var questions: ({
            "defaults": ["Reset all settings?", "Each setting gets its default value.", "Reset"],
            "page": ["Reset this page?", "Each setting of this page gets its default value. You can discard the change before you apply it.", "Reset"],
            "area": ["Reset Snapping?", "Each setting of Snapping gets its default value, also on pages that do not show now. You can discard the change before you apply it.", "Reset"],
            "discard": ["Discard the changes?", "The changes of other pages stay.", "Discard"],
            "daemon": ["Stop PlasmaZones?", "Snapping, tiling, scrolling and dynamic workspaces stop until you start it again.", "Stop"],
            "layout": ["Delete the layout Streaming?", "You cannot get it back.", "Delete"],
            "profile": ["Use the profile Gaming?", "It replaces the changes that you did not apply.", "Use"],
            "delete-profile": ["Delete the profile Gaming?", "A profile that has it as its parent keeps its own settings and gets the parent of Gaming.", "Delete"],
            "set": ["Replace the set Calm?", "A set has this name. Its values go away.", "Replace"],
            "apply-set": ["Use the set Neon?", "It replaces the own values of each event that it has. You can discard the change before you apply it.", "Use"],
            "delete-set": ["Delete the set Calm?", "You cannot get it back.", "Delete"],
            "resolution": ["Keep these settings?", "The old resolution comes back in 12 seconds.", "Keep", "Go back"],
            "rule": ["Discard the changes?", "This rule keeps its old values.", "Discard"],
            "rules": ["Replace the rules in the file?", "The file changed while you edited. Your rules replace the changes in the file.", "Replace"]
        })
    readonly property var question: questions[variant]

    width: 440
    defaultAnswer: "reject"
    title: question[0]
    text: question[1]
    acceptText: question[2]
    rejectText: question[3] ?? qsTr("Cancel")
}
