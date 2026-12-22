// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The quick settings, with the pages for Wi-Fi, Bluetooth, sound, night light, dark mode,
// airplane mode, battery, power profiles and wallpaper.
//
// A detail page is a page of the same panel. It comes in from the right, and the panel changes size
// to fit it. A page has one header with its name and its main control. It has no line above the
// name and no sentence that explains the page.
//
// `wifiState`, `bluetoothState` and `soundState` show a page when something is wrong. A problem is
// one message in the row of the item, with the one action that solves it.
Item {
    id: root

    property string page: "main" // main, wifi, bluetooth, sound, night, darkmode, airplane, battery, power, wallpaper

    // "wrong" password, "failed" to join, "signin" page, "limited" with no internet, "hidden"
    // network, "details", "searching", "none" found, "blocked" by a switch of the computer
    property string wifiState
    // "unavailable", "pin" that the user types, "failed" to connect, "forget", "searching", "none"
    property string bluetoothState
    // "none" for no device, "unavailable" for no sound service
    property string soundState

    property bool darkMode: true
    property string colorMode: darkMode ? "dark" : "light" // light, dark, system
    property bool airplane: false
    property bool airplaneBluetooth: false
    property bool airplaneRestore: false
    property string wallpaperName: "Alpine ridge"
    property string wallpaperFit: "Fill"
    // The track that plays. No text shows no card.
    property string track
    property real battery: 0.82
    property bool charging: false
    property string powerMode: "balanced" // saver, balanced, performance
    property bool powerDegraded: false
    property bool nightOn: true
    property string nightSchedule: "sun" // sun, hours, always

    property bool wifiOn: true
    property string wifiQuery
    property string network: "Home network"
    property string connecting // the network that connects at this time
    property string asking // the network that asks for its password
    property var networks: [
        {
            "name": "Home network",
            "strength": 1,
            "secure": true
        },
        {
            "name": "Studio",
            "strength": 0.75,
            "secure": true
        },
        {
            "name": "Cafe guest",
            "strength": 0.5,
            "secure": false
        },
        {
            "name": "Printer 4F",
            "strength": 0.3,
            "secure": true
        }
    ]

    property bool bluetoothOn: true
    property string bluetoothQuery
    property string pairing // the device that pairs at this time
    property string pairingCode: "482913"
    property var devices: [
        {
            "name": "Buds",
            "icon": "headphones",
            "battery": 80,
            "connected": true
        },
        {
            "name": "Keyboard",
            "icon": "keyboard",
            "battery": 55,
            "connected": true
        },
        {
            "name": "Mouse",
            "icon": "mouse",
            "battery": 0,
            "connected": false
        },
        {
            "name": "Phone",
            "icon": "phone",
            "battery": 0,
            "connected": false
        }
    ]

    property string soundTab: "output" // output, input, apps
    property string output: "Buds"
    property string input: "Webcam microphone"
    property real inputLevel: 0.42

    property alias volume: volumeSlider.value
    property alias brightness: brightnessSlider.value
    property alias quiet: quietTile.checked
    property alias nightLight: nightTile.checked

    readonly property real _inner: width - 2 * Metrics.pad
    readonly property string _wifiFilter: wifiQuery.trim().toLowerCase()
    readonly property var _filteredNetworks: _wifiFilter === "" ? networks : networks.filter(item => String(item.name).toLowerCase().includes(_wifiFilter))
    readonly property string _bluetoothFilter: bluetoothQuery.trim().toLowerCase()
    readonly property var _filteredDevices: _bluetoothFilter === "" ? devices : devices.filter(item => String(item.name).toLowerCase().includes(_bluetoothFilter))
    readonly property Item _current: page === "wifi" ? wifiPage : page === "bluetooth" ? bluetoothPage : page === "sound" ? soundPage : page === "night" ? nightPage : page === "darkmode" ? darkModePage : page === "airplane" ? airplanePage : page === "battery" ? batteryPage : page === "power" ? powerPage : page === "wallpaper" ? wallpaperPage : mainPage
    readonly property bool _bluetooth: bluetoothState !== "unavailable"

    width: 400
    implicitHeight: _current.implicitHeight
    clip: true

    // A detail page makes its content the first time that it shows. The storybook has many
    // panels on one page, and most of them never open a detail page.
    component Page: PanelPage {
        property bool made: false

        width: root.width
        padding: Metrics.pad
        topPadding: Metrics.space8
        spacing: Metrics.gap
        onActiveChanged: if (active)
            made = true
        Component.onCompleted: if (active)
            made = true
    }

    // A problem of one item: what is true, and the one action that solves it.
    component Problem: Row {
        property string text
        property string action
        property bool shown: true

        signal done

        x: Metrics.padRow
        height: shown ? implicitHeight + Metrics.space8 : 0
        visible: shown
        spacing: Metrics.space12

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root._inner - 2 * Metrics.padRow - (fix.visible ? fix.width + parent.spacing : 0))
            text: parent.text
            wrapMode: Text.Wrap
            color: Theme.muted
            font.family: Metrics.fontUi
            font.pixelSize: Metrics.textLabel
            font.weight: Metrics.weightBody
        }

        Button {
            id: fix

            anchors.verticalCenter: parent.verticalCenter
            visible: parent.action !== ""
            text: parent.action
            onClicked: parent.done()
        }
    }

    // A search runs. The spinner is in the place of the list that the search fills.
    component Searching: Item {
        width: root._inner
        height: Metrics.rowHeight

        Spinner {
            anchors.centerIn: parent
            size: Metrics.iconLarge
        }
    }

    // The content of a page when its radio or its list is off.
    component Off: Item {
        property string icon

        width: root._inner
        height: Metrics.rowHeight

        Icon {
            anchors.centerIn: parent
            name: parent.icon
            size: Metrics.iconLarge
            color: Theme.muted
            opacity: 0.5
        }
    }

    Page {
        id: mainPage

        active: root.page === "main"
        deeper: false

        Grid {
            columns: 2
            spacing: Metrics.gap

            Tile {
                width: (root._inner - Metrics.gap) / 2
                icon: root.wifiOn ? "wifi" : "wifiOff"
                text: root.wifiOn && root.network !== "" ? root.network : "Wi-Fi"
                checked: root.wifiOn
                hasMore: true
                moreLabel: "Networks"
                onToggled: root.wifiOn = !root.wifiOn
                onMoreClicked: root.page = "wifi"
            }
            Tile {
                width: (root._inner - Metrics.gap) / 2
                icon: "bluetooth"
                text: root.bluetoothOn && root._bluetooth ? root.devices[0].name : "Bluetooth"
                checked: root.bluetoothOn && root._bluetooth
                // A computer with no Bluetooth keeps the tile, so the grid does not change.
                enabled: root._bluetooth
                opacity: enabled ? 1 : Theme.disabled
                hasMore: true
                moreLabel: "Devices"
                onToggled: root.bluetoothOn = !root.bluetoothOn
                onMoreClicked: root.page = "bluetooth"
            }
            Tile {
                id: quietTile

                width: (root._inner - Metrics.gap) / 2
                icon: "moon"
                text: "Do not disturb"
                onToggled: checked = !checked
            }
            Tile {
                id: nightTile

                width: (root._inner - Metrics.gap) / 2
                icon: "bulb"
                text: "Night light"
                checked: root.nightOn
                hasMore: true
                moreLabel: "Night light"
                onToggled: root.nightOn = !root.nightOn
                onMoreClicked: root.page = "night"
            }
            Tile {
                width: (root._inner - Metrics.gap) / 2
                icon: "contrast"
                text: "Dark mode"
                checked: root.colorMode === "dark" || (root.colorMode === "system" && root.darkMode)
                hasMore: true
                moreLabel: "Color mode"
                onToggled: {
                    root.darkMode = !root.darkMode;
                    root.colorMode = root.darkMode ? "dark" : "light";
                }
                onMoreClicked: root.page = "darkmode"
            }
            Tile {
                width: (root._inner - Metrics.gap) / 2
                icon: "airplane"
                text: "Airplane mode"
                checked: root.airplane
                hasMore: true
                moreLabel: "Wireless radios"
                onToggled: root.airplane = !root.airplane
                onMoreClicked: root.page = "airplane"
            }
            Tile {
                width: (root._inner - Metrics.gap) / 2
                icon: root.powerMode === "saver" ? "leaf" : root.powerMode === "performance" ? "bolt" : "tune"
                text: root.powerMode === "saver" ? "Power saver" : root.powerMode === "performance" ? "Performance" : "Balanced"
                checked: root.powerMode !== "balanced"
                hasMore: true
                moreLabel: "Power profiles"
                onToggled: root.page = "power"
                onMoreClicked: root.page = "power"
            }
            Tile {
                width: (root._inner - Metrics.gap) / 2
                icon: "image"
                text: "Wallpaper"
                checked: false
                hasMore: true
                moreLabel: "Wallpaper"
                onToggled: root.page = "wallpaper"
                onMoreClicked: root.page = "wallpaper"
            }
        }

        // The track that plays, with its two controls. The media panel has the rest.
        Rectangle {
            width: root._inner
            height: 56
            visible: root.track !== ""
            radius: Metrics.radiusCard
            color: Theme.field

            Artwork {
                id: cover

                x: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                size: 40
            }

            Text {
                anchors.left: cover.right
                anchors.leftMargin: Metrics.space10
                anchors.right: transport.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.track
                elide: Text.ElideRight
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textBody
                font.weight: Metrics.weightStrong
            }

            Row {
                id: transport

                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter

                IconButton {
                    iconName: "pause"
                    text: "Pause"
                }

                IconButton {
                    iconName: "next"
                    text: "Next track"
                }
            }
        }

        Row {
            spacing: Metrics.space4

            BigSlider {
                id: volumeSlider

                width: root._inner - soundMore.width - parent.spacing
                iconName: value === 0 ? "volumeMute" : value < 0.5 ? "volumeLow" : "volume"
                value: 0.62

                Accessible.name: "Volume"
            }
            IconButton {
                id: soundMore

                anchors.verticalCenter: parent.verticalCenter
                iconName: "chevronRight"
                text: "Sound"
                onClicked: root.page = "sound"
            }
        }

        BigSlider {
            id: brightnessSlider

            width: volumeSlider.width
            iconName: "sun"
            value: 0.8

            Accessible.name: "Brightness"
        }

        // The battery opens the battery details page. The button at the right opens settings.
        Row {
            spacing: Metrics.space4

            ListRow {
                width: root._inner - settings.width - parent.spacing
                icon: root.charging ? "batteryCharging" : "battery"
                text: Math.round(root.battery * 100) + " %"
                value: root.charging ? "Full in 40 min" : "3 h 20 min"
                onClicked: root.page = "battery"
            }

            IconButton {
                id: settings

                anchors.verticalCenter: parent.verticalCenter
                iconName: "tune"
                text: "Settings"
            }
        }
    }

    Page {
        id: wifiPage

        active: root.page === "wifi"

        Loader {
            active: wifiPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Wi-Fi"
                    onBack: root.page = "main"

                    Switch {
                        checked: root.wifiOn && root.wifiState !== "blocked"
                        enabled: root.wifiState !== "blocked"
                        onToggled: root.wifiOn = checked

                        Accessible.name: "Wi-Fi"
                    }
                }

                InlineMessage {
                    width: root._inner
                    visible: root.wifiState === "blocked"
                    kind: "warning"
                    text: "A switch on the computer turns Wi-Fi off."
                }

                SearchField {
                    id: wifiSearch

                    width: root._inner
                    visible: root.wifiOn && !["none", "searching", "blocked"].includes(root.wifiState)
                    placeholderText: "Search networks"
                    onTextChanged: if (root.wifiQuery !== text)
                        root.wifiQuery = text

                    Binding {
                        target: wifiSearch
                        property: "text"
                        value: root.wifiQuery
                    }
                }

                EmptyState {
                    width: root._inner
                    visible: root.wifiOn && !["none", "searching", "blocked"].includes(root.wifiState) && root._wifiFilter !== "" && root._filteredNetworks.length === 0
                    iconName: "search"
                    text: "No matching networks."

                    Button {
                        text: "Clear search"
                        onClicked: root.wifiQuery = ""
                    }
                }

                Column {
                    width: root._inner
                    visible: root.wifiOn && !["none", "searching", "blocked"].includes(root.wifiState) && (root._wifiFilter === "" || root._filteredNetworks.length > 0)

                    Repeater {
                        model: root._filteredNetworks

                        ListRow {
                            id: net

                            required property var modelData

                            icon: "wifi"
                            iconOpacity: 0.3 + 0.7 * modelData.strength
                            text: modelData.name
                            value: selected && root.wifiState === "limited" ? "No internet" : ""
                            secure: modelData.secure && modelData.name !== root.network
                            selected: modelData.name === root.network
                            busy: modelData.name === root.connecting
                            onClicked: {
                                if (selected)
                                    return;
                                if (modelData.secure)
                                    root.asking = root.asking === modelData.name ? "" : modelData.name;
                                else
                                    root.connecting = modelData.name;
                            }

                            // The row shows one item below it, so the parts are in a column.
                            Column {
                                width: root._inner

                                // The password field opens inside the row of its network.
                                Row {
                                    x: Metrics.padRow
                                    height: visible ? implicitHeight + Metrics.space8 : 0
                                    spacing: Metrics.space8
                                    visible: net.modelData.name === root.asking

                                    TextField {
                                        id: password

                                        width: root._inner - 2 * Metrics.padRow - join.width - parent.spacing
                                        anchors.verticalCenter: parent.verticalCenter
                                        placeholderText: "Password"
                                        echoMode: TextInput.Password
                                        onAccepted: join.clicked()
                                    }
                                    Button {
                                        id: join

                                        anchors.verticalCenter: parent.verticalCenter
                                        highlighted: true
                                        text: "Join"
                                        enabled: password.length >= 8
                                        onClicked: {
                                            root.connecting = net.modelData.name;
                                            root.asking = "";
                                        }
                                    }
                                }

                                Problem {
                                    shown: root.wifiState === "wrong" && net.modelData.name === root.asking
                                    text: "The password is not correct."
                                }

                                Problem {
                                    shown: root.wifiState === "failed" && net.modelData.name === "Studio"
                                    text: "Studio did not answer."
                                    action: "Try again"
                                }

                                Problem {
                                    shown: root.wifiState === "signin" && net.selected
                                    text: "This network has a page where you sign in."
                                    action: "Sign in"
                                }

                                // The values of the connection, for the network that the computer uses.
                                Column {
                                    x: Metrics.padRow
                                    width: root._inner - 2 * Metrics.padRow
                                    height: visible ? implicitHeight + Metrics.space8 : 0
                                    visible: root.wifiState === "details" && net.selected
                                    spacing: Metrics.space4

                                    Repeater {
                                        model: [["Address", "192.168.1.24"], ["Speed", "866 Mbit/s"], ["Security", "WPA3"]]

                                        Item {
                                            required property var modelData

                                            width: parent.width
                                            height: Metrics.lineBody

                                            Text {
                                                text: parent.modelData[0]
                                                color: Theme.muted
                                                font.family: Metrics.fontUi
                                                font.pixelSize: Metrics.textLabel
                                            }

                                            Text {
                                                anchors.right: parent.right
                                                text: parent.modelData[1]
                                                color: Theme.text
                                                font.family: Metrics.fontMono
                                                font.pixelSize: Metrics.textLabel
                                            }
                                        }
                                    }

                                    Button {
                                        text: "Forget"
                                    }
                                }
                            }
                        }
                    }

                    // A network that does not show its name.
                    ListRow {
                        icon: "plus"
                        text: "Other network"

                        Column {
                            x: Metrics.padRow
                            height: visible ? implicitHeight + Metrics.space8 : 0
                            visible: root.wifiState === "hidden"
                            spacing: Metrics.space8

                            TextField {
                                width: root._inner - 2 * Metrics.padRow
                                placeholderText: "Name"
                            }

                            Row {
                                spacing: Metrics.space8

                                TextField {
                                    width: root._inner - 2 * Metrics.padRow - other.width - parent.spacing
                                    placeholderText: "Password"
                                    echoMode: TextInput.Password
                                }

                                Button {
                                    id: other

                                    highlighted: true
                                    text: "Join"
                                }
                            }
                        }
                    }
                }

                // The search found no network.
                Off {
                    icon: "wifi"
                    visible: root.wifiOn && root.wifiState === "none"
                }

                Searching {
                    visible: root.wifiOn && root.wifiState === "searching"
                }

                Off {
                    icon: "wifiOff"
                    visible: !root.wifiOn || root.wifiState === "blocked"
                }
            }
        }
    }

    Page {
        id: bluetoothPage

        active: root.page === "bluetooth"

        Loader {
            active: bluetoothPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Bluetooth"
                    onBack: root.page = "main"

                    Switch {
                        checked: root.bluetoothOn && root._bluetooth
                        enabled: root._bluetooth
                        onToggled: root.bluetoothOn = checked

                        Accessible.name: "Bluetooth"
                    }
                }

                InlineMessage {
                    width: root._inner
                    visible: !root._bluetooth
                    text: "This computer has no Bluetooth."
                }

                SearchField {
                    id: bluetoothSearch

                    width: root._inner
                    visible: root.bluetoothOn && root._bluetooth && !["none", "searching"].includes(root.bluetoothState)
                    placeholderText: "Search devices"
                    onTextChanged: if (root.bluetoothQuery !== text)
                        root.bluetoothQuery = text

                    Binding {
                        target: bluetoothSearch
                        property: "text"
                        value: root.bluetoothQuery
                    }
                }

                EmptyState {
                    width: root._inner
                    visible: root.bluetoothOn && root._bluetooth && !["none", "searching"].includes(root.bluetoothState) && root._bluetoothFilter !== "" && root._filteredDevices.length === 0
                    iconName: "search"
                    text: "No matching devices."

                    Button {
                        text: "Clear search"
                        onClicked: root.bluetoothQuery = ""
                    }
                }

                Column {
                    width: root._inner
                    visible: root.bluetoothOn && root._bluetooth && !["none", "searching"].includes(root.bluetoothState) && (root._bluetoothFilter === "" || root._filteredDevices.length > 0)

                    Repeater {
                        model: root._filteredDevices

                        ListRow {
                            id: device

                            required property var modelData

                            icon: modelData.icon
                            text: modelData.name
                            value: modelData.battery > 0 ? modelData.battery + "%" : ""
                            selected: modelData.connected
                            busy: modelData.name === root.pairing
                            onClicked: if (!modelData.connected)
                                root.pairing = root.pairing === modelData.name ? "" : modelData.name

                            // The row shows one item below it, so the parts are in a column.
                            Column {
                                width: root._inner

                                // The code to compare with the code on the device.
                                Row {
                                    x: Metrics.padRow
                                    height: visible ? implicitHeight + Metrics.space8 : 0
                                    spacing: Metrics.space4
                                    visible: device.modelData.name === root.pairing

                                    Repeater {
                                        model: root.pairingCode.split("")

                                        Keycap {
                                            required property string modelData

                                            anchors.verticalCenter: parent.verticalCenter
                                            text: modelData
                                        }
                                    }

                                    Item {
                                        width: Metrics.space8
                                        height: 1
                                    }

                                    Button {
                                        // A device with keys gets the code from the keys, so it has no button.
                                        visible: root.bluetoothState !== "pin"
                                        highlighted: true
                                        text: "Pair"
                                        onClicked: root.pairing = ""
                                    }
                                }

                                Problem {
                                    shown: root.bluetoothState === "pin" && device.modelData.name === root.pairing
                                    text: "Type the code on the device. Then press Enter."
                                }

                                Problem {
                                    shown: root.bluetoothState === "failed" && device.modelData.name === "Mouse"
                                    text: "Mouse did not connect."
                                    action: "Try again"
                                }

                                // The two actions for a device that the computer knows.
                                Row {
                                    x: Metrics.padRow
                                    height: visible ? implicitHeight + Metrics.space8 : 0
                                    visible: root.bluetoothState === "forget" && device.modelData.name === "Keyboard"
                                    spacing: Metrics.space8

                                    Button {
                                        text: "Disconnect"
                                    }

                                    Button {
                                        text: "Forget"
                                    }
                                }
                            }
                        }
                    }
                }

                Off {
                    icon: "bluetooth"
                    visible: (!root.bluetoothOn && root._bluetooth) || root.bluetoothState === "none"
                }

                Searching {
                    visible: root.bluetoothOn && root.bluetoothState === "searching"
                }
            }
        }
    }

    Page {
        id: soundPage

        active: root.page === "sound"

        Loader {
            active: soundPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Sound"
                    onBack: root.page = "main"
                }

                Segmented {
                    label: "Sound"
                    options: [
                        {
                            "value": "output",
                            "text": "Output"
                        },
                        {
                            "value": "input",
                            "text": "Input"
                        },
                        {
                            "value": "apps",
                            "text": "Apps"
                        }
                    ]
                    value: root.soundTab
                    onPicked: value => root.soundTab = value
                }

                InlineMessage {
                    width: root._inner
                    visible: root.soundState === "unavailable"
                    kind: "error"
                    text: "The sound service does not run."

                    Button {
                        text: "Start"
                    }
                }

                // No device, or no app that plays.
                Off {
                    icon: root.soundTab === "input" ? "microphone" : "volumeMute"
                    visible: root.soundState === "none"
                }

                Column {
                    width: root._inner
                    visible: root.soundTab === "output" && root.soundState === ""

                    Repeater {
                        model: [["headphones", "Buds"], ["screen", "Display"], ["volume", "Speakers"]]

                        ListRow {
                            required property var modelData

                            icon: modelData[0]
                            text: modelData[1]
                            selected: modelData[1] === root.output
                            onClicked: root.output = modelData[1]
                        }
                    }
                }

                Column {
                    width: root._inner
                    spacing: Metrics.gap
                    visible: root.soundTab === "input" && root.soundState === ""

                    Column {
                        width: parent.width

                        Repeater {
                            model: ["Webcam microphone", "Buds"]

                            ListRow {
                                required property string modelData

                                icon: "microphone"
                                text: modelData
                                selected: modelData === root.input
                                onClicked: root.input = modelData
                            }
                        }
                    }

                    // The level of the input at this time.
                    Meter {
                        x: Metrics.padRow
                        width: parent.width - 2 * Metrics.padRow
                        value: root.inputLevel
                        color: Theme.success
                    }
                }

                Column {
                    width: root._inner
                    spacing: Metrics.gap
                    visible: root.soundTab === "apps" && root.soundState === ""

                    Repeater {
                        model: [["music", "Music", 0.84], ["globe", "Firefox", 0.45], ["chat", "Messages", 0.6]]

                        BigSlider {
                            required property var modelData

                            width: root._inner
                            iconName: modelData[0]
                            label: modelData[1]
                            value: modelData[2]
                        }
                    }
                }
            }
        }
    }

    Page {
        id: nightPage

        active: root.page === "night"

        Loader {
            active: nightPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Night light"
                    onBack: root.page = "main"

                    Switch {
                        checked: root.nightOn
                        onToggled: root.nightOn = checked

                        Accessible.name: "Night light"
                    }
                }

                // The fill shows how warm the colors are.
                BigSlider {
                    width: root._inner
                    enabled: root.nightOn
                    opacity: enabled ? 1 : Theme.disabled
                    iconName: "bulb"
                    value: 0.55

                    Accessible.name: "Warmth"
                }

                Segmented {
                    enabled: root.nightOn
                    opacity: enabled ? 1 : Theme.disabled
                    label: "Time"
                    options: [
                        {
                            "value": "sun",
                            "text": "Sunset to sunrise"
                        },
                        {
                            "value": "hours",
                            "text": "Your hours"
                        },
                        {
                            "value": "always",
                            "text": "Always"
                        }
                    ]
                    value: root.nightSchedule
                    onPicked: value => root.nightSchedule = value
                }

                Column {
                    width: root._inner
                    visible: root.nightSchedule === "hours"
                    enabled: root.nightOn
                    opacity: enabled ? 1 : Theme.disabled

                    ListRow {
                        icon: "moon"
                        text: "Start"
                        value: "21:00"
                    }

                    ListRow {
                        icon: "sun"
                        text: "End"
                        value: "07:00"
                    }
                }
            }
        }
    }

    Page {
        id: powerPage

        active: root.page === "power"

        Loader {
            active: powerPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Power"
                    onBack: root.page = "main"
                }

                // The level of the battery, and the time that is left.
                Row {
                    x: Metrics.padRow
                    spacing: Metrics.space12

                    Icon {
                        id: cell

                        anchors.verticalCenter: parent.verticalCenter
                        name: root.charging ? "batteryCharging" : "battery"
                        color: root.battery < 0.2 && !root.charging ? Theme.warning : Theme.muted
                    }

                    Meter {
                        anchors.verticalCenter: parent.verticalCenter
                        width: root._inner - 2 * Metrics.padRow - cell.width - level.width - left.width - 3 * parent.spacing
                        value: root.battery
                        color: root.charging ? Theme.success : root.battery < 0.2 ? Theme.warning : Theme.accent
                    }

                    Text {
                        id: level

                        anchors.verticalCenter: parent.verticalCenter
                        text: Math.round(root.battery * 100) + " %"
                        color: Theme.text
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textLabel
                    }

                    Text {
                        id: left

                        anchors.verticalCenter: parent.verticalCenter
                        text: root.charging ? "Full in 40 min" : root.battery < 0.2 ? "25 min" : "3 h 20 min"
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textLabel
                    }
                }

                InlineMessage {
                    width: root._inner
                    visible: root.powerDegraded
                    kind: "warning"
                    text: "Performance is reduced while the device is warm."
                }

                Column {
                    width: root._inner

                    Repeater {
                        model: [["saver", "Power saver", "leaf"], ["balanced", "Balanced", "tune"], ["performance", "Performance", "bolt"]]

                        ListRow {
                            required property var modelData
                            // The computer gives no full power on a low battery.
                            readonly property bool off: modelData[0] === "performance" && root.battery < 0.2 && !root.charging

                            icon: modelData[2]
                            text: modelData[1]
                            selected: modelData[0] === root.powerMode
                            enabled: !off
                            opacity: off ? Theme.disabled : 1
                            onClicked: root.powerMode = modelData[0]
                        }
                    }
                }

                ListRow {
                    icon: "battery"
                    text: "Battery details"
                    value: Math.round(root.battery * 100) + " %"
                    onClicked: root.page = "battery"
                }
            }
        }
    }

    Page {
        id: darkModePage

        active: root.page === "darkmode"

        Loader {
            active: darkModePage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Dark mode"
                    onBack: root.page = "main"
                }

                Rectangle {
                    width: root._inner
                    height: darkSummary.implicitHeight + 2 * Metrics.space12
                    radius: Metrics.radiusCard
                    color: Theme.card

                    Row {
                        id: darkSummary

                        x: Metrics.space12
                        y: Metrics.space12
                        width: parent.width - 2 * Metrics.space12
                        spacing: Metrics.space12

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: root.colorMode === "light" ? "sun" : "moon"
                            size: Metrics.iconLarge
                            color: Theme.accent
                        }

                        Column {
                            width: parent.width - Metrics.iconLarge - darkChip.width - 2 * parent.spacing
                            spacing: Metrics.space2

                            Text {
                                width: parent.width
                                text: root.colorMode === "light" ? "Light surface" : "Dark surface"
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightStrong
                            }

                            Text {
                                width: parent.width
                                text: "Colors and wallpaper stay unchanged."
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                color: Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textCaption
                            }
                        }

                        Chip {
                            id: darkChip

                            anchors.verticalCenter: parent.verticalCenter
                            text: root.colorMode === "system" ? "System" : root.colorMode === "light" ? "Light" : "Dark"
                            tone: "accent"
                        }
                    }
                }

                Column {
                    width: root._inner

                    Repeater {
                        model: [
                            {
                                "mode": "light",
                                "icon": "sun",
                                "title": "Light",
                                "desc": "Bright surface"
                            },
                            {
                                "mode": "dark",
                                "icon": "moon",
                                "title": "Dark",
                                "desc": "Glass or solid"
                            },
                            {
                                "mode": "system",
                                "icon": "screen",
                                "title": "Follow system",
                                "desc": "System preference"
                            }
                        ]

                        ListRow {
                            required property var modelData

                            icon: modelData.icon
                            text: modelData.title
                            value: modelData.desc
                            selected: root.colorMode === modelData.mode
                            onClicked: {
                                root.colorMode = modelData.mode;
                                root.darkMode = modelData.mode !== "light";
                            }
                        }
                    }
                }
            }
        }
    }

    Page {
        id: airplanePage

        active: root.page === "airplane"

        Loader {
            active: airplanePage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Airplane mode"
                    onBack: root.page = "main"

                    Switch {
                        checked: root.airplane
                        onToggled: root.airplane = checked

                        Accessible.name: "Airplane mode"
                    }
                }

                Rectangle {
                    width: root._inner
                    height: airplaneCard.implicitHeight + 2 * Metrics.space12
                    radius: Metrics.radiusCard
                    color: Theme.card

                    Column {
                        id: airplaneCard

                        x: Metrics.space12
                        y: Metrics.space12
                        width: parent.width - 2 * Metrics.space12
                        spacing: Metrics.space4

                        Item {
                            width: parent.width
                            height: Metrics.lineRow

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.airplane ? "Wireless radios are off" : "Wireless radios are ready"
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textBody
                                font.weight: Metrics.weightStrong
                            }

                            Chip {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.airplane ? "On" : "Off"
                                tone: root.airplane ? "accent" : "neutral"
                            }
                        }

                        Text {
                            width: parent.width
                            text: root.airplane ? "Wi-Fi and mobile broadband are off. Bluetooth can stay on for headphones." : "Turn off Wi-Fi, Bluetooth and mobile broadband together."
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textCaption
                        }
                    }
                }

                InlineMessage {
                    width: root._inner
                    visible: root.airplane && root.airplaneBluetooth
                    text: "Bluetooth stays on while airplane mode is active."
                }

                Button {
                    visible: root.airplane && root.airplaneRestore
                    text: "Restore previous radio settings"
                    onClicked: {
                        root.airplane = false;
                        root.airplaneRestore = false;
                    }
                }

                Column {
                    width: root._inner

                    ListRow {
                        icon: root.airplane ? "wifiOff" : "wifi"
                        text: "Wi-Fi"
                        value: root.airplane ? "Off" : (root.wifiOn ? "On" : "Off")
                        selected: !root.airplane && root.wifiOn
                    }

                    ListRow {
                        icon: "bluetooth"
                        text: "Bluetooth"
                        value: (!root.airplane && root.bluetoothOn) || root.airplaneBluetooth ? "On" : "Off"
                        selected: (!root.airplane && root.bluetoothOn) || root.airplaneBluetooth
                    }

                    ListRow {
                        icon: "network"
                        text: "Mobile broadband"
                        value: root.airplane ? "Off" : "Ready"
                        selected: false
                    }
                }

                Text {
                    x: Metrics.padRow
                    width: root._inner - 2 * Metrics.padRow
                    text: "Wired connections stay connected."
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                }
            }
        }
    }

    Page {
        id: batteryPage

        active: root.page === "battery"

        Loader {
            active: batteryPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Battery"
                    onBack: root.page = "main"
                }

                InlineMessage {
                    width: root._inner
                    visible: root.battery < 0.2 && !root.charging
                    kind: "warning"
                    text: "Battery is low. Connect a charger or use Power saver."

                    Button {
                        text: "Use Power saver"
                        onClicked: root.powerMode = "saver"
                    }
                }

                Rectangle {
                    width: root._inner
                    height: batteryCard.implicitHeight + 2 * Metrics.space12
                    radius: Metrics.radiusCard
                    color: Theme.card

                    Column {
                        id: batteryCard

                        x: Metrics.space12
                        y: Metrics.space12
                        width: parent.width - 2 * Metrics.space12
                        spacing: Metrics.space8

                        Item {
                            width: parent.width
                            height: Metrics.lineTitle

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Math.round(root.battery * 100) + " %"
                                textFormat: Text.PlainText
                                color: Theme.text
                                font.family: Metrics.fontMono
                                font.pixelSize: Metrics.textTitle
                                font.weight: Metrics.weightStrong
                            }

                            Chip {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.charging ? "Charging" : root.battery < 0.2 ? "Low battery" : "On battery"
                                tone: root.charging ? "success" : root.battery < 0.2 ? "warning" : "accent"
                            }
                        }

                        Text {
                            width: parent.width
                            text: root.charging ? "Charging, full in 40 min." : root.battery < 0.2 ? "25 min remaining." : "3 h 20 min remaining."
                            textFormat: Text.PlainText
                            color: Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                        }

                        Meter {
                            width: parent.width
                            value: root.battery
                            color: root.charging ? Theme.success : root.battery < 0.2 ? Theme.warning : Theme.accent
                        }

                        Column {
                            width: parent.width
                            spacing: Metrics.space4

                            Repeater {
                                model: [["Battery health", "94 % of design capacity"], [root.charging ? "Charging rate" : "Power draw", root.charging ? "42.0 W" : "11.4 W"], ["Energy remaining", root.battery < 0.2 ? "7.0 of 58.6 Wh" : "48.2 of 58.6 Wh"]]

                                Item {
                                    required property var modelData

                                    width: parent.width
                                    height: Metrics.lineBody

                                    Text {
                                        text: modelData[0]
                                        textFormat: Text.PlainText
                                        color: Theme.muted
                                        font.family: Metrics.fontUi
                                        font.pixelSize: Metrics.textLabel
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        text: modelData[1]
                                        textFormat: Text.PlainText
                                        color: Theme.text
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textLabel
                                    }
                                }
                            }
                        }
                    }
                }

                ListRow {
                    icon: root.powerMode === "saver" ? "leaf" : root.powerMode === "performance" ? "bolt" : "tune"
                    text: "Power profile"
                    value: root.powerMode === "saver" ? "Power saver" : root.powerMode === "performance" ? "Performance" : "Balanced"
                    onClicked: root.page = "power"
                }

                Column {
                    width: root._inner
                    spacing: Metrics.space2

                    Text {
                        x: Metrics.padRow
                        text: "Connected devices"
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrong
                    }

                    ListRow {
                        icon: "headphones"
                        text: "Buds"
                        value: "80 %"
                    }

                    ListRow {
                        icon: "keyboard"
                        text: "Keyboard"
                        value: "55 %"
                    }
                }
            }
        }
    }

    Page {
        id: wallpaperPage

        active: root.page === "wallpaper"

        Loader {
            active: wallpaperPage.made

            sourceComponent: Column {
                width: root._inner
                spacing: Metrics.gap

                PanelHeader {
                    width: root._inner
                    text: "Wallpaper"
                    onBack: root.page = "main"
                }

                Rectangle {
                    width: root._inner
                    height: wallCard.implicitHeight + 2 * Metrics.space12
                    radius: Metrics.radiusCard
                    color: Theme.card

                    Column {
                        id: wallCard

                        x: Metrics.space12
                        y: Metrics.space12
                        width: parent.width - 2 * Metrics.space12
                        spacing: Metrics.space10

                        Item {
                            width: parent.width
                            height: Math.max(wallHeading.implicitHeight, wallFitChip.implicitHeight)

                            Column {
                                id: wallHeading

                                anchors.left: parent.left
                                anchors.right: wallFitChip.left
                                anchors.rightMargin: Metrics.space8
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Metrics.space2

                                Text {
                                    width: parent.width
                                    text: root.wallpaperName
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textBody
                                    font.weight: Metrics.weightStrong
                                }

                                Text {
                                    width: parent.width
                                    text: "Wallpaper for all displays"
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: Theme.muted
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textCaption
                                }
                            }

                            Chip {
                                id: wallFitChip

                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.wallpaperFit
                            }
                        }

                        // Tokenized preview swatch representing the active wallpaper scene.
                        Rectangle {
                            width: parent.width
                            height: Math.round(width * 9 / 16)
                            radius: Metrics.radiusControl
                            color: Theme.desktop
                            border.width: Metrics.lineWidth
                            border.color: Theme.line
                            clip: true

                            Rectangle {
                                x: parent.width * 0.48
                                y: -parent.height * 0.35
                                width: parent.width * 0.72
                                height: width
                                radius: width / 2
                                opacity: 0.28
                                color: Theme.spectrum[0]
                            }

                            Rectangle {
                                x: -parent.width * 0.15
                                y: parent.height * 0.42
                                width: parent.width * 0.85
                                height: width * 0.65
                                radius: Metrics.radiusSurface
                                opacity: 0.22
                                color: Theme.spectrum[2]
                            }

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: parent.height * 0.56
                                width: parent.width * 0.64
                                height: parent.height * 0.55
                                radius: Metrics.radiusSurface
                                opacity: 0.18
                                color: Theme.accent
                            }
                        }

                        Button {
                            highlighted: true
                            icon.name: "image"
                            text: "Choose wallpaper"
                        }
                    }
                }

                Column {
                    width: root._inner

                    ListRow {
                        icon: "screen"
                        text: "Display wallpapers"
                        value: "Shared"
                    }

                    ListRow {
                        icon: "palette"
                        text: "Style settings"
                        value: "Appearance"
                    }
                }
            }
        }
    }
}
