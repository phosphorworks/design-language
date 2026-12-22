// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design
import Phosphor.Storybook.Wallpaper

// The sample data of the mockups of Lanthorn, the greeter of the suite. Each name is an invention. No value comes from a real
// computer.
//
// A look is a wallpaper and its palette. The pictures and the palettes are the samples of the
// wallpaper mockups, so the repository gets no image file.
QtObject {
    readonly property string host: "studio"

    // `look` is the look that the user exported to the greeter. `open` is a session that runs.
    // `steps` is the number of prompts of the account. `locked` is the lock time in minutes.
    readonly property var users: [
        {
            "name": "maya",
            "fullName": "Maya Okafor",
            "look": "dusk",
            "open": false,
            "steps": 1,
            "locked": 0
        },
        {
            "name": "tomas",
            "fullName": "Tomas Lind",
            "look": "reef",
            "open": true,
            "steps": 2,
            "locked": 0
        },
        {
            "name": "ines",
            "fullName": "Ines Park",
            "look": "dune",
            "open": false,
            "steps": 1,
            "locked": 10
        }
    ]

    readonly property var _given: ["Ada", "Ben", "Chloe", "Dev", "Elif", "Finn", "Gia", "Hugo", "Iris", "Jonas", "Kira", "Leo"]
    readonly property var _family: ["Abe", "Brandt", "Costa", "Dahl", "Eze", "Falk", "Gray", "Hale"]

    // A long list of accounts, for a computer of a school or an office.
    function many(count: int): var {
        const list = [];
        for (let i = 0; i < count; ++i) {
            const given = _given[i % _given.length];
            const family = _family[(i * 3 + Math.floor(i / _given.length)) % _family.length];
            list.push({
                "name": (given.charAt(0) + family).toLowerCase() + (i >= _given.length ? Math.floor(i / _given.length) : ""),
                "fullName": given + " " + family,
                "look": "",
                "open": i === 2,
                "steps": 1,
                "locked": 0
            });
        }
        return list;
    }

    // The sessions of the wayland-sessions folder and the xsessions folder.
    readonly property var sessions: [
        {
            "name": "Phosphor",
            "kind": "wayland"
        },
        {
            "name": "Plasma",
            "kind": "wayland"
        },
        {
            "name": "Sway",
            "kind": "wayland"
        },
        {
            "name": "Openbox",
            "kind": "x11"
        }
    ]

    readonly property var keyboards: [
        {
            "code": "US",
            "name": "English (US)"
        },
        {
            "code": "DE",
            "name": "German"
        },
        {
            "code": "FR",
            "name": "French"
        }
    ]

    // The sample looks. A look is a picture of the library of the wallpaper mockups, with the
    // palette that the shell takes from it (WallpaperSamples). `picture` is the index of the
    // picture in that library.
    readonly property var looks: ({
            "dusk": {
                "name": "Dusk",
                "picture": 49
            },
            "reef": {
                "name": "Reef",
                "picture": 43
            },
            "dune": {
                "name": "Dune",
                "picture": 54
            }
        })

    // What WallpaperPicture draws for a look, or null for a look that the samples do not have.
    function picture(look: string): var {
        return looks[look] ? WallpaperSamples.library[looks[look].picture].look : null;
    }

    // The roles of a look for the dark mode or the light mode. A look with no palette gives no
    // roles, and the greeter keeps the colors of its scheme.
    function roles(look: string, dark: bool): var {
        return WallpaperSamples.roles(picture(look), dark);
    }

    // The luminance of the picture of a look: [mean, low, high], or -1 for each with no picture.
    function backdrop(look: string): var {
        return WallpaperSamples.backdrop(picture(look));
    }

    // The gray that has a luminance, as a color.
    function _gray(luminance: real): color {
        const value = luminance <= 0.0031308 ? 12.92 * luminance : 1.055 * Math.pow(luminance, 1 / 2.4) - 0.055;
        return Qt.rgba(value, value, value, 1);
    }

    // The luminance of a part of a picture below a wash: `part` of the ground over a gray that has
    // `luminance`. A luminance that is not known stays -1.
    function washed(luminance: real, ground: color, part: real): real {
        if (luminance < 0)
            return -1;
        const gray = _gray(luminance);
        const under = Qt.rgba(gray.r + (ground.r - gray.r) * part, gray.g + (ground.g - gray.g) * part, gray.b + (ground.b - gray.b) * part, 1);
        // The contrast with black is (luminance + 0.05) / 0.05.
        return Theme.contrast(under, Qt.rgba(0, 0, 0, 1)) * 0.05 - 0.05;
    }

    // The part of the ground that the greeter puts over the picture of a look, from `least` to
    // 0.95. It is the smallest part that gives `ink` 4.5 to 1 and `accent` 3 to 1. The two must
    // pass on the darkest part and on the lightest part of the picture. With `plates`, the plate
    // of an account over each part passes too. A layout with no surface needs that. A look with
    // no picture needs no more than `least`.
    function wash(look: string, ground: color, ink: color, accent: color, plates: bool): real {
        const least = 0.5;
        const measured = backdrop(look);
        if (measured[1] < 0)
            return least;
        const colors = [_gray(measured[1]), _gray(measured[2])];
        const mix = (c, part) => Qt.rgba(c.r + (ground.r - c.r) * part, c.g + (ground.g - c.g) * part, c.b + (ground.b - c.b) * part, 1);
        // The plate of an account has a tint of its tone over the wash.
        const plate = (tone, under) => Qt.rgba(under.r + (tone.r - under.r) * 0.16, under.g + (tone.g - under.g) * 0.16, under.b + (tone.b - under.b) * 0.16, 1);
        for (let part = least; part < 0.95; part += 0.05) {
            if (colors.every(c => {
                const under = mix(c, part);
                return Theme.contrast(ink, under) >= 4.5 && Theme.contrast(accent, under) >= 3 && (!plates || Theme.contrast(ink, plate(ink, under)) >= 4.5 && Theme.contrast(accent, plate(accent, under)) >= 3);
            }))
                return part;
        }
        return 0.95;
    }
}
