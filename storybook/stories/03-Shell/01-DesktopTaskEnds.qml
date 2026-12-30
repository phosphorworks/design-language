// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Shell
import Phosphor.Storybook.Wallpaper

// A copy or a move that needs the user after its end. "Try again" is there only for an error that can go away, and
// never for an entry whose copy is complete. A good end shows nothing. A stop by the user shows only what stays behind.
// When the original is gone, the new one is the only one, so the card tells that too.
// A new link shows only when it is not made. Its dialog stays open, so the user tries again there.
Story {
    component Board: WallpaperPicture {
        property alias tasks: card.tasks

        width: 520
        height: card.height + 2 * Metrics.space32
        radius: Metrics.radiusSurface
        look: Theme.dark ? DesktopSamples.darkLook : DesktopSamples.lightLook

        DesktopTasks {
            id: card

            x: Math.round((parent.width - width) / 2)
            y: Metrics.space32
        }
    }
    component Ended: Variant {
        id: ended

        property string task
        property string detail
        property string icon: "copy"
        property string action

        Board {
            tasks: [
                {
                    "icon": ended.icon,
                    "text": ended.task,
                    "status": "failed",
                    "detail": ended.detail,
                    "action": ended.action
                }
            ]
        }
    }

    Ended {
        name: "A copy of several files and folders"
        icon: "copy"
        task: "Copy 9 items to the desktop"
        detail: "The disk is full. 4 of 9 items are on the desktop."
        action: "Try again"
    }

    Ended {
        name: "A copy of one folder. All of it or nothing."
        icon: "copy"
        task: "Copy Projects to the desktop"
        detail: "The disk is full. Projects is not copied."
        action: "Try again"
    }

    Ended {
        name: "The same, and the incomplete copy could not be removed"
        icon: "copy"
        task: "Copy Projects to the desktop"
        detail: "The disk is full. Projects is not copied. A hidden part of it stays on the desktop."
        action: "Try again"
    }

    Ended {
        name: "A move from another disk that failed before the copy was complete"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "The disk is full. Projects is not moved."
        action: "Try again"
    }

    Ended {
        name: "A move from another disk. The complete original stays."
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects is on the desktop. The original was not deleted."
    }

    Ended {
        name: "A move from another disk. A part of the original stays."
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "The original Projects has only a part of its files. The complete one is on the desktop."
    }

    Ended {
        name: "A move from another disk. It is not sure that the copy is complete."
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "The original Projects has only a part of its files. Check the copy before you delete the original."
    }

    Ended {
        name: "A move from another disk. A part of the original has a hidden name."
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects is on the desktop. The original was not deleted. A part of the original has a hidden name now."
    }

    Ended {
        name: "The user stopped a move after the copy was complete"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects is on the desktop. The original was not deleted."
    }

    Ended {
        name: "The user stopped a copy, and the incomplete copy could not be removed"
        icon: "copy"
        task: "Copy Projects to the desktop"
        detail: "Projects is not copied. A hidden part of it stays on the desktop."
    }

    Ended {
        name: "A copy to another folder than the desktop"
        icon: "copy"
        task: "Copy Projects to Work"
        detail: "The disk is full. Projects is not copied. A hidden part of it stays in Work."
        action: "Try again"
    }

    Ended {
        name: "A copy of several items with a hidden part"
        icon: "copy"
        task: "Copy 9 items to the desktop"
        detail: "The disk is full. 1 of 9 items is on the desktop. A hidden part of Photos stays on the desktop."
        action: "Try again"
    }

    Ended {
        name: "A move of several items that failed, and an original that stays"
        icon: "folder"
        task: "Move 4 items to the desktop"
        detail: "The disk is full. 3 of 4 items are on the desktop. Photos is on the desktop. The original was not deleted."
        action: "Try again"
    }

    Ended {
        name: "A move of several items. The card names the first three originals and counts the others."
        icon: "folder"
        task: "Move 6 items to the desktop"
        detail: "The original Photos has only a part of its files. Check the copy before you delete the original. The original Projects has only a part of its files. The complete one is on the desktop. Plan.txt is on the desktop. The original was not deleted. 2 more originals are still there."
    }

    Ended {
        name: "Another program deleted the original after the copy was complete"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects is on the desktop. The original does not exist any more."
    }

    Ended {
        name: "The same, and the disk refused each name for the copy"
        icon: "copy"
        task: "Copy Projects to the desktop"
        detail: "The original Projects does not exist any more. A complete copy with a hidden name is on the desktop."
    }

    Ended {
        name: "A move of several items. The card counts the originals that are gone and those that stay, each on their own."
        icon: "folder"
        task: "Move 10 items to the desktop"
        detail: "Projects is on the desktop. The original does not exist any more. Photos is on the desktop. The original does not exist any more. Plan.txt is on the desktop. The original does not exist any more. 2 more originals do not exist any more. Reports is on the desktop. The original was not deleted. Letters is on the desktop. The original was not deleted. Budget.ods is on the desktop. The original was not deleted. 2 more originals are still there."
    }

    Ended {
        name: "A new link to a location that is not made"
        task: "Link to a location"
        detail: "The disk is full. The link to Studio server is not made."
    }

    Ended {
        name: "A new link to an app that is not made"
        task: "Link to an app"
        detail: "You do not have permission. The link to Browser is not made."
    }

    Variant {
        name: "Causes with which the user can try again"

        Board {
            tasks: [
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "The disk is read-only. Projects is not copied.",
                    "action": "Try again"
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "You do not have permission. Projects is not copied.",
                    "action": "Try again"
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "Another program changed the files. Projects is not copied.",
                    "action": "Try again"
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "The folder is not available. Projects is not copied.",
                    "action": "Try again"
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "An error occurred. Projects is not copied.",
                    "action": "Try again"
                }
            ]
        }
    }

    Variant {
        name: "Causes with which a second try does not help"

        Board {
            tasks: [
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "The original does not exist. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "A folder cannot go into itself. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "A file cannot replace the folder that it is in. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "A pipe, a socket or a device cannot be copied. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "Another disk is mounted in the folder. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "The file is too large for the disk. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "The disk does not accept the name. Projects is not copied.",
                    "action": ""
                },
                {
                    "icon": "copy",
                    "text": "Copy Projects to the desktop",
                    "status": "failed",
                    "detail": "The disk has no safe way to do this. Projects is not copied.",
                    "action": ""
                }
            ]
        }
    }
}
