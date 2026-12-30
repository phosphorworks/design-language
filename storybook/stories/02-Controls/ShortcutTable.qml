// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

Story {
    Variant {
        name: "Groups, source labels, reset, capture and expandable details"

        ShortcutTable {
            id: groupedTable

            readonly property list<string> defaultSequences: ["Meta+Left", "", "Meta+Alt+Space", "Meta+Tab", "Meta+Right", "Meta+Shift+Return"]

            function updateRow(rowIndex, nextSequence) {
                const next = [];
                for (let i = 0; i < model.length; ++i) {
                    const entry = Object.assign({}, model[i]);
                    if (i === rowIndex) {
                        entry.sequence = nextSequence;
                        entry.capturing = false;
                        entry.modified = nextSequence !== defaultSequences[i];
                    }
                    next.push(entry);
                }
                model = next;
            }

            width: 580
            allowNew: true
            model: [
                {
                    "text": "Move window left",
                    "sequence": "Meta+Shift+Left",
                    "subject": "Windows",
                    "modified": true
                },
                {
                    "text": "Toggle float",
                    "sequence": "",
                    "subject": "Windows"
                },
                {
                    "text": "Open layout picker",
                    "sequence": "Meta+Alt+Space",
                    "subject": "Windows",
                    "capturing": true
                },
                {
                    "text": "Cycle layouts",
                    "sequence": "Meta+Tab",
                    "subject": "Zones",
                    "source": "PlasmaZones",
                    "enabled": false
                },
                {
                    "text": "Snap to next zone",
                    "sequence": "Meta+Right",
                    "subject": "Zones",
                    "source": "PlasmaZones"
                },
                {
                    "text": "Open terminal",
                    "sequence": "Meta+Return",
                    "subject": "Custom",
                    "modified": true,
                    "command": "afterglow --new-window",
                    "details": [
                        {
                            "label": "Working directory",
                            "value": "/home/sam"
                        }
                    ],
                    "expanded": true
                }
            ]
            onSequenceChanged: (rowIndex, sequence) => updateRow(rowIndex, sequence)
            onResetRequested: rowIndex => updateRow(rowIndex, defaultSequences[rowIndex] ?? "")
        }
    }

    Variant {
        name: "Conflict banner with its filter action"

        ShortcutTable {
            id: conflictTable

            readonly property list<string> defaultSequences: ["Meta+Shift+Left", "Meta+Left", "Meta+Q"]

            function updateRow(rowIndex, nextSequence) {
                const counts = {};
                const next = [];
                for (let i = 0; i < model.length; ++i) {
                    const entry = Object.assign({}, model[i]);
                    if (i === rowIndex) {
                        entry.sequence = nextSequence;
                        entry.modified = nextSequence !== defaultSequences[i];
                    }
                    const key = entry.sequence.toLowerCase();
                    if (key !== "")
                        counts[key] = (counts[key] || 0) + 1;
                    next.push(entry);
                }
                let conflicts = 0;
                let conflictKey = "";
                for (let i = 0; i < next.length; ++i) {
                    const key = next[i].sequence.toLowerCase();
                    const isConflict = key !== "" && counts[key] > 1;
                    next[i].conflict = isConflict;
                    if (isConflict) {
                        conflicts += 1;
                        if (conflictKey === "")
                            conflictKey = next[i].sequence;
                    }
                }
                model = next;
                conflictCount = conflicts;
                conflictSummary = conflicts === 2 && conflictKey !== "" ? "Two actions share " + conflictKey + ". Pick a new key for one action." : "";
            }

            width: 580
            conflictCount: 2
            conflictSummary: "Two actions share Meta+Left. Pick a new key for one action."
            model: [
                {
                    "text": "Move window left",
                    "sequence": "Meta+Left",
                    "subject": "Windows",
                    "conflict": true,
                    "modified": true
                },
                {
                    "text": "Focus previous column",
                    "sequence": "Meta+Left",
                    "subject": "Zones",
                    "source": "PlasmaZones",
                    "conflict": true
                },
                {
                    "text": "Close window",
                    "sequence": "Meta+Q",
                    "subject": "Windows"
                }
            ]
            onSequenceChanged: (rowIndex, sequence) => updateRow(rowIndex, sequence)
            onResetRequested: rowIndex => updateRow(rowIndex, defaultSequences[rowIndex] ?? "")
        }
    }

    Variant {
        name: "Filtered by search text and subject"

        ShortcutTable {
            width: 580
            searchText: "window"
            currentSubject: "Windows"
            model: [
                {
                    "text": "Move window left",
                    "sequence": "Meta+Shift+Left",
                    "subject": "Windows"
                },
                {
                    "text": "Close window",
                    "sequence": "Meta+Q",
                    "subject": "Windows"
                },
                {
                    "text": "Open layout picker",
                    "sequence": "Meta+Alt+Space",
                    "subject": "Zones"
                }
            ]
        }
    }

    Variant {
        name: "A search with no matching shortcuts"

        ShortcutTable {
            width: 580
            searchText: "macro"
            model: [
                {
                    "text": "Move window left",
                    "sequence": "Meta+Shift+Left",
                    "subject": "Windows"
                },
                {
                    "text": "Close window",
                    "sequence": "Meta+Q",
                    "subject": "Windows"
                }
            ]
        }
    }
}
