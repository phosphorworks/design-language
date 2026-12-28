// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design

// Sidebar of the Limn editor. `kind` selects "files", "outline", "symbols", "search" or "git".
// An optional activity rail on the left switches sidebar modes.
Rectangle {
    id: root

    property string kind: "files"
    property bool showRail: true
    property string searchQuery: "entry"
    property string commitMessage: "feat(atlas): reserve glyph runs and handle full shelf"

    readonly property int _railWidth: showRail ? 40 : 0
    readonly property int _headerHeight: Metrics.controlHeight + Metrics.space6

    function _gitStatusColor(code: string): color {
        if (code === "A")
            return Theme.success;
        if (code === "D")
            return Theme.danger;
        return Theme.warning;
    }

    radius: Metrics.radiusCard
    color: Theme.sidebar
    border.width: Metrics.lineWidth
    border.color: Theme.line
    clip: true

    // Compact left activity rail for files, search, source control and outline.
    Rectangle {
        id: rail

        visible: root.showRail
        width: root._railWidth
        height: parent.height
        color: Theme.surface

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Metrics.space8
            spacing: Metrics.space6

            Repeater {
                model: [
                    {
                        "id": "files",
                        "icon": "folder",
                        "label": "Project files"
                    },
                    {
                        "id": "search",
                        "icon": "search",
                        "label": "Workspace search"
                    },
                    {
                        "id": "git",
                        "icon": "swap",
                        "label": "Source control"
                    },
                    {
                        "id": "outline",
                        "icon": "viewDetails",
                        "label": "Outline"
                    }
                ]

                Item {
                    id: railSlot

                    required property var modelData
                    readonly property bool active: root.kind === modelData.id || (modelData.id === "outline" && root.kind === "symbols")

                    width: rail.width
                    height: Metrics.controlHeight

                    Rectangle {
                        visible: railSlot.active
                        x: 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: Metrics.markerWidth
                        height: parent.height - Metrics.space8
                        radius: width / 2
                        color: Theme.accent
                    }

                    IconButton {
                        anchors.centerIn: parent
                        iconName: railSlot.modelData.icon
                        text: railSlot.modelData.label
                        color: railSlot.active ? Theme.accent : hovered || down ? Theme.text : Theme.muted
                    }
                }
            }
        }

        Rectangle {
            anchors.right: parent.right
            width: Metrics.lineWidth
            height: parent.height
            color: Theme.line
            opacity: 0.7
        }
    }

    // Sidebar content column beside the rail.
    Item {
        x: root._railWidth
        width: parent.width - root._railWidth
        height: parent.height
        clip: true

        // Header strip.
        Item {
            id: sideHeader

            width: parent.width
            height: root._headerHeight

            Row {
                anchors.left: parent.left
                anchors.leftMargin: Metrics.space10
                anchors.right: sideHeaderRight.visible ? sideHeaderRight.left : parent.right
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                spacing: Metrics.space6

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.kind === "search" ? "search" : root.kind === "git" ? "swap" : root.kind === "outline" || root.kind === "symbols" ? "viewDetails" : "folder"
                    size: Metrics.iconSmall
                    color: Theme.muted
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.kind === "search" ? "Search" : root.kind === "git" ? "Source control" : root.kind === "outline" || root.kind === "symbols" ? "Outline" : "phosphor-text"
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightStrong
                }
            }

            Chip {
                id: sideHeaderRight

                visible: root.kind === "git"
                anchors.right: parent.right
                anchors.rightMargin: Metrics.space8
                anchors.verticalCenter: parent.verticalCenter
                text: "main"
                tone: "accent"
            }

            Rectangle {
                x: Metrics.space8
                anchors.bottom: parent.bottom
                width: parent.width - 2 * Metrics.space8
                height: Metrics.lineWidth
                color: Theme.line
                opacity: 0.6
            }
        }

        // Project file tree.
        Column {
            visible: root.kind === "files"
            x: Metrics.space6
            y: sideHeader.height + Metrics.space6
            width: parent.width - 2 * Metrics.space6
            spacing: Metrics.space2

            Repeater {
                model: LimnSamples.projectTree

                Rectangle {
                    id: fileRow

                    required property var modelData
                    readonly property bool isFolder: modelData.folder === true
                    readonly property bool isActive: modelData.active === true
                    readonly property bool isModified: modelData.modified === true
                    readonly property string gitCode: modelData.git ?? ""
                    readonly property int errorCount: modelData.errors ?? 0

                    width: parent.width
                    height: Metrics.navRowHeight - Metrics.space2
                    radius: Metrics.radiusInner
                    color: isActive ? Theme.selected : "transparent"

                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name
                    Accessible.selected: isActive

                    Rectangle {
                        visible: fileRow.isActive
                        x: 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: Metrics.markerWidth
                        height: parent.height - Metrics.space10
                        radius: width / 2
                        color: Theme.accent
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space8 + (fileRow.modelData.depth ?? 0) * Metrics.space12
                        anchors.right: fileBadges.left
                        anchors.rightMargin: Metrics.space6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Icon {
                            visible: fileRow.isFolder
                            anchors.verticalCenter: parent.verticalCenter
                            name: fileRow.modelData.expanded === true ? "chevronDown" : "chevronRight"
                            size: Metrics.space12
                            color: Theme.muted
                        }

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: fileRow.isFolder ? "folder" : (fileRow.modelData.icon ?? "file")
                            size: Metrics.iconSmall
                            color: fileRow.isActive ? Theme.accent : fileRow.isFolder ? Theme.text : Theme.muted
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, parent.width - (fileRow.isFolder ? Metrics.iconSmall + Metrics.space12 + Metrics.space12 : Metrics.iconSmall + Metrics.space6))
                            text: fileRow.modelData.name
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: fileRow.isActive || fileRow.isFolder ? Theme.text : fileRow.errorCount > 0 ? Theme.danger : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: fileRow.isActive || fileRow.isFolder ? Metrics.weightStrong : Metrics.weightBody
                        }
                    }

                    Row {
                        id: fileBadges

                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Icon {
                            visible: fileRow.errorCount > 0
                            anchors.verticalCenter: parent.verticalCenter
                            name: "error"
                            size: Metrics.space12
                            color: Theme.danger
                        }

                        Rectangle {
                            visible: fileRow.isModified
                            anchors.verticalCenter: parent.verticalCenter
                            width: Metrics.space6
                            height: Metrics.space6
                            radius: width / 2
                            color: Theme.warning
                        }

                        Text {
                            visible: fileRow.gitCode !== ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: fileRow.gitCode
                            textFormat: Text.PlainText
                            color: fileRow.isActive ? Theme.text : root._gitStatusColor(fileRow.gitCode)
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }
                }
            }
        }

        // Document or code symbol outline.
        Column {
            visible: root.kind === "outline" || root.kind === "symbols"
            x: Metrics.space6
            y: sideHeader.height + Metrics.space6
            width: parent.width - 2 * Metrics.space6
            spacing: Metrics.space2

            Repeater {
                model: root.kind === "symbols" ? LimnSamples.codeOutline : LimnSamples.documentOutline

                Rectangle {
                    id: tocRow

                    required property var modelData
                    readonly property bool isActive: modelData.active === true

                    width: parent.width
                    height: Metrics.navRowHeight
                    radius: Metrics.radiusInner
                    color: isActive ? Theme.selected : "transparent"

                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.text
                    Accessible.selected: isActive

                    Rectangle {
                        visible: tocRow.isActive
                        x: 0
                        anchors.verticalCenter: parent.verticalCenter
                        width: Metrics.markerWidth
                        height: parent.height - Metrics.space10
                        radius: width / 2
                        color: Theme.accent
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: Metrics.space8 + (tocRow.modelData.depth ?? 0) * Metrics.space12
                        anchors.right: tocLine.left
                        anchors.rightMargin: Metrics.space6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Metrics.space6

                        Icon {
                            visible: (tocRow.modelData.icon ?? "") !== ""
                            anchors.verticalCenter: parent.verticalCenter
                            name: tocRow.modelData.icon ?? "code"
                            size: Metrics.space12
                            color: tocRow.isActive ? Theme.accent : Theme.muted
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, parent.width - ((tocRow.modelData.icon ?? "") !== "" ? Metrics.space12 + Metrics.space6 : 0))
                            text: tocRow.modelData.text
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            color: tocRow.isActive ? Theme.text : Theme.muted
                            font.family: Metrics.fontUi
                            font.pixelSize: Metrics.textLabel
                            font.weight: tocRow.isActive ? Metrics.weightStrong : Metrics.weightBody
                        }
                    }

                    Text {
                        id: tocLine

                        anchors.right: parent.right
                        anchors.rightMargin: Metrics.space8
                        anchors.verticalCenter: parent.verticalCenter
                        text: tocRow.modelData.line ?? ""
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontMono
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }

        // Workspace multi-file search sidebar.
        Column {
            visible: root.kind === "search"
            x: Metrics.space8
            y: sideHeader.height + Metrics.space8
            width: parent.width - 2 * Metrics.space8
            spacing: Metrics.space8

            SearchField {
                width: parent.width
                text: root.searchQuery
                placeholderText: "Search workspace"
            }

            Row {
                id: searchToggleRow

                readonly property int toggleSize: Math.max(Metrics.targetMin, Metrics.controlHeight)

                width: parent.width
                spacing: Metrics.space4

                Repeater {
                    model: [
                        {
                            "label": "Aa",
                            "name": "Match case",
                            "on": true
                        },
                        {
                            "label": "ab",
                            "name": "Match whole word",
                            "on": false
                        },
                        {
                            "label": ".*",
                            "name": "Regular expression",
                            "on": false
                        }
                    ]

                    Rectangle {
                        required property var modelData

                        width: searchToggleRow.toggleSize
                        height: searchToggleRow.toggleSize
                        radius: Metrics.radiusInner
                        color: modelData.on ? Theme.selected : Theme.field

                        Accessible.role: Accessible.CheckBox
                        Accessible.name: modelData.name
                        Accessible.checkable: true
                        Accessible.checked: modelData.on

                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            textFormat: Text.PlainText
                            color: parent.modelData.on ? Theme.text : Theme.muted
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }
                }

                Item {
                    width: Math.max(Metrics.space4, parent.width - 3 * searchToggleRow.toggleSize - 3 * Metrics.space4 - countLabel.implicitWidth)
                    height: 1
                }

                Text {
                    id: countLabel

                    anchors.verticalCenter: parent.verticalCenter
                    text: "11 hits · 3 files"
                    textFormat: Text.PlainText
                    color: Theme.muted
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textCaption
                    font.weight: Metrics.weightBody
                }
            }

            Column {
                width: parent.width
                spacing: Metrics.space6

                Repeater {
                    model: LimnSamples.workspaceSearchResults

                    Column {
                        id: searchGroup

                        required property var modelData

                        width: parent.width
                        spacing: Metrics.space2

                        // File header row.
                        Item {
                            width: parent.width
                            height: Metrics.space24

                            Row {
                                anchors.left: parent.left
                                anchors.right: fileCountBadge.left
                                anchors.rightMargin: Metrics.space6
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Metrics.space4

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "chevronDown"
                                    size: Metrics.space12
                                    color: Theme.muted
                                }

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "code"
                                    size: Metrics.space12
                                    color: Theme.accent
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Math.max(0, parent.width - 2 * Metrics.space12 - 2 * Metrics.space4)
                                    text: searchGroup.modelData.file
                                    textFormat: Text.PlainText
                                    elide: Text.ElideMiddle
                                    color: Theme.text
                                    font.family: Metrics.fontUi
                                    font.pixelSize: Metrics.textCaption
                                    font.weight: Metrics.weightStrong
                                }
                            }

                            Chip {
                                id: fileCountBadge

                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                text: String(searchGroup.modelData.count)
                            }
                        }

                        // Match hit rows inside the file.
                        Repeater {
                            model: searchGroup.modelData.hits

                            Rectangle {
                                id: hitRow

                                required property var modelData
                                readonly property bool isActive: modelData.active === true

                                width: parent.width
                                height: Metrics.space24
                                radius: Metrics.radiusInner
                                color: isActive ? Theme.selected : "transparent"

                                Accessible.role: Accessible.ListItem
                                Accessible.name: searchGroup.modelData.file + " line " + modelData.line
                                Accessible.selected: isActive

                                Row {
                                    anchors.left: parent.left
                                    anchors.leftMargin: Metrics.space10
                                    anchors.right: parent.right
                                    anchors.rightMargin: Metrics.space6
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: Metrics.space6
                                    clip: true

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: Metrics.space24
                                        horizontalAlignment: Text.AlignRight
                                        text: hitRow.modelData.line
                                        textFormat: Text.PlainText
                                        color: Theme.muted
                                        font.family: Metrics.fontMono
                                        font.pixelSize: Metrics.textCaption
                                        font.weight: Metrics.weightBody
                                    }

                                    Row {
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 0

                                        Text {
                                            text: hitRow.modelData.before
                                            textFormat: Text.PlainText
                                            color: Theme.muted
                                            font.family: Metrics.fontMono
                                            font.pixelSize: Metrics.textCaption
                                            font.weight: Metrics.weightBody
                                        }

                                        Rectangle {
                                            width: hitMatch.implicitWidth + Metrics.space2
                                            height: hitMatch.implicitHeight
                                            radius: Metrics.space2
                                            color: Theme.tint(Theme.warning, 0.28)

                                            Text {
                                                id: hitMatch

                                                anchors.centerIn: parent
                                                text: hitRow.modelData.match
                                                textFormat: Text.PlainText
                                                color: Theme.text
                                                font.family: Metrics.fontMono
                                                font.pixelSize: Metrics.textCaption
                                                font.weight: Metrics.weightStrongMono
                                            }
                                        }

                                        Text {
                                            text: hitRow.modelData.after
                                            textFormat: Text.PlainText
                                            color: Theme.muted
                                            font.family: Metrics.fontMono
                                            font.pixelSize: Metrics.textCaption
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

        // Source control sidebar with commit box and staged or unstaged lists.
        Column {
            visible: root.kind === "git"
            x: Metrics.space8
            y: sideHeader.height + Metrics.space8
            width: parent.width - 2 * Metrics.space8
            spacing: Metrics.space10

            // Commit message field and action button.
            Rectangle {
                width: parent.width
                height: commitText.implicitHeight + 2 * Metrics.space8
                radius: Metrics.radiusControl
                color: Theme.field
                border.width: Metrics.lineWidth
                border.color: Theme.line

                Text {
                    id: commitText

                    x: Metrics.space8
                    y: Metrics.space8
                    width: parent.width - 2 * Metrics.space8
                    wrapMode: Text.Wrap
                    text: root.commitMessage
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Metrics.fontUi
                    font.pixelSize: Metrics.textLabel
                    font.weight: Metrics.weightBody
                    lineHeight: Metrics.lineLabel
                    lineHeightMode: Text.FixedHeight
                }
            }

            PushButton {
                width: parent.width
                text: "Commit 2 staged"
                highlighted: true
            }

            // Staged changes section.
            Column {
                width: parent.width
                spacing: Metrics.space4

                Item {
                    width: parent.width
                    height: Metrics.space20

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Staged"
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrong
                    }

                    Chip {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(LimnSamples.gitStagedFiles.length)
                    }
                }

                Repeater {
                    model: LimnSamples.gitStagedFiles

                    Rectangle {
                        id: stagedRow

                        required property var modelData

                        width: parent.width
                        height: Metrics.navRowHeight - Metrics.space2
                        radius: Metrics.radiusInner
                        color: "transparent"

                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.name

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: Metrics.space6
                            anchors.right: stagedCode.left
                            anchors.rightMargin: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "code"
                                size: Metrics.space12
                                color: Theme.muted
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(0, parent.width - Metrics.space12 - Metrics.space6)
                                text: stagedRow.modelData.name
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Theme.text
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: Metrics.weightBody
                            }
                        }

                        Text {
                            id: stagedCode

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            text: stagedRow.modelData.status
                            textFormat: Text.PlainText
                            color: root._gitStatusColor(stagedRow.modelData.status)
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }
                }
            }

            // Unstaged changes section.
            Column {
                width: parent.width
                spacing: Metrics.space4

                Item {
                    width: parent.width
                    height: Metrics.space20

                    Text {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Changes"
                        textFormat: Text.PlainText
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightStrong
                    }

                    Chip {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(LimnSamples.gitUnstagedFiles.length)
                    }
                }

                Repeater {
                    model: LimnSamples.gitUnstagedFiles

                    Rectangle {
                        id: unstagedRow

                        required property var modelData
                        readonly property bool isActive: modelData.active === true

                        width: parent.width
                        height: Metrics.navRowHeight - Metrics.space2
                        radius: Metrics.radiusInner
                        color: isActive ? Theme.selected : "transparent"

                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.name
                        Accessible.selected: isActive

                        Rectangle {
                            visible: unstagedRow.isActive
                            x: 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: Metrics.markerWidth
                            height: parent.height - Metrics.space10
                            radius: width / 2
                            color: Theme.accent
                        }

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: Metrics.space8
                            anchors.right: unstagedCode.left
                            anchors.rightMargin: Metrics.space6
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: Metrics.space6

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "code"
                                size: Metrics.space12
                                color: unstagedRow.isActive ? Theme.accent : Theme.muted
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(0, parent.width - Metrics.space12 - Metrics.space6)
                                text: unstagedRow.modelData.name
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: unstagedRow.isActive ? Theme.text : Theme.muted
                                font.family: Metrics.fontUi
                                font.pixelSize: Metrics.textLabel
                                font.weight: unstagedRow.isActive ? Metrics.weightStrong : Metrics.weightBody
                            }
                        }

                        Text {
                            id: unstagedCode

                            anchors.right: parent.right
                            anchors.rightMargin: Metrics.space8
                            anchors.verticalCenter: parent.verticalCenter
                            text: unstagedRow.modelData.status
                            textFormat: Text.PlainText
                            color: unstagedRow.isActive ? Theme.text : root._gitStatusColor(unstagedRow.modelData.status)
                            font.family: Metrics.fontMono
                            font.pixelSize: Metrics.textCaption
                            font.weight: Metrics.weightStrongMono
                        }
                    }
                }
            }
        }
    }
}
