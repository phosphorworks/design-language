// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick

// Sample release notes for the stories. `plasmazones` comes from the PlasmaZones release file,
// with six highlights for each release at most. `lambent` and `afterglow` use short sample
// entries with dates that interleave cleanly in the multi-app view. Each of those apps ships its
// own `whatsnew.json`.
QtObject {
    readonly property var plasmazones: [
        {
            "version": "3.5.5",
            "date": "2026-11-04",
            "highlights": ["New: A slider sets how much of the desktop shows through the layout editor's background, in the editor and under Settings → Editor → Appearance (#1161)", "Changed: Luau and valijson are downloaded at build time as pinned archives instead of shipping in the source, and Luau moves to 0.745 (#1190)", "Fixed: Editor settings changed in the Settings app reach an editor that is already open (#1161)", "Fixed: The Settings app no longer undoes a change the layout editor made while it was open (#1172)", "Fixed: A config file that cannot be read is no longer overwritten by a running PlasmaZones (#1172)", "Fixed: Equalize Column Widths works when a column is partly off screen after a resize (#1195)"]
        },
        {
            "version": "3.5.4",
            "date": "2026-11-02",
            "highlights": ["New: With \"Always re-insert on drag\" on, holding or toggling the re-insert trigger keeps the dragged window floating (#1162)", "New: A rule's Zone condition offers every zone by name, grouped by layout (#1163)", "New: Rules can test a monitor's width, height and aspect ratio, so one monitor can get a different layout at each resolution (#1145)", "New: Fedora 45 RPMs for x86_64 and aarch64 (#1177)", "Fixed: PlasmaZones no longer keeps fullscreen games and videos from going straight to the display (#1169)", "Fixed: Windows without a window class, such as some Gamescope windows, show up in the rule editor's window picker (#1163)"]
        },
        {
            "version": "3.5.3",
            "date": "2026-10-24",
            "highlights": ["Fixed: Fixed-size zones can keep their exact pixel size under display scaling with the new \"Fixed sizes count physical pixels\" layout setting in the editor (#1160)", "Fixed: Resizing a centered scrolling column with the mouse puts the edge you dragged where you let go (#1158)", "Fixed: A floating window dragged into the scrolling strip keeps the size it had (#1158)", "Fixed: A window taller than its scrolling tile no longer covers the tile below it (#1156)", "Fixed: An X11 window wider than its scrolling column widens the column, as Wayland windows already did (#1157)", "Fixed: A scrolling column that was once wider peeks past the screen edge again (#1154)"]
        },
        {
            "version": "3.5.2",
            "date": "2026-10-22",
            "highlights": ["Fixed: Window decorations, animations and pointer effects work again on Plasma 6.8 with the Mesa drivers most AMD and Intel graphics use (#1143)", "Fixed: A shader compile error names the line in the pack's own file, in the validator, the editor preview and the compositor log (#1143)", "Fixed: On a scrolling screen, a window wider than its column widens the column instead of sitting on top of the next one, and gives the width back when it shrinks (#1129)", "Fixed: On Plasma 6.8, hidden scrolling tabs and columns scrolled out of view no longer leave a strip showing along the edge of the screen (#1141)"]
        },
        {
            "version": "3.5.1",
            "date": "2026-10-16",
            "highlights": ["Fixed: Dialog popups such as KDialog message boxes stay upright while their window animations play on Plasma 6.8"]
        }
    ]
    readonly property var lambent: [
        {
            "name": "Lambent",
            "version": "0.9.2",
            "date": "2026-11-20",
            "highlights": ["New: Each of the three parts of the bar has a largest width", "Changed: The socket of the shell is $LAMBENT_SOCKET", "Fixed: The router takes 64 connections at most and drops idle sockets (#36, #42)"]
        }
    ]
    readonly property var afterglow: [
        {
            "name": "Afterglow",
            "version": "1.6.1",
            "date": "2026-11-12",
            "notes": [
                {
                    "kind": "announcement",
                    "title": "Vulkan rendering",
                    "paragraphs": ["Afterglow draws terminal panes with Vulkan through QRhi."]
                }
            ],
            "highlights": ["New: The quick terminal opens on the screen of the pointer (#41, #44)", "Fixed: Scrollback keeps its position after a resize"]
        }
    ]

    // The releases with `unseen` set for the first `count` of them.
    function unseen(releases: var, count: int): var {
        return releases.map((release, index) => Object.assign({}, release, {
                "unseen": index < count
            }));
    }

    // The releases of the apps in one list, the newest first. Each release has the name of its app.
    function all(count: int): var {
        const named = plasmazones.map(release => Object.assign({
                "name": "PlasmaZones"
            }, release));
        const list = named.concat(lambent, afterglow);
        list.sort((a, b) => a.date < b.date ? 1 : a.date > b.date ? -1 : 0);
        return unseen(list, count);
    }
}
