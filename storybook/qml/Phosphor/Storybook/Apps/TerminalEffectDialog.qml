// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The parameters of the effects that Afterglow uses. Each effect with parameters is one part of the list, and its reset
// button shows after a change. The names, ranges and units come from the effect.
// `variant` "tabs" opens the part of the tab transition, and "list" also opens the list of its style. "empty" is for
// effects that have no parameters.
DialogCard {
    id: root

    property string variant
    readonly property bool showsTabs: variant === "tabs" || variant === "list"

    // One effect for each part. `place` names where Afterglow uses the effect.
    readonly property var effects: variant === "empty" ? [] : [
        {
            "name": "Bloom",
            "place": "Panes",
            "rows": [
                {
                    "id": "bloom.radius",
                    "text": "Radius",
                    "from": 1,
                    "to": 24,
                    "decimals": 1,
                    "suffix": "px",
                    "standard": 6
                },
                {
                    "id": "bloom.strength",
                    "text": "Strength",
                    "from": 0,
                    "to": 2,
                    "decimals": 2,
                    "standard": 0.35
                },
                {
                    "id": "bloom.threshold",
                    "text": "Threshold",
                    "from": 0,
                    "to": 1,
                    "decimals": 2,
                    "standard": 0.45
                }
            ]
        },
        {
            "name": "Phosphor tabs",
            "place": "Tab transition",
            "rows": [
                {
                    "id": "tabs.style",
                    "text": "Style",
                    "kind": "list",
                    "options": ["Slide", "Fade"],
                    "standard": 0
                },
                {
                    "id": "tabs.glow",
                    "text": "Edge glow",
                    "from": 0,
                    "to": 2,
                    "decimals": 2,
                    "standard": 0.6
                },
                {
                    "id": "tabs.seamWidth",
                    "text": "Edge line width",
                    "from": 0.5,
                    "to": 8,
                    "decimals": 1,
                    "suffix": "px",
                    "standard": 2
                },
                {
                    "id": "tabs.followTheme",
                    "text": "Follow terminal palette",
                    "kind": "switch",
                    "standard": false
                },
                {
                    "id": "tabs.stop0",
                    "text": "Gradient start",
                    "kind": "color",
                    "standard": "#22d3ee"
                },
                {
                    "id": "tabs.stop3",
                    "text": "Gradient end",
                    "kind": "color",
                    "standard": "#f43f5e"
                }
            ]
        },
        {
            "name": "Phosphor panes",
            "place": "Pane transition",
            "rows": [
                {
                    "id": "panes.rim",
                    "text": "Rim line",
                    "from": 0,
                    "to": 1,
                    "decimals": 2,
                    "standard": 1
                },
                {
                    "id": "panes.rimWidth",
                    "text": "Rim line width",
                    "from": 0.5,
                    "to": 8,
                    "decimals": 1,
                    "suffix": "px",
                    "standard": 2
                }
            ]
        },
        {
            "name": "Phosphor overview",
            "place": "Overview",
            "rows": [
                {
                    "id": "overview.gap",
                    "text": "Gap between panes",
                    "from": 0,
                    "to": 32,
                    "decimals": 1,
                    "suffix": "px",
                    "standard": 12
                },
                {
                    "id": "overview.corner",
                    "text": "Corner radius",
                    "from": 0,
                    "to": 32,
                    "decimals": 1,
                    "suffix": "px",
                    "standard": 8
                }
            ]
        }
    ]
    // The values that are not the default, by the ID of the row.
    property var changes: showsTabs ? {
        "tabs.stop0": "#34d399"
    } : {
        "bloom.radius": 10,
        "bloom.strength": 0.8
    }

    function change(row: var, value: var): void {
        const next = Object.assign({}, changes);
        if (value === row.standard)
            delete next[row.id];
        else
            next[row.id] = value;
        changes = next;
    }

    function resetAll(rows: var): void {
        const next = Object.assign({}, changes);
        rows.forEach(row => delete next[row.id]);
        changes = next;
    }

    width: 640
    title: "Effect parameters"
    acceptText: effects.length > 0 ? "Save" : "Close"
    rejectText: effects.length > 0 ? "Cancel" : ""

    EmptyState {
        width: parent.width
        visible: root.effects.length === 0
        iconName: "tune"
        text: "The effects in use have no parameters"
    }

    // A long list scrolls, so the buttons stay in view.
    Flickable {
        id: view

        width: parent.width
        height: Math.min(contentHeight, 480)
        visible: root.effects.length > 0
        contentHeight: group.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        // The control that has the keyboard stays in view.
        readonly property Item focusItem: Window.activeFocusItem

        onFocusItemChanged: {
            let parent = focusItem;
            while (parent && parent !== group)
                parent = parent.parent;
            if (!parent)
                return;
            const top = focusItem.mapToItem(group, 0, 0).y;
            const low = top + focusItem.height + Metrics.space8 - height;
            const wanted = Math.max(low, Math.min(contentY, top - Metrics.space8));
            contentY = Math.max(0, Math.min(contentHeight - height, wanted));
        }

        ScrollBar.vertical: ScrollBar {
            policy: view.contentHeight > view.height ? ScrollBar.AlwaysOn : ScrollBar.AlwaysOff
        }

        SettingGroup {
            id: group

            width: parent.width - (view.contentHeight > view.height ? Metrics.space16 : 0)

            Repeater {
                model: root.effects

                ExpandRow {
                    id: effect

                    required property int index
                    required property var modelData
                    readonly property bool isChanged: modelData.rows.some(row => row.id in root.changes)

                    text: modelData.name
                    expanded: index === (root.showsTabs ? 1 : 0)

                    trailing: Row {
                        spacing: Metrics.space8

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: effect.isChanged
                            iconName: "restart"
                            text: "Reset " + effect.modelData.name
                            onClicked: root.resetAll(effect.modelData.rows)
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: effect.modelData.place
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: Metrics.weightBody
                        }
                    }

                    Repeater {
                        model: effect.modelData.rows

                        ParamRow {
                            id: param

                            required property var modelData
                            readonly property var value: root.changes[modelData.id] ?? modelData.standard

                            text: modelData.text
                            accessibleName: effect.modelData.name + ", " + modelData.text
                            // The lock belongs to random values, which this dialog does not have.
                            lockable: false
                            modified: modelData.id in root.changes
                            onReset: root.change(modelData, modelData.standard)

                            Loader {
                                sourceComponent: ({
                                        "switch": switchField,
                                        "color": colorField,
                                        "list": listField
                                    })[param.modelData.kind] ?? sliderField
                            }

                            Component {
                                id: sliderField

                                Slider {
                                    implicitWidth: 240
                                    from: param.modelData.from
                                    to: param.modelData.to
                                    stepSize: param.modelData.decimals === 1 ? 0.1 : 0.01
                                    decimals: param.modelData.decimals
                                    suffix: param.modelData.suffix ?? ""
                                    value: param.value
                                    Accessible.name: param.accessibleName
                                    // A drag gives values between the steps.
                                    onMoved: root.change(param.modelData, Number(value.toFixed(param.modelData.decimals)))
                                }
                            }

                            Component {
                                id: listField

                                // A whole number whose values have names. The value is the place in the list.
                                ComboBox {
                                    model: param.modelData.options
                                    currentIndex: param.value
                                    Accessible.name: param.accessibleName
                                    onActivated: index => root.change(param.modelData, index)
                                    // Only for a dialog that starts with this variant.
                                    Component.onCompleted: {
                                        if (root.variant === "list")
                                            popup.open();
                                    }
                                }
                            }

                            Component {
                                id: switchField

                                Switch {
                                    checked: param.value
                                    Accessible.name: param.accessibleName
                                    onToggled: root.change(param.modelData, checked)
                                }
                            }

                            Component {
                                id: colorField

                                ColorButton {
                                    text: param.accessibleName
                                    color: param.value
                                    onEdited: {
                                        root.change(param.modelData, color.toString());
                                        // The picker sets `color` and removes its binding.
                                        color = Qt.binding(() => param.value);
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
