// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The bar of the shell with its widgets, for a story that shows one state of the bar.
//
// `edge` is the edge of the screen: at the bottom, a panel opens above the bar. `panel` opens the
// quick settings. `app` is the name of the app that has the focus, and it shows in a chip of its
// own. A bar that is not wide hides the names and keeps the icons. When the widgets do not fit,
// the last widgets go into one chip, and that chip opens them as a panel.
//
// `apps` is the widget for the apps: the apps that the user pinned and the apps that run, in one
// row of icons (AppStrip). An app is { icon, name, running, focused, attention, windows }. The
// icon of a real app has its own colors: `sample` is the kind of AppIconSample, and `image` is the
// file of an icon. `appOpen` is the app whose windows the drawer shows. `appsCenter` puts the
// widget in the center of the bar, and the clock at the left. `appsWidth` is the most width that
// the widget gets. With less width than its apps, it puts the apps that do not fit behind one
// button, and `appsMore` opens them.
Item {
    id: root

    property string edge: "top"
    property bool panel: false
    property string app
    property string appIcon: "terminal"
    // The workspaces, in one row of dots. See SamplePlacement.
    property var workspaces: SamplePlacement.workspaces
    property int workspace: 0
    // The placement of the current workspace. The bar shows it as a picture.
    property string layoutMode: "tiling" // snapping, tiling, scrolling, off
    // Optional live Phosphor compositor indicators in the left part of the bar.
    property list<string> tags
    property int tabGroups: 0
    property int portals: 0
    // The widgets of the right part that the bar has no space for.
    property var hidden: []
    property var apps: []
    property string appOpen
    property bool appsCenter: false
    property real appsWidth: 10000
    // The settings of the user for the row: the name of the app below the pointer, and the dot of
    // an app that runs. `appsPointer` is the position of the pointer along the row.
    property bool appNames: false
    property bool appDots: true
    property bool appFocusPill: true
    property bool appBadges: true
    property real appsPointer: -1
    property bool appsMore: false
    readonly property var _openApp: apps.find(app => app.name === appOpen) ?? null
    readonly property int _openIndex: apps.findIndex(app => app.name === appOpen)
    readonly property Item _strip: appsCenter ? centerApps.item : leftApps.item
    // The apps as the model of AppStrip.
    readonly property var _appModel: apps.map(app => Object.assign({}, app, {
            "iconName": app.icon,
            "source": app.image ?? ""
        }))

    // Below this width, the bar hides the names of the app and of the track.
    readonly property bool narrow: width < 760
    // Many workspaces take the space of the name. The clock keeps its place in the center.
    readonly property bool _crowded: workspaces.length * Metrics.targetMin + 260 > width / 2
    readonly property var widgets: [
        {
            "id": "media",
            "icons": ["music"],
            "text": "Media"
        },
        {
            "id": "tray",
            "icons": ["tray"],
            "text": "Background apps"
        },
        {
            "id": "numbers",
            "icons": ["chip"],
            "text": "System numbers"
        },
        {
            "id": "status",
            "icons": ["wifi", "volume", "battery"],
            "text": "Quick settings"
        },
        {
            "id": "bell",
            "icons": ["bell"],
            "text": "Notifications"
        },
        {
            "id": "power",
            "icons": ["power"],
            "text": "Power"
        }
    ]

    implicitWidth: 900
    implicitHeight: panel ? Math.max(480, quick.item ? quick.item.implicitHeight + Metrics.barHeight + Metrics.space24 : 480) : appOpen !== "" ? 280 : appsMore ? Math.max(220, moreApps.implicitHeight + Metrics.barHeight + Metrics.space24) : appNames ? Metrics.barHeight + 56 : Metrics.barHeight + 20

    // The row of the apps. It is in the left part of the bar, or in the center.
    Component {
        id: appsRow

        AppStrip {
            width: Math.min(implicitWidth, root.appsWidth)
            model: root._appModel
            edge: root.edge
            names: root.appNames
            indicators: root.appDots
            focusPill: root.appFocusPill
            badges: root.appBadges
            pointer: root.appsPointer
            open: root._openIndex
            moreOpen: root.appsMore
            art: root.apps.some(app => app.sample !== undefined) ? sampleArt : null
        }
    }

    Component {
        id: sampleArt

        AppIconSample {
            kind: parent.app ? parent.app.sample ?? "browser" : "browser"
            size: parent.width
        }
    }

    ShellBody {
        id: body

        anchors.fill: parent
        edge: root.edge
        open: root.panel || root.appOpen !== "" || root.appsMore
        source: root.appsMore && root._strip ? root._strip.moreItem : root.appOpen !== "" && root._strip ? root._strip.itemAt(root._openIndex) : root.hidden.length > 0 ? moreChip : statusChip.item
        contentWidth: content.width
        contentHeight: content.implicitHeight

        barContent: [
            Row {
                x: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Launcher"

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "phosphor"
                        size: Metrics.iconLarge - 2
                        color: Theme.spectrum[0]
                    }
                }

                WorkspaceStrip {
                    anchors.verticalCenter: parent.verticalCenter
                    count: root.workspaces.length
                    current: root.workspace
                    occupied: SamplePlacement.occupied(root.workspaces)
                }

                LayoutChip {
                    anchors.verticalCenter: parent.verticalCenter
                    windows: root.workspaces[root.workspace].windows
                    mode: root.layoutMode
                }

                // Live Phosphor indicators: active tags, tab groups and portals.
                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.tags.length > 0 || root.tabGroups > 0 || root.portals > 0
                    spacing: Metrics.space4

                    Repeater {
                        model: root.tags

                        Chip {
                            required property string modelData

                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "tag"
                            text: modelData
                            tone: "accent"
                        }
                    }

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.tabGroups > 0
                        iconName: "tabs"
                        text: String(root.tabGroups)
                        Accessible.name: root.tabGroups === 1 ? "1 tab group" : root.tabGroups + " tab groups"
                    }

                    Chip {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.portals > 0
                        iconName: "pin"
                        text: String(root.portals)
                        tone: "accent"
                        Accessible.name: root.portals === 1 ? "1 live portal" : root.portals + " live portals"
                    }
                }

                // With the apps in the center, the clock is in the left part.
                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.appsCenter
                    text: "Calendar"
                    label: "10:24"
                }

                Loader {
                    id: leftApps

                    anchors.verticalCenter: parent.verticalCenter
                    active: root.apps.length > 0 && !root.appsCenter
                    visible: active
                    sourceComponent: appsRow
                }

                // The app that has the focus: its icon, and its name when the bar has space.
                BarChip {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.app !== ""
                    text: root.app
                    icons: [root.appIcon]
                    label: root.narrow || root._crowded ? "" : root.app
                }
            },
            BarChip {
                anchors.centerIn: parent
                visible: !root.appsCenter
                text: "Calendar"
                label: "10:24"
            },
            Loader {
                id: centerApps

                anchors.centerIn: parent
                active: root.appsCenter
                sourceComponent: appsRow
            },
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                Repeater {
                    model: root.widgets.filter(widget => !root.hidden.includes(widget.id) && ["media", "tray"].includes(widget.id))

                    BarChip {
                        required property var modelData

                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.text
                        icons: modelData.icons
                    }
                }

                // One icon with one value: the processor.
                StatsChip {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !root.hidden.includes("numbers")
                }

                Loader {
                    id: statusChip

                    anchors.verticalCenter: parent.verticalCenter
                    active: !root.hidden.includes("status")

                    sourceComponent: BarChip {
                        text: "Quick settings"
                        icons: ["wifi", "volume", "battery"]
                        active: root.panel && root.hidden.length === 0
                    }
                }

                Repeater {
                    model: root.widgets.filter(widget => !root.hidden.includes(widget.id) && ["bell", "power"].includes(widget.id))

                    BarChip {
                        required property var modelData

                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.text
                        icons: modelData.icons
                    }
                }

                // The widgets that do not fit.
                BarChip {
                    id: moreChip

                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.hidden.length > 0
                    text: "More widgets"
                    icons: ["more"]
                    active: root.panel
                }
            }
        ]

        Item {
            id: content

            // Only the panel that is open exists. A bar with no open panel makes none of them.
            readonly property Item shown: root.appsMore ? moreApps : root.appOpen !== "" ? windows.item : root.hidden.length > 0 ? rest : quick.item

            width: shown ? shown.width : 0
            implicitHeight: shown ? Math.max(shown.implicitHeight, shown.height) : 0

            Loader {
                id: quick

                active: root.panel && root.hidden.length === 0 && root.appOpen === "" && !root.appsMore

                sourceComponent: QuickPanel {}
            }

            Loader {
                id: windows

                active: root.appOpen !== "" && !root.appsMore

                sourceComponent: AppWindowsPanel {
                    app: root._openApp
                }
            }

            // The apps that the row has no space for, in the vertical overflow drawer.
            AppOverflowPanel {
                id: moreApps

                visible: root.appsMore
                apps: root._strip ? root._strip.hidden : []
            }

            // The hidden widgets, each with its name.
            Column {
                id: rest

                visible: root.hidden.length > 0 && root.appOpen === "" && !root.appsMore
                width: 240
                padding: Metrics.space8

                Repeater {
                    model: root.widgets.filter(widget => root.hidden.includes(widget.id))

                    ListRow {
                        required property var modelData

                        width: rest.width - 2 * Metrics.space8
                        icon: modelData.icons[0]
                        text: modelData.text
                    }
                }
            }
        }
    }
}
