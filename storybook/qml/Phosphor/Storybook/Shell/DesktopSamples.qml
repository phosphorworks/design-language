// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton
import QtQuick
import Phosphor.Design

// The sample data of the desktop: the entries of its folder, two wallpapers and each menu.
//
// Each function gives the entries of one ContextMenu. An entry shows only where it applies: a
// picture can be the wallpaper, and a folder can take the clipboard. An entry that applies but
// cannot run now is off, for example "Paste" with an empty clipboard. Thus the desktop menu keeps
// its shape. Only an action that the user cannot undo has the danger color.
QtObject {
    id: root

    // One dark picture and one light picture, so that a story can show the names on each.
    readonly property var darkLook: ({
            "kind": "night",
            "tone": 1,
            "colors": ["#9BE7F5", "#3BA7D9", "#1F5FA8", "#12264D"],
            "seed": 0.37
        })
    readonly property var lightLook: ({
            "kind": "dunes",
            "tone": 10,
            "colors": ["#E6F4FF", "#F4EBDD", "#D9C2A3", "#C9D1DC"],
            "seed": 0.62
        })
    readonly property var coastLook: ({
            "kind": "horizon",
            "tone": 0,
            "colors": ["#FFB86B", "#F4683F", "#B23A48", "#3D1E3B"],
            "seed": 0.2
        })

    readonly property string longName: "Minutes of the design review about the desktop, second draft.txt"

    readonly property var entries: [
        {
            "name": "Projects",
            "kind": "folder"
        },
        {
            "name": "Notes.txt",
            "kind": "text"
        },
        {
            "name": "North coast.png",
            "kind": "picture",
            "look": coastLook
        },
        {
            "name": "Browser",
            "kind": "app",
            "app": "browser",
            "actions": ["New window", "New private window"]
        },
        {
            "name": "Studio server",
            "kind": "location",
            "link": true
        },
        {
            "name": "Trash",
            "kind": "trash"
        }
    ]

    readonly property var apps: [
        {
            "name": "Afterglow",
            "app": "terminal"
        },
        {
            "name": "Browser",
            "app": "browser"
        },
        {
            "name": "Files",
            "app": "files"
        },
        {
            "name": "Messages",
            "app": "chat"
        },
        {
            "name": "Music",
            "app": "music"
        },
        {
            "name": "Text editor",
            "app": "editor"
        }
    ]

    // The settings of the icons, with their defaults. `available` is not a setting. It is false
    // when the desktop has no folder to show, for example because its folder is the home folder.
    readonly property var settings: ({
            "size": "medium",
            "align": true,
            "arrange": false,
            "lock": false,
            "previews": true,
            "trash": true,
            "show": true,
            "available": true,
            "sort": "name",
            "reverse": false,
            "foldersFirst": true
        })

    readonly property var _line: ({
            "separator": true
        })

    function pictureSize(size: string): int {
        return size === "small" ? 32 : size === "large" ? 64 : 48;
    }

    function _entry(id: string, label: string, icon: string, keys: string, more: var): var {
        return Object.assign({
            "id": id,
            "label": label,
            "icon": icon,
            "shortcut": keys
        }, more ?? {});
    }

    function _check(id: string, label: string, on: bool, more: var): var {
        return Object.assign({
            "id": id,
            "label": label,
            "checkable": true,
            "checked": on
        }, more ?? {});
    }

    function _heading(label: string): var {
        return {
            "section": true,
            "label": label
        };
    }

    // The menu of the empty desktop. `undo` is the last action, for example "Undo rename".
    // With no icons to show, "New", "Paste", "Undo" and "Select all" are off.
    function desktop(state: var, canPaste: bool, undo: string): var {
        return [_entry("new", "New", "plus", "", {
                "submenu": newItems(),
                "enabled": state.available
            }), _entry("paste", "Paste", "paste", "Ctrl+V", {
                "enabled": canPaste && state.available
            }), _entry("undo", undo === "" ? "Undo" : undo, "undo", "Ctrl+Z", {
                "enabled": undo !== "" && state.available
            }), _entry("selectAll", "Select all", "selectAll", "Ctrl+A", {
                "enabled": state.available
            }), _line, _entry("view", "View", "viewIcons", "", {
                "submenu": viewItems(state)
            }), _entry("sort", "Sort by", "swapVertical", "", {
                "submenu": sortItems(state)
            }), _line, _entry("files", "Open in Files", "folder", ""), _entry("terminal", "Open a terminal here", "terminal", ""), _line, _entry("wallpaper", "Wallpaper", "image", ""), _entry("displays", "Displays", "screen", ""), _entry("appearance", "Appearance", "palette", "")];
    }

    // The last group is the content of the Templates folder of the user. With no template, it is absent.
    function newItems(): var {
        return [_entry("newFolder", "Folder", "folder", "Ctrl+Shift+N"), _entry("newText", "Text file", "file", ""), _line, _entry("newApp", "Link to an app", "grid", ""), _entry("newLocation", "Link to a location", "link", ""), _line, _heading("Templates"), _entry("template0", "Letter", "file", ""), _entry("template1", "Invoice", "file", "")];
    }

    // An automatic arrangement sets each place, so the entries for places are off while it is on.
    function viewItems(state: var): var {
        const free = {
            "enabled": !state.arrange
        };
        return [_heading("Icon size"), _check("small", "Small", state.size === "small"), _check("medium", "Medium", state.size === "medium"), _check("large", "Large", state.size === "large"), _line, _check("arrange", "Arrange automatically", state.arrange), _check("align", "Align to grid", state.align, free), _check("lock", "Lock places", state.lock, free), _entry("cleanUp", "Clean up", "", "", {
                "enabled": !state.arrange && !state.lock
            }), _line, _check("previews", "Previews", state.previews), _check("trash", "Trash", state.trash), _check("show", "Desktop icons", state.show && state.available, {
                "enabled": state.available
            })];
    }

    // After the user moves an icon, no key has the check.
    function sortItems(state: var): var {
        return [_check("name", "Name", state.sort === "name"), _check("type", "Type", state.sort === "type"), _check("size", "Size", state.sort === "size"), _check("date", "Date changed", state.sort === "date"), _line, _check("reverse", "Reverse order", state.reverse), _check("foldersFirst", "Folders first", state.foldersFirst)];
    }

    readonly property var _openWith: [_check("app0", "Text editor", true), _check("app1", "Limn", false), _check("app2", "Browser", false), _line, _entry("appOther", "Other app", "", "")]

    // The menu of a file or a folder.
    function file(entry: var, canPaste: bool): var {
        const folder = entry.kind === "folder";
        const list = [_entry("open", "Open", "external", "Enter")];
        if (folder)
            list.push(_entry("terminal", "Open a terminal here", "terminal", ""));
        else
            list.push(_entry("openWith", "Open with", "grid", "", {
                "submenu": _openWith
            }));
        if (entry.kind === "picture")
            list.push(_entry("setWallpaper", "Set as wallpaper", "image", ""));
        list.push(entry.link === true && entry.kind !== "location" ? _entry("original", "Show the original", "folder", "") : _entry("show", "Show in Files", "folder", ""), _line, _entry("cut", "Cut", "cut", "Ctrl+X"), _entry("copy", "Copy", "copy", "Ctrl+C"));
        if (folder)
            list.push(_entry("pasteInto", "Paste into the folder", "paste", "", {
                "enabled": canPaste
            }));
        list.push(_entry("copyPath", "Copy the path", "text", "Ctrl+Shift+C"), _entry("duplicate", "Duplicate", "layers", "Ctrl+D"), _entry("link", "Make a link", "link", ""), _line, _entry("rename", "Rename", "edit", "F2"), _entry("pack", "Pack into an archive", "package", ""), _entry("trash", "Move to the trash", "trash", "Del"), _line, _entry("properties", "Properties", "info", "Alt+Enter"));
        return list;
    }

    // The menu of an app. The icon is a link, so "Remove from desktop" keeps the app. The app names
    // the actions below "Open". An app that the user did not allow cannot start.
    function app(entry: var, pinned: bool): var {
        const allowed = {
            "enabled": entry.blocked !== true
        };
        const actions = (entry.actions ?? []).map((name, index) => _entry("action" + index, name, name.includes("private") ? "eyeOff" : "windowNew", "", allowed));
        return [_entry("open", "Open", "external", "Enter", allowed), ...actions, _line, pinEntry(pinned), _check("allow", "Allow launching", entry.blocked !== true, {
                "icon": "shield"
            }), _line, _entry("rename", "Rename", "edit", "F2"), _entry("remove", "Remove from desktop", "close", "Del"), _line, _entry("properties", "Properties", "info", "Alt+Enter")];
    }

    function trash(count: int): var {
        return [_entry("open", "Open", "external", "Enter"), _entry("empty", "Empty the trash", "trash", "", {
                "danger": true,
                "enabled": count > 0
            }), _line, _entry("properties", "Properties", "info", "Alt+Enter")];
    }

    // The menu of several icons has only the entries that apply to all of them. The trash can only open,
    // and only the files can be cut or copied. "Move to the trash" also takes the link of an app, and the
    // app stays.
    function several(picked: var): var {
        const has = kind => picked.some(entry => entry.kind === kind);
        const list = [_heading(picked.length + " selected"), _entry("open", "Open all", "external", "Enter", {
                "enabled": !picked.some(entry => entry.blocked === true)
            }), _line];
        if (!has("trash") && !has("app"))
            list.push(_entry("cut", "Cut", "cut", "Ctrl+X"), _entry("copy", "Copy", "copy", "Ctrl+C"), _entry("copyPath", "Copy the paths", "text", "Ctrl+Shift+C"), _entry("duplicate", "Duplicate", "layers", "Ctrl+D"), _line, _entry("group", "Move to a new folder", "folder", ""), _entry("rename", "Rename", "edit", "F2"), _entry("pack", "Pack into an archive", "package", ""), _entry("trash", "Move to the trash", "trash", "Del"), _line);
        else if (picked.every(entry => entry.kind === "app"))
            list.push(_entry("remove", "Remove from desktop", "close", "Del"), _line);
        else if (!has("trash"))
            list.push(_entry("trash", "Move to the trash", "trash", "Del"), _line);
        list.push(_entry("properties", "Properties", "info", "Alt+Enter"));
        return list;
    }

    function pinEntry(pinned: bool): var {
        return _entry("pin", pinned ? "Unpin from launcher" : "Pin to launcher", "pin", "");
    }

    // The menu of an app in the launcher.
    function launcher(pinned: bool, onDesktop: bool): var {
        return [pinEntry(pinned), onDesktop ? _entry("removeDesktop", "Remove from desktop", "close", "") : _entry("addDesktop", "Add to desktop", "plus", "")];
    }

    // The menu for the selected icons.
    function menuFor(picked: var): var {
        if (picked.length > 1)
            return several(picked);
        const entry = picked[0];
        return entry.kind === "app" ? app(entry, false) : entry.kind === "trash" ? trash(3) : file(entry, true);
    }
}
