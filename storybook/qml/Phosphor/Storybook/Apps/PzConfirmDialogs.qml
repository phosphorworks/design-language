// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// The questions of the settings app, with the text of the app. `variant` selects one.
DialogCard {
    id: root

    property string variant: "defaults"

    readonly property var questions: ({
            "defaults": ["Restore Defaults", "Are you sure you want to reset all settings to their default values?", "Restore Defaults"],
            "page": ["Reset Page to Defaults", "Reset the settings on this page to their default values? You can still review the result and Save or Discard afterwards.", "Reset Page"],
            "area": ["Reset Page to Defaults", "Reset the settings of this feature area to their default values, including the settings on pages that are hidden now? You can still review the result and Save or Discard afterwards.", "Reset Page"],
            "discard": ["Discard Page Changes", "Discard the unsaved changes on this page? Changes on other pages are kept.", "Discard"],
            "daemon": ["Stop daemon?", "Stopping the PlasmaZones daemon disables window snapping, tiling, scrolling and dynamic workspaces until you start it again.", "Stop daemon"],
            "layout": ["Delete Layout", "Are you sure you want to delete “Streaming”?", "Delete"],
            "profile": ["Use this profile?", "You have changes you have not saved yet. Switching to “Gaming” replaces them with that profile's settings.", "Use profile"],
            "delete-profile": ["Delete profile?", "“Gaming” will be permanently deleted. Any profiles inheriting from it will be re-based on its parent, keeping their own settings.", "Delete"],
            "set": ["Replace set?", "“Calm” already exists. Saving replaces what it currently holds.", "Replace"],
            "apply-set": ["Apply set?", "“Neon” will replace every per-event override it covers. The change is not saved yet, so Discard still undoes it.", "Apply"],
            "delete-set": ["Delete set?", "“Calm” will be permanently removed.", "Delete"],
            "rule": ["Discard unsaved changes?", "Your edits to this rule will be lost. Discard them?", "Discard"],
            "rules": ["Overwrite daemon-side changes?", "Saving will replace the rule set that the daemon currently has on disk with your staged edits. Any rules that changed there while you were editing will be lost.", "Overwrite"]
        })
    readonly property var question: questions[variant]

    width: 440
    defaultAnswer: "reject"
    title: question[0]
    text: question[1]
    acceptText: question[2]
}
