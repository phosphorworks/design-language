// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Wallpaper

// The changes of the wallpaper that the options offer. Press a screen to play its change. Each
// change starts at the bar. A wipe and a slide come from the top. The circle grows from the chip
// that opened the picker. With reduced motion, each change is a fade.
Story {
    id: story

    readonly property var looks: [WallpaperSamples.path(12), WallpaperSamples.path(41), WallpaperSamples.path(3), WallpaperSamples.path(7)].map(id => WallpaperSamples.find(id).look)

    component ChangeScreen: WallpaperPicture {
        id: screen

        property int at: 0

        width: 400
        height: 225
        radius: Metrics.radiusCard
        origin: Qt.point(width * 0.82, 0)
        look: story.looks[at % story.looks.length]

        readonly property bool visualFocus: activeFocus

        function next() {
            play();
            ++at;
        }

        activeFocusOnTab: true
        Keys.onSpacePressed: next()
        Keys.onReturnPressed: next()
        Keys.onEnterPressed: next()

        Accessible.role: Accessible.Button
        Accessible.focusable: true
        Accessible.name: "Play the change"
        Accessible.onPressAction: next()

        FocusRing {
            target: screen
            around: screen.radius
        }

        TapHandler {
            onTapped: screen.next()
        }

        // In a capture, no user presses the screen, so the change plays one time.
        Timer {
            interval: 250
            running: Session.capture
            onTriggered: screen.next()
        }
    }

    Variant {
        name: "Fade"

        ChangeScreen {
            change: "fade"
        }
    }

    Variant {
        name: "Wipe: an edge moves down from the bar"

        ChangeScreen {
            change: "wipe"
        }
    }

    Variant {
        name: "Slide: the new picture pushes the old picture down"

        ChangeScreen {
            change: "slide"
        }
    }

    Variant {
        name: "Grow: a circle grows from the chip"

        ChangeScreen {
            change: "grow"
        }
    }

    Variant {
        name: "Grow, slow"

        ChangeScreen {
            change: "grow"
            speed: "slow"
        }
    }

    Variant {
        name: "Wipe, fast"

        ChangeScreen {
            change: "wipe"
            speed: "fast"
        }
    }

    Variant {
        name: "None"

        ChangeScreen {
            change: "none"
        }
    }
}
