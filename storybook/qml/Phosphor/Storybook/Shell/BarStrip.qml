// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The bar of the shell with its widgets, for a story that shows one state of the bar.
//
// `edge` is the edge of the screen: at the bottom, a panel opens above the bar. `panel` opens the
// quick settings. `app` is the name of the app that has the focus, and it shows in a chip of its
// own. A bar that is not wide hides the name of the app and the small bars of the media chip. The
// widgets that do not fit go behind one chip. With `hidden` set, `panel` opens them from that chip.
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
    // A window on the current workspace wants attention. The picture then has a dot.
    property bool layoutAlert: false
    // Optional live Phosphor compositor indicators in the left part of the bar.
    property list<string> tags
    property int tabGroups: 0
    property int portals: 0
    // The widgets of the right part that a story puts behind the overflow chip. The bar adds the
    // widgets that it has no space for.
    property var hidden: []
    // With nothing to play, the bar has no media chip.
    property bool hasMedia: true
    property bool playing: true
    // Do not disturb changes the bell. When the bell is behind the overflow chip, the status chip shows
    // it. This icon and the one of keep awake are first, so the other icons keep their places. When
    // the chip has no space for all icons, the volume goes away.
    property bool quiet: false
    property bool awake: false
    readonly property list<string> _statusIcons: _statusFor(_hidden)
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

    // The three parts of the bar keep this space between them. The clock is in the center. When the
    // left part needs the center, the name of the app goes away first, and then the clock moves to
    // the right. When the widgets do not fit beside the clock, the small bars of the media chip go
    // away first. Then the widgets that do not fit go behind the overflow chip. When that is
    // not sufficient, the chip of the app goes away. Last, the volume leaves the status chip. The left
    // part, the center, the status, the power button and the overflow chip always stay. A bar must have
    // at least their width.
    readonly property real _partGap: Metrics.space12
    readonly property Item _center: appsCenter ? centerApps : clock
    readonly property real _centerX: (_center.parent.width - _center.width) / 2
    readonly property real _nameEnd: appChip.x + _chipWidth(1) + Metrics.iconGap + Math.ceil(appName.advanceWidth)
    readonly property bool _nameFits: _nameEnd + _partGap <= _centerX
    readonly property real _leftEnd: leftPart.x + leftPart.width
    readonly property real _appEnd: appChip.x + _chipWidth(1)
    readonly property var _canHide: ["media", "tray", "numbers", "bell", "volume"].filter(id => id !== "media" || hasMedia)
    readonly property bool _appFits: app !== "" && _rightWidth(hidden.concat(_canHide.filter(id => id !== "volume" && !hidden.includes(id)))) <= _rightRoom(_appEnd)
    readonly property real _centerMin: (_appFits ? _appEnd : _leftEnd) + _partGap
    readonly property bool _barsFit: _rightWidth(hidden) + (hasMedia && !hidden.includes("media") ? mediaChip.barsWidth : 0) <= _rightRoom(_appFits ? _appEnd : _leftEnd)
    readonly property var _hidden: {
        const room = _rightRoom(_appFits ? _appEnd : _leftEnd);
        const gone = Array.from(hidden);
        if (_barsFit)
            return gone;
        for (const id of _canHide) {
            if (_rightWidth(gone) <= room)
                break;
            if (!gone.includes(id))
                gone.push(id);
        }
        return gone;
    }

    // The space for the right part when the left part ends at `leftEnd`.
    function _rightRoom(leftEnd: real): real {
        return _center.parent.width - Metrics.space8 - Math.max(_centerX, leftEnd + _partGap) - _center.width - _partGap;
    }

    // The icons of the status chip when the widgets in `gone` are behind the overflow chip.
    function _statusFor(gone: var): list<string> {
        return [quiet && gone.includes("bell") ? "bellOff" : "", awake ? "cup" : "", "wifi", gone.includes("volume") ? "" : "volume", "battery"].filter(name => name !== "");
    }

    // The width of a chip that has `count` icons and no label.
    function _chipWidth(count: int): real {
        return count * Metrics.iconSize + (count - 1) * Metrics.iconGap + 2 * Metrics.space10;
    }

    // The width of the right part when the widgets in `gone` are behind the overflow chip and the
    // media chip has no small bars.
    function _rightWidth(gone: var): real {
        const chips = widgets.filter(widget => !gone.includes(widget.id)).map(widget => widget.id === "media" ? mediaChip.coverWidth : widget.id === "numbers" ? statsChip.implicitWidth : widget.id === "status" ? _chipWidth(_statusFor(gone).length) : _chipWidth(widget.icons.length));
        if (gone.length > 0)
            chips.push(_chipWidth(1));
        return chips.reduce((sum, width) => sum + width, 0) + (chips.length - 1) * Metrics.space4;
    }

    TextMetrics {
        id: appName

        text: root.app
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textBody
        font.weight: Metrics.weightStrong
    }

    readonly property var widgets: _allWidgets.filter(widget => widget.id !== "media" || hasMedia)
    readonly property var _allWidgets: [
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
            "text": "System usage"
        },
        {
            "id": "status",
            "icons": ["wifi"],
            "text": "Quick settings"
        },
        {
            "id": "bell",
            "icons": [quiet ? "bellOff" : "bell"],
            "text": quiet ? "Notifications, do not disturb" : "Notifications"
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
                id: leftPart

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
                        color: Theme.logo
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
                    alert: root.layoutAlert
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
            },
            // The app that has the focus: its icon, and its name when the bar has space.
            BarChip {
                id: appChip

                x: leftPart.x + leftPart.width + Metrics.space4
                anchors.verticalCenter: parent.verticalCenter
                visible: root._appFits
                text: root.app
                icons: [root.appIcon]
                label: root._nameFits ? root.app : ""
            },
            BarChip {
                id: clock

                x: Math.max(root._centerMin, root._centerX)
                anchors.verticalCenter: parent.verticalCenter
                visible: !root.appsCenter
                text: "Calendar"
                label: "10:24"
            },
            Loader {
                id: centerApps

                x: Math.max(root._centerMin, root._centerX)
                anchors.verticalCenter: parent.verticalCenter
                active: root.appsCenter
                sourceComponent: appsRow
            },
            Row {
                id: rightPart

                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                height: parent.height
                spacing: Metrics.space4

                MediaChip {
                    id: mediaChip

                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.hasMedia && !root._hidden.includes("media")
                    bars: root._barsFit
                    playing: root.playing
                }

                Repeater {
                    model: root.widgets.filter(widget => !root._hidden.includes(widget.id) && widget.id === "tray")

                    BarChip {
                        required property var modelData

                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.text
                        icons: modelData.icons
                    }
                }

                // One icon with one value: the processor.
                StatsChip {
                    id: statsChip

                    anchors.verticalCenter: parent.verticalCenter
                    visible: !root._hidden.includes("numbers")
                }

                Loader {
                    id: statusChip

                    anchors.verticalCenter: parent.verticalCenter
                    active: !root.hidden.includes("status")

                    sourceComponent: BarChip {
                        text: ["Quick settings", root._statusIcons.includes("bellOff") ? "do not disturb" : "", root.awake ? "keep awake" : ""].filter(part => part !== "").join(", ")
                        icons: root._statusIcons
                        active: root.panel && root.hidden.length === 0
                    }
                }

                Repeater {
                    model: root.widgets.filter(widget => !root._hidden.includes(widget.id) && ["bell", "power"].includes(widget.id))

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
                    visible: root._hidden.length > 0
                    text: "More widgets"
                    icons: ["more"]
                    active: root.panel && root.hidden.length > 0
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

                sourceComponent: QuickPanel {
                    quiet: root.quiet
                    awake: root.awake
                    // A press on a tile changes the bar too.
                    onQuietChanged: root.quiet = quiet
                    onAwakeChanged: root.awake = awake
                }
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
                    model: root.widgets.filter(widget => root._hidden.includes(widget.id))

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
