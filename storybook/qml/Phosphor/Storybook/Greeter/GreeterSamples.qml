// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design

// The sample data of the greeter mockups. Each name is an invention. No value comes from a real
// computer.
//
// A look is a wallpaper and its palette. The pictures are drawings in QML (GreeterWallpaper), so
// the repository gets no image file. The palettes come from matugen 4.2.0 with the tonal spot
// scheme, from the key color of each look.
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

    // The drawing of each look. `sky` has the colors from the top down, and `ridges` has the
    // colors from the back forward. `luminance` is the luminance of the picture.
    readonly property var looks: ({
            "dusk": {
                "name": "Dusk",
                "sky": ["#1b1140", "#5b2f8f", "#d4628c"],
                "ridges": ["#3a2068", "#24134a", "#120a2a"],
                "disc": "#ffc9a8",
                "luminance": 0.09
            },
            "reef": {
                "name": "Reef",
                "sky": ["#04222b", "#0b5f6b", "#3fc1b0"],
                "ridges": ["#0a4a55", "#06323c", "#031c23"],
                "disc": "#d8fff2",
                "luminance": 0.11
            },
            "dune": {
                "name": "Dune",
                "sky": ["#f4d9a6", "#eda35c", "#c7603a"],
                "ridges": ["#b9673a", "#8e4526", "#5c2a17"],
                "disc": "#fff4d6",
                "luminance": 0.38
            }
        })

    readonly property var palettes: ({
            "dusk": {
                "dark": {
                    "background": "#141218",
                    "surface_dim": "#141218",
                    "surface": "#141218",
                    "surface_bright": "#3b383e",
                    "surface_container_lowest": "#0f0d13",
                    "surface_container_low": "#1d1b20",
                    "surface_container": "#211f24",
                    "surface_container_high": "#2b292f",
                    "surface_container_highest": "#36343a",
                    "surface_variant": "#49454e",
                    "primary": "#d0bcfe",
                    "secondary": "#ccc2db",
                    "tertiary": "#efb8c7",
                    "error": "#ffb4ab",
                    "source_color": "#8b5cf6",
                    "on_primary": "#36265d",
                    "on_surface": "#e6e0e9",
                    "on_surface_variant": "#cac4cf"
                },
                "light": {
                    "background": "#fef7ff",
                    "surface_dim": "#ded8e0",
                    "surface": "#fef7ff",
                    "surface_bright": "#fef7ff",
                    "surface_container_lowest": "#ffffff",
                    "surface_container_low": "#f8f2fa",
                    "surface_container": "#f2ecf4",
                    "surface_container_high": "#ece6ee",
                    "surface_container_highest": "#e6e0e9",
                    "surface_variant": "#e7e0eb",
                    "primary": "#66558f",
                    "secondary": "#625b70",
                    "tertiary": "#7e525f",
                    "error": "#ba1a1a",
                    "source_color": "#8b5cf6",
                    "on_primary": "#ffffff",
                    "on_surface": "#1d1b20",
                    "on_surface_variant": "#49454e"
                }
            },
            "reef": {
                "dark": {
                    "background": "#0e1415",
                    "surface_dim": "#0e1415",
                    "surface": "#0e1415",
                    "surface_bright": "#343a3b",
                    "surface_container_lowest": "#090f10",
                    "surface_container_low": "#171d1d",
                    "surface_container": "#1b2121",
                    "surface_container_high": "#252b2c",
                    "surface_container_highest": "#303637",
                    "surface_variant": "#3f484a",
                    "primary": "#81d3de",
                    "secondary": "#b1cbcf",
                    "tertiary": "#b9c6ea",
                    "error": "#ffb4ab",
                    "source_color": "#0e9aa7",
                    "on_primary": "#00363c",
                    "on_surface": "#dee4e4",
                    "on_surface_variant": "#bec8ca"
                },
                "light": {
                    "background": "#f5fafb",
                    "surface_dim": "#d5dbdc",
                    "surface": "#f5fafb",
                    "surface_bright": "#f5fafb",
                    "surface_container_lowest": "#ffffff",
                    "surface_container_low": "#eff5f5",
                    "surface_container": "#e9eff0",
                    "surface_container_high": "#e3e9ea",
                    "surface_container_highest": "#dee4e4",
                    "surface_variant": "#dae4e6",
                    "primary": "#006972",
                    "secondary": "#4a6366",
                    "tertiary": "#515e7d",
                    "error": "#ba1a1a",
                    "source_color": "#0e9aa7",
                    "on_primary": "#ffffff",
                    "on_surface": "#171d1d",
                    "on_surface_variant": "#3f484a"
                }
            },
            "dune": {
                "dark": {
                    "background": "#19120c",
                    "surface_dim": "#19120c",
                    "surface": "#19120c",
                    "surface_bright": "#413731",
                    "surface_container_lowest": "#140d08",
                    "surface_container_low": "#221a14",
                    "surface_container": "#261e18",
                    "surface_container_high": "#312822",
                    "surface_container_highest": "#3c332c",
                    "surface_variant": "#51443b",
                    "primary": "#ffb77a",
                    "secondary": "#e3c0a5",
                    "tertiary": "#c4cb97",
                    "error": "#ffb4ab",
                    "source_color": "#d9822b",
                    "on_primary": "#4c2700",
                    "on_surface": "#efe0d6",
                    "on_surface_variant": "#d6c3b6"
                },
                "light": {
                    "background": "#fff8f5",
                    "surface_dim": "#e6d7cd",
                    "surface": "#fff8f5",
                    "surface_bright": "#fff8f5",
                    "surface_container_lowest": "#ffffff",
                    "surface_container_low": "#fff1e8",
                    "surface_container": "#fbebe1",
                    "surface_container_high": "#f5e5db",
                    "surface_container_highest": "#efe0d6",
                    "surface_variant": "#f3dfd1",
                    "primary": "#88511d",
                    "secondary": "#745943",
                    "tertiary": "#5b6237",
                    "error": "#ba1a1a",
                    "source_color": "#d9822b",
                    "on_primary": "#ffffff",
                    "on_surface": "#221a14",
                    "on_surface_variant": "#51443b"
                }
            }
        })

    // The roles of a look for the dark mode or the light mode. A look with no palette gives no
    // roles, and the greeter keeps the colors of its scheme.
    function roles(look: string, dark: bool): var {
        const palette = palettes[look];
        return palette ? palette[dark ? "dark" : "light"] : ({});
    }

    // The part of the ground that the greeter puts over the picture of a look, from `least` to
    // 0.95. It is the smallest part that gives `ink` 4.5 to 1 and `accent` 3 to 1 on each color of
    // the picture. With `plates`, the plate of an account over each color passes too. A layout
    // with no surface needs that. A look with no picture needs no more than `least`.
    function wash(look: string, ground: color, ink: color, accent: color, plates: bool): real {
        const least = 0.5;
        const picture = looks[look];
        if (!picture)
            return least;
        const colors = picture.sky.concat(picture.ridges, [picture.disc]).map(name => Qt.color(name));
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

    function luminance(look: string): real {
        return looks[look] ? looks[look].luminance : -1;
    }
}
