// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Files
import Phosphor.Storybook.Wallpaper

// One icon of the desktop: a picture, and the name below it.
//
// `entry` is { name, kind, app, look, link, blocked }. `kind` is "folder", "text", "picture", "archive",
// "app", "location" or "trash". `app` is a kind of AppIconSample. `look` is the content of a picture file.
// `link` is an entry that points to a different place. `blocked` is an app that the user did not
// allow to start.
//
// The wallpaper can have each color, so no text and no line icon is directly on it. The name and the
// line icon have a plate of the shell surface. An icon below the pointer, a selected icon, a drop
// target and the focus ring have that plate below the full icon. Thus their colors have the contrast
// of a surface.
//
// A long name has two lines and then an ellipsis. `expanded` shows the full name.
Item {
    id: root

    required property var entry
    property string iconSize: "medium" // small, medium, large
    property bool selected: false
    // The position of the keyboard. The ring shows only while the user works with the keys.
    property bool current: false
    property bool cut: false
    property bool dropTarget: false
    property bool renaming: false
    // Why the typed name is not valid. The field stays open, so that the user corrects the name.
    property string renameError
    property bool previews: true
    // The pointer is above the icon. A story sets `hot` to show that state in a capture.
    property bool hot: hover.hovered
    property bool expanded: selected && !renaming

    signal pressed(int modifiers)
    signal opened
    signal menuRequested(point position)
    signal renamed(string name)
    signal renameEdited
    signal renameCanceled
    signal renameLeft

    readonly property real picture: DesktopSamples.pictureSize(iconSize)
    readonly property bool _plate: hot || selected || dropTarget || current || renaming
    readonly property string _kind: entry.kind ?? "text"
    readonly property string _mark: entry.blocked === true ? "lock" : entry.link === true ? "link" : ""
    readonly property string _about: [({
                "folder": "Folder",
                "picture": "Picture",
                "app": "App",
                "location": "Link to a location"
            })[_kind] ?? "", entry.link === true && _kind !== "location" ? "Link" : "", entry.blocked === true ? "Launching not allowed" : "", cut ? "Cut" : ""].filter(part => part !== "").join(", ")

    implicitWidth: picture + Metrics.space48
    implicitHeight: face.y + picture + Metrics.space4 + 2 * Metrics.lineLabel + Metrics.space4 + Metrics.space8
    z: renaming || expanded ? 1 : 0

    Accessible.role: Accessible.ListItem
    Accessible.name: entry.name
    Accessible.description: _about
    Accessible.focusable: true
    Accessible.focused: current
    Accessible.selectable: true
    Accessible.selected: selected
    Accessible.onPressAction: opened()

    HoverHandler {
        id: hover
    }

    TapHandler {
        enabled: !root.renaming
        gesturePolicy: TapHandler.WithinBounds
        onTapped: root.pressed(point.modifiers)
        onDoubleTapped: root.opened()
    }

    TapHandler {
        enabled: !root.renaming
        acceptedButtons: Qt.RightButton
        gesturePolicy: TapHandler.WithinBounds
        onTapped: eventPoint => root.menuRequested(eventPoint.position)
    }

    // The plate of the full icon.
    Rectangle {
        width: parent.width
        height: label.y + label.height + Metrics.space6
        radius: Metrics.radiusControl
        color: root._plate ? Theme.shellSurface : "transparent"
        border.width: root._plate ? Metrics.lineWidth : 0
        border.color: Theme.line

        Behavior on color {
            Tint {}
        }

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.selected || root.dropTarget ? Theme.selected : root.hot ? Theme.hover : "transparent"
            border.width: root.dropTarget ? Metrics.focusWidth : root.selected ? Metrics.lineWidth : 0
            border.color: root.dropTarget ? Theme.target : Theme.accent
        }

        // The ring is inside the plate, because its color has no sure contrast on a wallpaper.
        Item {
            anchors.fill: parent
            anchors.margins: Metrics.focusOffset + Metrics.space2

            FocusRing {
                around: Math.max(0, Metrics.radiusControl - Metrics.focusOffset - Metrics.space2)
                visible: root.current
            }
        }
    }

    Item {
        id: face

        readonly property bool shows: root._kind === "picture" && root.previews && root.entry.look !== undefined

        anchors.horizontalCenter: parent.horizontalCenter
        y: Metrics.space10
        width: shows ? Math.round(root.picture * 4 / 3) : root.picture
        height: root.picture
        opacity: root.cut ? Theme.disabled : 1

        AppIconSample {
            visible: root._kind === "app"
            kind: root.entry.app ?? "browser"
            size: root.picture
        }

        Loader {
            anchors.fill: parent
            active: face.shows

            sourceComponent: WallpaperPicture {
                look: root.entry.look
                radius: Metrics.radiusInner

                Rectangle {
                    anchors.fill: parent
                    radius: Metrics.radiusInner
                    color: "transparent"
                    border.width: Metrics.lineWidth
                    border.color: Theme.line
                }
            }
        }

        // A file with no picture of its content.
        Rectangle {
            anchors.fill: parent
            visible: root._kind !== "app" && !face.shows
            radius: root.iconSize === "small" ? Metrics.radiusInner : root.iconSize === "large" ? Metrics.radiusCard : Metrics.radiusControl
            color: root._plate ? Theme.field : Theme.shellSurface
            border.width: Metrics.lineWidth
            border.color: Theme.line

            Icon {
                anchors.centerIn: parent
                name: root._kind === "trash" ? "trash" : root._kind === "location" ? "globe" : FilesSamples.icon(root._kind)
                size: Math.round(root.picture * 0.54)
                color: root._kind === "folder" ? Theme.text : Theme.muted
            }
        }
    }

    // The mark of a link, or of an app that cannot start yet.
    Rectangle {
        x: face.x - Metrics.space6
        y: face.y + face.height - height + Metrics.space4
        visible: root._mark !== ""
        width: Metrics.space20
        height: width
        radius: width / 2
        color: Theme.surface
        border.width: Metrics.lineWidth
        border.color: Theme.line

        Icon {
            anchors.centerIn: parent
            name: root._mark
            size: Metrics.space12
            color: root.entry.blocked === true ? Theme.warning : Theme.text
        }
    }

    // The plate of the name.
    Rectangle {
        anchors.centerIn: label
        visible: !root._plate
        width: Math.min(label.width, Math.ceil(label.contentWidth)) + 2 * Metrics.space6
        height: label.height + Metrics.space4
        radius: Metrics.radiusInner
        color: Theme.shellSurface
    }

    Text {
        id: label

        x: Metrics.space8
        y: face.y + face.height + Metrics.space6 + Metrics.space2
        width: parent.width - 2 * Metrics.space8
        visible: !root.renaming
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        maximumLineCount: root.expanded ? 8 : 2
        elide: Text.ElideRight
        text: root.entry.name
        textFormat: Text.PlainText
        // The muted color has too little contrast on the tint of a selected icon.
        color: root.cut && !root.selected ? Theme.muted : Theme.text
        lineHeight: Metrics.lineLabel
        lineHeightMode: Text.FixedHeight
        font.family: Metrics.fontUi
        font.pixelSize: Metrics.textLabel
        font.weight: Metrics.weightStrong
    }

    // The name as a field. The field selects the name without its extension, so that the user types
    // only the new name.
    Loader {
        anchors.horizontalCenter: parent.horizontalCenter
        y: label.y - Metrics.space4
        width: parent.width + Metrics.space4
        active: root.renaming

        sourceComponent: InputField {
            implicitHeight: Metrics.controlHeight
            text: root.entry.name
            horizontalAlignment: Text.AlignHCenter
            leftPadding: Metrics.space8
            rightPadding: Metrics.space8
            font.pixelSize: Metrics.textLabel
            errorText: root.renameError
            Accessible.name: "Name"
            onTextEdited: root.renameEdited()
            onActiveFocusChanged: if (!activeFocus && Window.active)
                root.renameLeft()
            Component.onCompleted: {
                const dot = text.lastIndexOf(".");
                forceActiveFocus();
                select(0, root._kind !== "folder" && dot > 0 ? dot : text.length);
            }
            // The keys stop here, so that they do not also open the icon.
            Keys.onReturnPressed: root.renamed(text)
            Keys.onEnterPressed: root.renamed(text)
            Keys.onEscapePressed: root.renameCanceled()
        }
    }
}
