// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// The window of Facet, the one settings app of the Phosphor suite, in the Phosphor design language.
// It is a mockup: the values are fixed and no control changes a real setting. It shows the
// navigation tree of phosphor-works-archive/workspace#96 and one page for each kind of page.
//
// Each app adds its settings as a module. `modules` is the set of modules that the mockup has, so a
// story shows the window of one desktop. Plasma has "placement" and "plasmazones". The Phosphor
// desktop has "placement", "phosphor" and "lambent". "afterglow" is the terminal and "mullion" is the layout editor,
// on each of them.
//
// The sidebar is in the order of subjects, not of apps. A heading names each subject, and a heading
// with no page does not show. The list has two levels at most: a parent with an arrow shows a list
// of its own. A page that has parts shows them as tabs below its name. A module can add a tab to
// the page of a different module, and a section to it.
WindowFrame {
    id: root

    property string page: "snapping-general"
    property string tab
    property string filter
    // The state that a page shows: "", or a name that the page knows, for example "empty".
    property string variant
    property bool dirty: false
    // The dialog on top of the page: "curve", "pack", "picker", "confirm", "new", "terminal" or "effects", or no text for no dialog. `dialogVariant` goes to it.
    property string dialog
    property string dialogVariant
    property var modules: ["placement", "plasmazones", "afterglow", "mullion"]
    // The placement modes that are on. "monocle" is an example of a mode that comes from a package of its own.
    property var modes: ["snapping", "tiling", "scrolling"]
    // "stopped" shows the message for a host that does not run.
    property string host
    // The state of the module of the current page: "loading", "stopped" or "refused". No text
    // shows the page.
    property string moduleState

    readonly property var moduleNames: ({
            "placement": "Window placement",
            "plasmazones": "PlasmaZones",
            "phosphor": "Phosphor",
            "lambent": "Lambent",
            "afterglow": "Afterglow",
            "mullion": "Mullion"
        })

    // The entries of the modules that the window has.
    readonly property var nav: SettingsNav.entries(modules, modes).map(entry => entry.id === "about" && news > 0 ? Object.assign({}, entry, {
            "count": news
        }) : entry)

    // The entry of the current page. `parent` is the name of its drill parent, and `module` is the
    // module that has the page.
    readonly property var entry: {
        for (const item of nav) {
            if (item.id === page)
                return item;
            for (const child of item.children ?? []) {
                if (child.id === page)
                    return Object.assign({
                        "parent": item.text,
                        "module": item.module
                    }, child);
            }
        }
        return ({
                "text": ""
            });
    }
    readonly property var tabs: entry.tabs ?? []
    readonly property string moduleName: moduleNames[entry.module ?? ""] ?? "Facet"
    // A task that starts from a page has its own name, after the name of the page.
    readonly property string task: page === "rules" && variant === "wizard" ? "New rule" : page === "about" && notes ? "What's new" : ""
    // The release notes are a page that opens from About.
    readonly property bool notes: ["whatsnew", "search", "fixed", "none", "failed"].includes(variant)
    // The number of apps that have a release that the user did not see. About shows it.
    property int news: 0
    readonly property string currentTab: tab !== "" ? tab : tabs[0] ?? ""

    // The pages that have a picture or a list of their own. SettingsPage shows each other page.
    readonly property string _pageFile: {
        if (page === "rules" && variant === "wizard")
            return "PzWizardPage.qml";
        if (page === "about" && notes)
            return "FcWhatsNewPage.qml";
        const files = SettingsNav.files;
        const id = page + "/" + currentTab;
        return files[id] ?? files[page] ?? (SettingsModel.pages[id] ?? SettingsModel.pages[page] ? "SettingsPage.qml" : "");
    }

    // The state of a story is for one page, so it goes away with the page.
    function open(id: string) {
        variant = "";
        moduleState = "";
        tab = "";
        page = id;
    }

    // A capture is a test. It fails when a text of the window breaks a rule of the settings.
    Component.onCompleted: {
        if (Session.capture)
            Qt.callLater(() => SettingsCheck.item(root).forEach(defect => console.warn(defect)));
    }

    implicitWidth: 1040
    // A story that shows each row of a page sets `whole`. The window is then as high as its page.
    property bool whole: false

    implicitHeight: whole && body.item ? Math.max(780, titleHeight + bodyScroll.y + body.item.implicitHeight + Metrics.space24 + applyBar.height) : 780
    icon: "facet"
    title: "Settings"
    focused: true

    Rectangle {
        id: side

        width: Metrics.sidebarWidth
        height: parent.height
        color: Theme.sidebar

        SearchField {
            id: search

            x: Metrics.pad
            y: Metrics.space4
            width: parent.width - 2 * Metrics.pad
            text: root.filter
        }

        // The list is longer than the window when many apps add pages, so it scrolls. The current
        // page stays in view.
        Flickable {
            id: listView

            function reveal() {
                const row = list.currentItem;
                if (!row || contentHeight <= height)
                    return;
                const top = row.mapToItem(list, 0, 0).y;
                if (top < contentY + Metrics.space24)
                    contentY = Math.max(0, top - Metrics.space24);
                else if (top + row.height > contentY + height - Metrics.space24)
                    contentY = Math.min(contentHeight - height, top + row.height - height + Metrics.space24);
            }

            x: Metrics.space8
            y: search.y + search.height + Metrics.gap
            width: parent.width - 2 * Metrics.space8
            height: parent.height - y - Metrics.space8
            contentHeight: list.height
            clip: true
            // The software renderer draws the pictures of the render tests, and it does not clip
            // an icon. The layer cuts the list at the edge of the view.
            layer.enabled: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {}

            NavList {
                id: list

                width: listView.width
                filter: search.text
                current: root.page
                model: root.nav
                onPicked: id => {
                    root.open(id);
                }
                onCurrentItemChanged: Qt.callLater(listView.reveal)
                onHeightChanged: Qt.callLater(listView.reveal)
            }
        }
    }

    Item {
        id: pageArea

        anchors.left: side.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: applyBar.top
        clip: true

        Row {
            id: heading

            x: Metrics.pageMargin
            y: Metrics.space8
            spacing: Metrics.space8

            Text {
                visible: text !== " /"
                text: (root.task !== "" ? root.entry.text : root.entry.parent ?? "") + " /"
                color: Theme.muted
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textTitle
                font.weight: Metrics.weightBody
            }

            Text {
                text: root.task !== "" ? root.task : root.entry.text
                color: Theme.text
                font.family: Metrics.fontUi
                font.pixelSize: Metrics.textTitle
                font.weight: Metrics.weightStrong
            }
        }

        TabBar {
            id: tabBar

            x: Metrics.pageMargin
            y: heading.y + heading.height + Metrics.space12
            visible: root.tabs.length > 1
            currentIndex: Math.max(0, root.tabs.indexOf(root.currentTab))

            Repeater {
                model: root.tabs

                TabButton {
                    required property string modelData

                    width: implicitWidth
                    text: modelData
                    onClicked: root.tab = modelData
                }
            }
        }

        // A module changes the settings file of its host when the host does not run. The host
        // reads the file when it starts.
        InlineMessage {
            id: hostMessage

            x: Metrics.pageMargin
            y: (tabBar.visible ? tabBar.y + tabBar.height : heading.y + heading.height) + Metrics.space20
            width: Math.min(pageArea.width - 2 * Metrics.pageMargin, Metrics.pageWidth)
            visible: root.host === "stopped" && root.moduleState === ""
            text: "PlasmaZones does not run. It uses the changes when it starts."

            Button {
                text: "Start"
            }
        }

        Flickable {
            id: bodyScroll

            x: Metrics.pageMargin
            y: hostMessage.visible ? hostMessage.y + hostMessage.height + Metrics.space20 : hostMessage.y
            width: pageArea.width - 2 * Metrics.pageMargin
            height: pageArea.height - y
            contentWidth: width
            contentHeight: body.item && body.item.implicitHeight > 0 ? Math.max(height, body.item.implicitHeight + Metrics.space24) : height
            clip: true
            // As for the sidebar: the layer cuts the icons at the edge of the page. But the software
            // renderer cuts the top of some letters in a layer. A page that does not scroll has the
            // layer only below a dialog.
            layer.enabled: root.dialog !== "" || (!root.whole && contentHeight - height > 1)
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {}

            Connections {
                target: root
                function onPageChanged() {
                    bodyScroll.contentY = 0;
                }
                function onCurrentTabChanged() {
                    bodyScroll.contentY = 0;
                }
            }

            Loader {
                id: body

                width: bodyScroll.width
                height: Math.max(bodyScroll.height, item ? item.implicitHeight : 0)
                source: root.moduleState !== "" ? "" : root._pageFile

                Connections {
                    target: body.item
                    ignoreUnknownSignals: true
                    function onOpened(name) {
                        root.open(SettingsNav.idOf(name));
                    }
                    function onTurned(mode, on) {
                        root.modes = root.modes.filter(other => other !== mode).concat(on ? [mode] : []);
                    }
                }

                onLoaded: {
                    if (item.page !== undefined)
                        item.page = Qt.binding(() => root.page);
                    if (item.variant !== undefined)
                        item.variant = Qt.binding(() => root.variant);
                    if (item.tab !== undefined)
                        item.tab = Qt.binding(() => root.currentTab);
                    if (item.modules !== undefined)
                        item.modules = Qt.binding(() => root.modules);
                    if (item.modes !== undefined)
                        item.modes = Qt.binding(() => root.modes);
                }

                EmptyState {
                    anchors.centerIn: parent
                    visible: body.status !== Loader.Ready && root.moduleState === ""
                    iconName: root.entry.icon ?? ""
                    text: "This page is not in the mockup"
                }

                // Facet loads a module when the user opens one of its pages.
                Spinner {
                    anchors.centerIn: parent
                    visible: root.moduleState === "loading"
                    size: 24
                }

                // A module that stopped Facet at its last start does not load again. The user can
                // try it one more time.
                EmptyState {
                    anchors.centerIn: parent
                    visible: root.moduleState === "stopped"
                    iconName: "warning"
                    text: "%1: the settings stopped at the last start".arg(root.moduleName)

                    Button {
                        text: "Try again"
                    }
                }

                // A module for a different version of Facet does not load.
                EmptyState {
                    anchors.centerIn: parent
                    visible: root.moduleState === "refused"
                    iconName: "warning"
                    text: "%1: the settings are for a newer version of Facet".arg(root.moduleName)
                }
            }
        }
    }

    // The bar for a change that the user did not apply. It has no sentence: the two buttons tell
    // what the user can do.
    Rectangle {
        id: applyBar

        anchors.left: side.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: root.dirty ? Metrics.barHeight + Metrics.space12 : 0
        color: Theme.card
        clip: true

        Behavior on height {
            enabled: !Session.capture

            FlowSpring {}
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: Metrics.pageMargin
            y: (Metrics.barHeight + Metrics.space12 - height) / 2
            spacing: Metrics.gap

            Button {
                flat: true
                text: "Discard"
                onClicked: root.dirty = false
            }

            Button {
                highlighted: true
                text: "Apply"
                onClicked: root.dirty = false
            }
        }
    }

    // A dialog covers the window with the shade and is in the center.
    Rectangle {
        anchors.fill: parent
        visible: root.dialog !== ""
        color: Theme.shade

        Loader {
            anchors.centerIn: parent
            source: ({
                    "curve": "PzCurveDialog.qml",
                    "pack": "PzPackDialog.qml",
                    "picker": "PzPickerDialogs.qml",
                    "confirm": "PzConfirmDialogs.qml",
                    "new": "PzNewDialogs.qml",
                    "terminal": "TerminalSettingsDialogs.qml",
                    "effects": "TerminalEffectDialog.qml"
                })[root.dialog] ?? ""
            onLoaded: {
                if (root.dialogVariant !== "")
                    item.variant = Qt.binding(() => root.dialogVariant);
            }
        }
    }
}
