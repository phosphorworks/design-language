// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton
import QtQuick
import Phosphor.Design

// The folders and the tasks that the stories of the file manager show. An entry of a folder is
// { name, kind, size, date }. `kind` is "up", "folder", "text", "code", "picture", "archive" or
// "music". An entry with `hidden` is a hidden file.
QtObject {
    readonly property var projects: [
        {
            "name": "..",
            "kind": "up"
        },
        {
            "name": "afterglow",
            "kind": "folder",
            "size": "412 items",
            "date": "2026-12-09 18:22"
        },
        {
            "name": "design-language",
            "kind": "folder",
            "size": "231 items",
            "date": "2026-12-10 09:29"
        },
        {
            "name": "lambent",
            "kind": "folder",
            "size": "388 items",
            "date": "2026-12-08 21:40"
        },
        {
            "name": "plasmazones",
            "kind": "folder",
            "size": "1204 items",
            "date": "2026-12-10 11:03"
        },
        {
            "name": ".cache",
            "kind": "folder",
            "size": "58 items",
            "date": "2026-12-10 11:04",
            "hidden": true
        },
        {
            "name": "CHANGELOG.md",
            "kind": "text",
            "size": "18 kB",
            "date": "2026-12-09 17:55"
        },
        {
            "name": "flake.nix",
            "kind": "code",
            "size": "4 kB",
            "date": "2026-12-06 10:12"
        },
        {
            "name": "notes.txt",
            "kind": "text",
            "size": "640 B",
            "date": "2026-12-10 08:31"
        },
        {
            "name": "release-3.5.tar.zst",
            "kind": "archive",
            "size": "212 MB",
            "date": "2026-12-04 23:10"
        },
        {
            "name": "screenshot-bar.png",
            "kind": "picture",
            "size": "1.4 MB",
            "date": "2026-12-07 14:02"
        },
        {
            "name": "screenshot-dock.png",
            "kind": "picture",
            "size": "1.1 MB",
            "date": "2026-12-07 14:05"
        },
        {
            "name": "shell.qml",
            "kind": "code",
            "size": "12 kB",
            "date": "2026-12-09 16:48"
        },
        {
            "name": "theme-song.flac",
            "kind": "music",
            "size": "31 MB",
            "date": "2026-11-30 20:15"
        }
    ]
    readonly property var backup: [
        {
            "name": "..",
            "kind": "up"
        },
        {
            "name": "afterglow",
            "kind": "folder",
            "size": "409 items",
            "date": "2026-12-08 02:00"
        },
        {
            "name": "lambent",
            "kind": "folder",
            "size": "388 items",
            "date": "2026-12-08 21:40"
        },
        {
            "name": "plasmazones",
            "kind": "folder",
            "size": "1198 items",
            "date": "2026-12-08 02:00"
        },
        {
            "name": "CHANGELOG.md",
            "kind": "text",
            "size": "17 kB",
            "date": "2026-12-08 02:00"
        },
        {
            "name": "flake.nix",
            "kind": "code",
            "size": "4 kB",
            "date": "2026-12-06 10:12"
        },
        {
            "name": "notes.txt",
            "kind": "text",
            "size": "702 B",
            "date": "2026-12-10 09:15"
        },
        {
            "name": "old-layouts.zip",
            "kind": "archive",
            "size": "88 kB",
            "date": "2026-10-02 12:00"
        },
        {
            "name": "release-3.5.tar.zst",
            "kind": "archive",
            "size": "212 MB",
            "date": "2026-12-04 23:10"
        }
    ]
    // The content of an archive. The panel shows an archive as a folder.
    readonly property var archive: [
        {
            "name": "..",
            "kind": "up"
        },
        {
            "name": "bin",
            "kind": "folder",
            "size": "6 items",
            "date": "2026-12-04 23:08"
        },
        {
            "name": "share",
            "kind": "folder",
            "size": "214 items",
            "date": "2026-12-04 23:08"
        },
        {
            "name": "LICENSE",
            "kind": "text",
            "size": "35 kB",
            "date": "2026-11-01 09:00"
        },
        {
            "name": "README.md",
            "kind": "text",
            "size": "6 kB",
            "date": "2026-12-04 22:51"
        }
    ]
    // The two sides of a comparison. `state` is "same", or "newer" when the left file is newer,
    // or "older". A file that only one side has is "left" or "right". A pair that changed at the
    // two sides is "differs".
    readonly property var differences: [
        {
            "name": "afterglow",
            "kind": "folder",
            "state": "newer",
            "left": "412 items",
            "right": "409 items"
        },
        {
            "name": "design-language",
            "kind": "folder",
            "state": "left",
            "left": "231 items",
            "right": ""
        },
        {
            "name": "lambent",
            "kind": "folder",
            "state": "same",
            "left": "388 items",
            "right": "388 items"
        },
        {
            "name": "plasmazones",
            "kind": "folder",
            "state": "newer",
            "left": "1204 items",
            "right": "1198 items"
        },
        {
            "name": "CHANGELOG.md",
            "kind": "text",
            "state": "newer",
            "left": "18 kB",
            "right": "17 kB"
        },
        {
            "name": "flake.nix",
            "kind": "code",
            "state": "same",
            "left": "4 kB",
            "right": "4 kB"
        },
        {
            "name": "notes.txt",
            "kind": "text",
            "state": "differs",
            "left": "640 B",
            "right": "702 B"
        },
        {
            "name": "old-layouts.zip",
            "kind": "archive",
            "state": "right",
            "left": "",
            "right": "88 kB"
        },
        {
            "name": "release-3.5.tar.zst",
            "kind": "archive",
            "state": "same",
            "left": "212 MB",
            "right": "212 MB"
        },
        {
            "name": "shell.qml",
            "kind": "code",
            "state": "left",
            "left": "12 kB",
            "right": ""
        }
    ]
    // The tasks of the queue. `status` is the state of StatusMark, and "waiting" is a task that
    // did not start.
    readonly property var queue: [
        {
            "icon": "copy",
            "text": "Copy 3 items to Backup",
            "detail": "screenshot-dock.png",
            "status": "working",
            "value": 0.62,
            "rate": "48 MB/s"
        },
        {
            "icon": "arrowRight",
            "text": "Move release-3.5.tar.zst to nas",
            "detail": "",
            "status": "waiting",
            "value": 0
        },
        {
            "icon": "package",
            "text": "Pack 2 folders into layouts.zip",
            "detail": "",
            "status": "waiting",
            "value": 0
        }
    ]

    // A folder of pictures, for the views that show a picture of each file.
    readonly property var pictures: [
        {
            "name": "..",
            "kind": "up"
        },
        {
            "name": "Seasons",
            "kind": "folder",
            "size": "48 items",
            "date": "2026-11-20 10:00"
        },
        {
            "name": "Shots",
            "kind": "folder",
            "size": "112 items",
            "date": "2026-12-07 14:05"
        },
        {
            "name": "after-hours.jpg",
            "kind": "picture",
            "size": "3.2 MB",
            "date": "2026-10-11 22:40"
        },
        {
            "name": "first-light.jpg",
            "kind": "picture",
            "size": "2.8 MB",
            "date": "2026-10-12 06:12"
        },
        {
            "name": "glacier.jpg",
            "kind": "picture",
            "size": "4.1 MB",
            "date": "2026-09-02 15:30"
        },
        {
            "name": "moss.jpg",
            "kind": "picture",
            "size": "2.2 MB",
            "date": "2026-08-19 11:04"
        },
        {
            "name": "palette.toml",
            "kind": "code",
            "size": "2 kB",
            "date": "2026-11-01 09:00"
        },
        {
            "name": "signal.png",
            "kind": "picture",
            "size": "860 kB",
            "date": "2026-11-28 17:31"
        },
        {
            "name": "tide.jpg",
            "kind": "picture",
            "size": "3.6 MB",
            "date": "2026-07-30 19:48"
        },
        {
            "name": "wallpapers.zip",
            "kind": "archive",
            "size": "18 MB",
            "date": "2026-12-01 12:00"
        }
    ]
    readonly property var tones: ["cyan", "blue", "purple", "rose", "green", "amber"]
    readonly property var units: ["B", "kB", "MB", "GB", "TB"]

    // One of the two colors of the sample picture of a file. The name selects the colors.
    function tone(name: string, step: int): color {
        let sum = 0;
        for (let i = 0; i < name.length; ++i)
            sum += name.charCodeAt(i);
        return Theme[tones[(sum + step * 2) % tones.length]];
    }

    // The size of a file as a number of bytes. A folder has a number of items and no size, so the
    // result is 0.
    function bytes(text): real {
        const parts = /^([0-9.]+) (B|kB|MB|GB|TB)$/.exec(text ?? "");
        return parts === null ? 0 : Number(parts[1]) * Math.pow(1000, units.indexOf(parts[2]));
    }

    function sizeText(bytes: real): string {
        let step = 0;
        let value = bytes;
        while (value >= 1000 && step < units.length - 1) {
            value /= 1000;
            ++step;
        }
        return (step === 0 || value >= 100 ? Math.round(value) : Math.round(value * 10) / 10) + " " + units[step];
    }

    // The folders and the files of a list, with the size of the files: "2 folders, 3 files · 14 MB".
    function summary(list): string {
        const folders = list.filter(entry => entry.kind === "folder").length;
        const files = list.filter(entry => entry.kind !== "folder" && entry.kind !== "up");
        const parts = [];
        if (folders > 0)
            parts.push(folders === 1 ? "1 folder" : folders + " folders");
        if (files.length > 0)
            parts.push(files.length === 1 ? "1 file" : files.length + " files");
        if (parts.length === 0)
            return "No files";
        const size = files.reduce((sum, entry) => sum + bytes(entry.size), 0);
        return parts.join(", ") + (size > 0 ? " · " + sizeText(size) : "");
    }

    function icon(kind: string): string {
        return kind === "up" ? "arrowUp" : kind === "folder" ? "folder" : kind === "picture" ? "image" : kind === "archive" ? "package" : kind === "code" ? "code" : kind === "music" ? "music" : "file";
    }
}
