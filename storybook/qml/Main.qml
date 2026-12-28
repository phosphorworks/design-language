// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtCore
import QtQuick
import QtQuick.Controls
import Phosphor.Design

// The window of the storybook. The stories are at the left. The toolbar that sets the design tokens
// is at the top. The story fills the remaining area.
//
// `Session` comes from the host. It stays during a reload. No object in this file stays.
Rectangle {
    id: window
    // The logos of the apps that the stories show. Phosphor.Design holds only the logo of the suite, and each app
    // registers its own.
    Component.onCompleted: {
        Icons.register("facet", {
            "box": [240, 240, 544],
            "d": "M554.7 408.9L615.1 469.3L615.1 554.7L554.7 615.1L469.3 615.1L408.9 554.7L408.9 469.3L469.3 408.9ZM469.3 392.2L512 250.5L554.7 392.2ZM566.5 397.1L696.9 327.1L626.9 457.5ZM631.8 469.3L773.5 512L631.8 554.7ZM626.9 566.5L696.9 696.9L566.5 626.9ZM554.7 631.8L512 773.5L469.3 631.8ZM457.5 626.9L327.1 696.9L397.1 566.5ZM392.2 554.7L250.5 512L392.2 469.3ZM397.1 457.5L327.1 327.1L457.5 397.1Z"
        });
        Icons.register("afterglow", {
            "box": [222, 222, 580],
            "d": "M512 230C484 410 394 650 286 794C336 614 424 374 512 230ZM512 230C600 374 688 614 738 794C630 650 540 410 512 230ZM298 486C340 564 416 600 492 604C478 620 466 628 450 626C372 616 312 566 298 486ZM532 604C608 600 684 564 726 486C712 566 652 616 574 626C558 628 546 620 532 604Z"
        });
    }

    property string filter: ""
    readonly property var current: Session.stories.find(story => story.id === Session.story) ?? null
    // The stories in the structure that the sidebar uses: each group is a category that contains
    // its stories.
    readonly property var navModel: {
        const groups = [];
        for (const story of Session.stories) {
            let group = groups.find(g => g.text === story.group);
            if (!group) {
                group = {
                    "text": story.group,
                    "children": []
                };
                groups.push(group);
            }
            group.children.push({
                "id": story.id,
                "text": story.name
            });
        }
        return groups;
    }

    color: Theme.desktop

    // The closed categories. The value stays between reloads and runs.
    Settings {
        id: remembered

        category: "sidebar"
        property string collapsed
    }

    // The toolbar writes to Session, and Session sets the tokens. After a reload, the tokens get
    // their values from Session again. Thus the values of the toolbar stay.
    Binding {
        target: Theme
        property: "scheme"
        value: Session.globals.scheme
    }
    Binding {
        target: Theme
        property: "accentName"
        value: Session.globals.accent
    }
    Binding {
        target: Theme
        property: "glow"
        value: Session.globals.glow
    }
    Binding {
        target: Theme
        property: "material"
        value: Session.globals.material
    }
    Binding {
        target: Metrics
        property: "corners"
        value: Session.globals.corners
    }
    Binding {
        target: Metrics
        property: "uiFont"
        value: Session.globals.uiFont
    }
    Binding {
        target: Metrics
        property: "monoFont"
        value: Session.globals.monoFont
    }
    Binding {
        target: Metrics
        property: "density"
        value: Session.globals.density
    }
    Binding {
        target: Metrics
        property: "textScale"
        value: Session.globals.textScale / 100
    }
    Binding {
        target: Motion
        property: "preset"
        value: Session.globals.motion
    }
    Binding {
        target: Motion
        property: "slow"
        value: Session.globals.slow
    }

    Rectangle {
        id: side

        width: 236
        height: parent.height
        color: Theme.sidebar

        Row {
            id: brand

            x: 18
            y: 16
            spacing: 10

            Icon {
                name: "phosphor"
                size: 22
                color: Theme.logo
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "Storybook"
                font.pixelSize: Metrics.textHeading
                font.weight: Metrics.weightStrong
            }
        }

        TextField {
            id: search

            anchors.top: brand.bottom
            anchors.topMargin: 14
            x: 12
            width: parent.width - 24
            implicitHeight: 34
            placeholderText: "Search"
            font.pixelSize: Metrics.textBody
            onTextChanged: window.filter = text.trim().toLowerCase()
        }

        Flickable {
            anchors.top: search.bottom
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            x: 12
            width: parent.width - 24
            contentHeight: nav.height + 12
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {}

            NavList {
                id: nav

                width: parent.width
                model: window.navModel
                current: Session.story
                filter: window.filter
                onPicked: id => Session.story = id
                // A capture gives the same picture each time, so it ignores the closed categories
                // of the last run.
                Component.onCompleted: if (!Session.capture && remembered.collapsed !== "")
                    collapsed = remembered.collapsed.split("|")
                onCollapsedChanged: if (!Session.capture)
                    remembered.collapsed = collapsed.join("|")
            }
        }
    }

    Flow {
        id: toolbar

        anchors.left: side.right
        anchors.right: parent.right
        anchors.leftMargin: 28
        anchors.rightMargin: 20
        y: 14
        spacing: 14

        Label {
            height: Metrics.controlHeight
            rightPadding: 14
            verticalAlignment: Text.AlignVCenter
            text: window.current ? window.current.name : ""
            font.pixelSize: Metrics.textTitle
            font.weight: Metrics.weightStrong
            font.letterSpacing: -0.3
        }

        // A preset with a "dark" key gives the mode, so the scheme choice shows only without one.
        // Only such a preset puts the key in the palette. With the colors of the wallpaper and a
        // preset without the key, the scheme still gives the mode.
        Segmented {
            label: "Scheme"
            visible: Theme.palette.dark === undefined
            options: [
                {
                    "value": "dark",
                    "text": "Dark"
                },
                {
                    "value": "light",
                    "text": "Light"
                },
                {
                    "value": "system",
                    "text": "System"
                }
            ]
            value: Session.globals.scheme
            onPicked: value => Session.setGlobal("scheme", value)
        }

        SwatchPicker {
            height: Metrics.controlHeight
            topPadding: 2
            // The accent choice counts only without a palette that gives a primary role.
            visible: Theme.palette.primary === undefined
            enabled: Session.globals.scheme !== "system"
            opacity: enabled ? 1 : Theme.disabled
            value: Session.globals.accent
            onPicked: value => Session.setGlobal("accent", value)
        }

        Slider {
            width: 150
            height: Metrics.controlHeight
            from: 0
            to: 24
            stepSize: 1
            suffix: "px"
            value: Session.globals.corners
            onMoved: Session.setGlobal("corners", value)

            Accessible.name: "Corners"
            ToolTip.visible: hovered
            ToolTip.text: "Corners " + value
        }

        Segmented {
            label: "Material"
            options: [
                {
                    "value": "glass",
                    "text": "Glass"
                },
                {
                    "value": "solid",
                    "text": "Solid"
                }
            ]
            value: Session.globals.material
            onPicked: value => Session.setGlobal("material", value)
        }

        Segmented {
            label: "Density"
            options: [
                {
                    "value": "comfortable",
                    "text": "Comfortable"
                },
                {
                    "value": "compact",
                    "text": "Compact"
                }
            ]
            value: Session.globals.density
            onPicked: value => Session.setGlobal("density", value)
        }

        Slider {
            // The limits of the setting of the shell.
            width: 150
            height: Metrics.controlHeight
            from: 90
            to: 115
            stepSize: 5
            suffix: "%"
            value: Session.globals.textScale
            // The text size moves the items of the toolbar, and also this slider. Thus a drag sets its value at
            // the release. The wheel and a screen reader do not press the slider.
            onMoved: {
                if (!pressed)
                    Session.setGlobal("textScale", value);
            }
            onPressedChanged: {
                if (!pressed)
                    Session.setGlobal("textScale", value);
            }

            Accessible.name: "Text size"
            ToolTip.visible: hovered
            ToolTip.text: "Text size " + value
        }

        ComboBox {
            // The first choice is the font of the design. The user of an app can select each other font.
            readonly property string bundled: "Font of the design"

            width: 190
            model: [bundled].concat(Qt.fontFamilies())
            currentIndex: Math.max(0, model.indexOf(Session.globals.uiFont))
            onActivated: index => Session.setGlobal("uiFont", index > 0 ? model[index] : "")

            Accessible.name: "Interface font"
        }

        Segmented {
            label: "Motion"
            options: [
                {
                    "value": "calm",
                    "text": "Calm"
                },
                {
                    "value": "fluid",
                    "text": "Fluid"
                },
                {
                    "value": "lively",
                    "text": "Lively"
                }
            ]
            value: Session.globals.motion
            onPicked: value => Session.setGlobal("motion", value)
        }

        Segmented {
            label: "Speed"
            options: [
                {
                    "value": 1,
                    "text": "1×"
                },
                {
                    "value": 4,
                    "text": "¼×"
                }
            ]
            value: Session.globals.slow
            onPicked: value => Session.setGlobal("slow", value)
        }
    }

    Flickable {
        id: canvas

        anchors.left: side.right
        anchors.right: parent.right
        anchors.top: toolbar.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        contentHeight: loader.height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ScrollBar.vertical: ScrollBar {}

        Loader {
            id: loader

            readonly property bool fills: item !== null && item.fill === true

            width: canvas.width
            height: fills ? canvas.height : item ? Math.max(item.implicitHeight, 1) : 0
            source: Session.storyUrl(Session.story)
            // A large story takes time to make. The window continues to respond during that time.
            asynchronous: !Session.blocking
        }

        Spinner {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 96
            size: 22
            visible: loader.status === Loader.Loading
        }

        Label {
            x: 28
            y: 28
            width: canvas.width - 56
            visible: loader.status === Loader.Error
            wrapMode: Text.Wrap
            color: Theme.danger
            text: "This story did not load. The terminal that started the storybook has the error."
        }
    }
}
