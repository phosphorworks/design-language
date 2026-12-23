// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// A picture of all pages of the settings, with their tabs. It has a card for each heading of the sidebar. It is not a
// part of the app. A review reads the whole tree here with no press.
Rectangle {
    id: root

    property string title
    property var modules: ["placement", "plasmazones", "afterglow", "mullion"]
    property var modes: ["snapping", "tiling", "scrolling"]

    // One part for each heading, with its entries.
    readonly property var parts: {
        const out = [];
        for (const entry of SettingsNav.entries(modules, modes)) {
            if (entry.heading === true)
                out.push({
                    "text": entry.text,
                    "entries": []
                });
            else
                out[out.length - 1].entries.push(entry);
        }
        return out;
    }
    // Three columns of almost the same height. The order of the headings stays.
    readonly property var columns: {
        const size = part => 2 + part.entries.reduce((sum, entry) => sum + 1 + (entry.children?.length ?? 0) + (entry.tabs !== undefined ? 0.7 * Math.ceil(entry.tabs.join(", ").length / 44) : 0), 0);
        const total = parts.reduce((sum, part) => sum + size(part), 0);
        const out = [[], [], []];
        let sum = 0;
        for (const part of parts) {
            out[Math.min(2, Math.floor((sum + size(part) / 2) / total * 3))].push(part);
            sum += size(part);
        }
        return out;
    }

    // A capture is a test. It fails when the data of the settings breaks a rule. FacetSettings checks what a window shows.
    Component.onCompleted: {
        if (!Session.capture)
            return;
        const lists = [ActionNames.conditions, ActionNames.actions, ActionNames.placement, ActionNames.phosphor, ActionNames.mullion, ActionNames.terminal];
        const defects = [].concat(SettingsCheck.misses(), SettingsCheck.rows(SettingsModel.pages, SettingsNav.targets), SettingsCheck.blank(SettingsNav.entries, SettingsModel.pages, Object.keys(SettingsNav.files)), SettingsCheck.names(SettingsNav.tree, SettingsModel.pages, Object.keys(SettingsNav.files), lists));
        defects.forEach(defect => console.warn(defect));
    }

    implicitWidth: 1040
    implicitHeight: heading.height + row.height + 3 * Metrics.space24
    color: Theme.surface
    radius: Metrics.radiusSurface

    Text {
        id: heading

        x: Metrics.space24
        y: Metrics.space24
        text: root.title
        color: Theme.text
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textTitle
        font.weight: Metrics.weightStrong
    }

    Row {
        id: row

        x: Metrics.space24
        anchors.top: heading.bottom
        anchors.topMargin: Metrics.space24
        spacing: Metrics.space16

        Repeater {
            model: root.columns

            Column {
                id: column

                required property var modelData

                width: (root.width - 2 * Metrics.space24 - 2 * Metrics.space16) / 3
                spacing: Metrics.space16

                Repeater {
                    model: column.modelData

                    Rectangle {
                        id: card

                        required property var modelData

                        width: column.width
                        height: list.height + 2 * Metrics.space16
                        radius: Metrics.radiusCard
                        color: Theme.card

                        Column {
                            id: list

                            x: Metrics.padCard
                            y: Metrics.space16
                            width: parent.width - 2 * Metrics.padCard
                            spacing: Metrics.space8

                            Text {
                                text: card.modelData.text
                                color: Theme.accent
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textHeading
                                font.weight: Metrics.weightStrong
                            }

                            Repeater {
                                model: card.modelData.entries

                                Column {
                                    id: page

                                    required property var modelData
                                    // A page with a list of its own shows the pages of that list, with their tabs.
                                    readonly property string below: (modelData.children ?? []).map(child => child.text + (child.tabs !== undefined ? " (" + child.tabs.join(", ") + ")" : "")).concat(modelData.tabs ?? []).join(", ")

                                    width: list.width

                                    Text {
                                        text: page.modelData.text
                                        color: Theme.text
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textBody
                                        font.weight: Metrics.weightStrong
                                    }

                                    Text {
                                        width: parent.width
                                        visible: text !== ""
                                        text: page.below
                                        wrapMode: Text.WordWrap
                                        color: Theme.muted
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textLabel
                                        font.weight: Metrics.weightBody
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
