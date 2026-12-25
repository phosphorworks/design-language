// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Templates as T
import Phosphor.Design

// The windows of the selected workspace that are in no zone, each as a card: the app, and the title below it. The
// other windows have their place in the layout, so they have no card.
//
// When the cards do not fit, the row has an arrow on each side that has more of them, as the window map has. The arrow has the red dot for a card there that wants attention. A press shows that card, or else
// the next cards.
Item {
    id: root

    property var windows: [] // from SamplePlacement.place()
    property int selected: 0
    readonly property var shown: windows.map((window, index) => index).filter(index => windows[index].floating)

    signal reached(int index) // a card got the keyboard focus
    signal opened(int index)
    signal menuAsked(int index, point position)

    function reveal() {
        const card = shown.indexOf(selected);
        if (card >= 0)
            strip.positionViewAtIndex(card, ListView.Contain);
    }

    // Gives the keyboard focus to the card of a window. The result is false when the window has no card.
    function focusCard(index: int): bool {
        const card = strip.itemAtIndex(shown.indexOf(index));
        card?.forceActiveFocus(Qt.TabFocusReason);
        return card !== null;
    }

    implicitHeight: Metrics.space48
    visible: shown.length > 0
    onSelectedChanged: reveal()

    ListView {
        id: strip
        objectName: "cards"

        readonly property real stepSize: Metrics.targetMin
        readonly property bool overflows: _lengthOf(count, _cardWidthIn(root.width)) > root.width
        readonly property real room: root.width - (overflows ? 2 * (stepSize + Metrics.gap) : 0)
        readonly property real _cardWidth: _cardWidthIn(room)
        // The row shows only whole cards, until the user moves it by a part of a card.
        readonly property int shownCards: Math.max(1, Math.floor((room + Metrics.gap) / (_cardWidth + Metrics.gap)))
        readonly property real start: contentX - originX
        readonly property bool hasBefore: overflows && start > 0.5
        readonly property bool hasAfter: overflows && start + width < _lengthOf(count, _cardWidth) + 2 * Metrics.focusOffset - 0.5

        function _lengthOf(cards: int, size: real): real {
            return Math.max(0, cards * (size + Metrics.gap) - Metrics.gap);
        }
        function _cardWidthIn(space: real): real {
            return Math.max(0, Math.min(220, Math.floor((space - 2 * Metrics.gap) / 3)));
        }
        // The cards past one end of the row that want attention and do not show their dot, as their places in the row.
        function askingPast(before: bool): var {
            const asking = [];
            root.shown.forEach((window, at) => {
                // The end of the dot of the card.
                const end = at * (_cardWidth + Metrics.gap) + Metrics.focusOffset + _cardWidth - Metrics.space10;
                if (root.windows[window].asks && (before ? end - Metrics.space8 < start : end > start + width))
                    asking.push(at);
            });
            return asking;
        }
        // Shows the next card that wants attention, or else the next cards.
        function step(before: bool) {
            const asking = askingPast(before);
            if (asking.length > 0) {
                positionViewAtIndex(before ? asking[asking.length - 1] : asking[0], ListView.Contain);
                return;
            }
            const pitch = _cardWidth + Metrics.gap, at = start / pitch;
            const first = before ? Math.ceil(at - 0.01) - shownCards : Math.floor(at + 0.01) + shownCards;
            contentX = originX + Math.max(0, Math.min(count - shownCards, first)) * pitch;
        }

        anchors.horizontalCenter: parent.horizontalCenter
        // Each cell has space for the focus ring around its card, also at the edge of the list after a scroll.
        y: -Metrics.focusOffset
        spacing: Metrics.gap - 2 * Metrics.focusOffset
        width: _lengthOf(Math.min(count, shownCards), _cardWidth) + 2 * Metrics.focusOffset
        height: Metrics.space48 + 2 * Metrics.focusOffset
        orientation: ListView.Horizontal
        interactive: contentWidth > width + 1
        clip: interactive
        boundsBehavior: Flickable.StopAtBounds
        // The list keeps all cards. Tab and Shift+Tab go only to a card that exists.
        cacheBuffer: Math.ceil(count * (_cardWidth + Metrics.gap))
        model: root.shown
        // The overview has the arrow keys.
        currentIndex: -1
        keyNavigationEnabled: false
        onWidthChanged: root.reveal()

        delegate: T.AbstractButton {
            id: card

            required property int modelData
            required property int index
            readonly property var window: root.windows[modelData]
            readonly property string app: window.app ?? window.title
            readonly property bool isSelected: modelData === root.selected

            width: strip._cardWidth + 2 * Metrics.focusOffset
            height: strip.height
            topInset: Metrics.focusOffset
            bottomInset: Metrics.focusOffset
            leftInset: Metrics.focusOffset
            rightInset: Metrics.focusOffset
            leftPadding: Metrics.focusOffset
            rightPadding: Metrics.focusOffset
            onActiveFocusChanged: if (activeFocus) {
                strip.positionViewAtIndex(index, ListView.Contain);
                root.reached(modelData);
            }
            Keys.onReturnPressed: root.opened(modelData)
            Keys.onEnterPressed: root.opened(modelData)
            onClicked: root.opened(modelData)

            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: point => root.menuAsked(card.modelData, root.mapFromItem(null, point.scenePosition))
            }

            Accessible.name: window.title
            Accessible.description: cardBadge.visible ? app + ", needs attention" : app
            Accessible.selected: isSelected

            background: Rectangle {
                radius: Metrics.radiusControl
                color: card.isSelected ? Theme.card : Theme.surface
                border.width: card.isSelected ? Metrics.focusWidth : Metrics.lineWidth
                border.color: card.isSelected ? Theme.accent : Theme.line

                Rectangle {
                    anchors.fill: parent
                    radius: parent.radius
                    color: card.enabled && card.hovered ? Theme.hover : "transparent"

                    Behavior on color {
                        Tint {}
                    }
                }

                FocusRing {
                    target: card
                    around: parent.radius
                }
            }

            contentItem: Item {
                Badge {
                    id: cardBadge
                    objectName: "cardDot"

                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: card.window.asks
                }

                Icon {
                    id: cardIcon

                    x: Metrics.space10
                    anchors.verticalCenter: parent.verticalCenter
                    name: card.window.icon
                    size: Metrics.iconSize
                    color: Theme.muted
                    // Some renderers do not clip an icon that is past the edge of the row.
                    readonly property real at: card.x + Metrics.focusOffset + x - strip.contentX
                    visible: at + width > 0 && at < strip.width - Metrics.focusOffset
                }

                Column {
                    anchors.left: cardIcon.right
                    anchors.leftMargin: Metrics.space8
                    anchors.right: parent.right
                    anchors.rightMargin: Metrics.space10 + (cardBadge.visible ? cardBadge.width + Metrics.space8 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Metrics.lineWidth

                    Text {
                        width: parent.width
                        text: card.app
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.text
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }

                    Text {
                        width: parent.width
                        text: card.window.title
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.muted
                        font.family: Metrics.fontUi
                        font.pixelSize: Metrics.textCaption
                        font.weight: Metrics.weightBody
                    }
                }
            }
        }
    }

    // The arrows of the row of cards. An arrow shows only when its side has more cards.
    Repeater {
        model: 2

        Item {
            id: cardStep

            required property int index
            readonly property bool before: index === 0
            readonly property var asking: strip.askingPast(before)

            x: before ? strip.x + Metrics.focusOffset - Metrics.gap - width : strip.x + strip.width - Metrics.focusOffset + Metrics.gap
            y: strip.y + (strip.height - height) / 2
            width: strip.stepSize
            height: strip.stepSize

            IconButton {
                objectName: cardStep.before ? "previousCards" : "nextCards"
                visible: cardStep.before ? strip.hasBefore : strip.hasAfter
                iconName: cardStep.before ? "chevronLeft" : "chevronRight"
                text: {
                    const name = cardStep.before ? "Previous windows" : "Next windows";
                    const titles = cardStep.asking.map(at => root.windows[root.shown[at]].title).join(", ");
                    return cardStep.asking.length === 0 ? name : name + ", " + titles + (cardStep.asking.length > 1 ? " need attention" : " needs attention");
                }
                // Tab goes to each card. A button that goes off would lose the focus.
                focusPolicy: Qt.NoFocus
                onClicked: strip.step(cardStep.before)

                // At the corner, as on an app in the dock.
                Badge {
                    objectName: "stepDot"
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Metrics.space2
                    visible: cardStep.asking.length > 0
                }
            }
        }
    }
}
