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
// A target folder that was moved took the new ones with it. One that was deleted or is not found is not available. The
// card names the folder one time, and what is in it follows. "Try again" is there only for one that is not found.
// A new link shows only when it is not made. Its dialog stays open, so the user tries again there.
// A rename of several items shows only when at least one of them has no new name. It has no "Try again".
// An archive is made with all items or not at all. "Try again" is there only when the cause can go away.
// An undo shows only when it failed, or when an item is back and not all is as it was. It has no "Try again", because
// its step is gone. After the undo of a move, the card tells where the item is, and what is left of the other one when
// that is news. The card says that a file is in the trash only when the file was seen there. When nobody can see it, the
// card says that it can be there.
// After "Empty the trash" with an error, the card tells how many items are still in the trash or can still be there. It
// names at most three items that the user must check. It has no "Try again", because a new try needs a new question.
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
        name: "Another program deleted the original during the move, so it is not sure that the copy is complete"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects is on the desktop, but it can be incomplete. The original does not exist any more."
    }

    Ended {
        name: "The same, and the copy has only a hidden name"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "The original Projects does not exist any more. A copy with a hidden name is on the desktop, but it can be incomplete."
    }

    Ended {
        name: "The disk reported an error at the last write of the copy"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects is on the desktop. The original was not deleted. The disk reported an error. Check Projects."
    }

    Ended {
        name: "The same, but the original is gone, the new one has another name, and it can be incomplete"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "Projects 2 is on the desktop, but it can be incomplete. The original does not exist any more. The disk reported an error. Check Projects 2."
    }

    Ended {
        name: "The disk reported an error for five items. The card names three of them."
        icon: "folder"
        task: "Move 5 items to the desktop"
        detail: "Projects is on the desktop. The original was not deleted. Photos is on the desktop. The original was not deleted. Music is on the desktop. The original was not deleted. 2 more originals are still there. The disk reported an error. Check Projects. Check Photos. Check Music. Check 2 more items."
    }

    Ended {
        name: "A move of several items. The card counts the originals that are gone and those that stay, each on their own."
        icon: "folder"
        task: "Move 10 items to the desktop"
        detail: "Projects is on the desktop. The original does not exist any more. Photos is on the desktop. The original does not exist any more. Plan.txt is on the desktop. The original does not exist any more. 2 more originals do not exist any more. Reports is on the desktop. The original was not deleted. Letters is on the desktop. The original was not deleted. Budget.ods is on the desktop. The original was not deleted. 2 more originals are still there."
    }

    Ended {
        name: "A move from another disk. A part of the original stays, and the new one has another name."
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "The original Projects has only a part of its files. The complete one is Projects 2 on the desktop."
    }

    Ended {
        name: "The same, and it is not sure that the copy is complete"
        icon: "folder"
        task: "Move Projects to the desktop"
        detail: "The original Projects has only a part of its files. Check Projects 2 before you delete the original."
    }

    Ended {
        name: "The disk refused each name for five copies, and another program deleted the originals. The card names three."
        icon: "copy"
        task: "Copy 5 items to the desktop"
        detail: "The disk does not accept the name. 0 of 5 items are on the desktop. The original Projects does not exist any more. A complete copy with a hidden name is on the desktop. The original Photos does not exist any more. A complete copy with a hidden name is on the desktop. The original Plan.txt does not exist any more. A complete copy with a hidden name is on the desktop. 2 more originals do not exist any more. " + "2 more complete copies with a hidden name are on the desktop."
    }

    Ended {
        name: "The target folder was moved during a copy of several items"
        icon: "copy"
        task: "Copy 9 items to Work"
        detail: "The folder Work was moved. 3 of 9 items are in it."
    }

    Ended {
        name: "The same with the folder of the desktop"
        icon: "copy"
        task: "Copy 9 items to the desktop"
        detail: "The desktop folder was moved. 3 of 9 items are in it."
    }

    Ended {
        name: "The target folder was moved, and the original stays"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The folder Work was moved. The copy of Projects is in it. The original was not deleted."
    }

    Ended {
        name: "The target folder was moved, and the original is gone"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects does not exist any more. The folder Work was moved. The copy is in it."
    }

    Ended {
        name: "The same, and the copy has only a hidden name"
        icon: "copy"
        task: "Copy Projects to Work"
        detail: "The original Projects does not exist any more. The folder Work was moved. A complete copy with a hidden name is in it."
    }

    Ended {
        name: "The target folder was moved, the original is gone, and it is not sure that the copy is complete"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects does not exist any more. The folder Work was moved. The copy is in it, but it can be incomplete."
    }

    Ended {
        name: "The target folder is not found. Its disk can come back, so the user can try again."
        icon: "copy"
        task: "Copy 9 items to Work"
        detail: "The folder Work is not available. 3 of 9 items were in it."
        action: "Try again"
    }

    Ended {
        name: "The target folder is not found after a move, and the original is gone"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects does not exist any more. The folder Work is not available. The copy was in it."
    }

    Ended {
        name: "The target folder is not available, and the copy had only a hidden name"
        icon: "copy"
        task: "Copy Projects to Work"
        detail: "The original Projects does not exist any more. The folder Work is not available. A complete copy with a hidden name was in it."
    }

    Ended {
        name: "The target folder is not available, and the original stays"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The folder Work is not available. The copy of Projects was in it. The original was not deleted."
    }

    Ended {
        name: "The desktop folder is not found after a copy of several items"
        icon: "copy"
        task: "Copy 9 items to the desktop"
        detail: "The desktop folder is not available. 3 of 9 items were in it."
        action: "Try again"
    }

    Ended {
        name: "The target folder was deleted during a copy of several items"
        icon: "copy"
        task: "Copy 9 items to Work"
        detail: "The folder Work is not available. 3 of 9 items were in it."
    }

    Ended {
        name: "The target folder was moved, and the new one has another name"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The folder Work was moved. The copy of Projects is in it, with the name Projects 2. The original was not deleted."
    }

    Ended {
        name: "The same, and the original is gone"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects does not exist any more. The folder Work was moved. The copy Projects 2 is in it."
    }

    Ended {
        name: "The target folder was moved, and a part of the original stays"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects has only a part of its files. The folder Work was moved. The complete one is in it."
    }

    Ended {
        name: "The same, and the new one has another name"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects has only a part of its files. The folder Work was moved. The complete one is in it, with the name Projects 2."
    }

    Ended {
        name: "The target folder was moved, and it is not sure that the copy is complete"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects has only a part of its files. The folder Work was moved. Check the copy in it before you delete the original."
    }

    Ended {
        name: "The target folder is not available, and a part of the original stays"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects has only a part of its files. The folder Work is not available. The complete one was in it."
    }

    Ended {
        name: "The same, and the new one has another name"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects has only a part of its files. The folder Work is not available. The complete one was in it, with the name Projects 2."
    }

    Ended {
        name: "The target folder is not available, and it is not sure that the copy is complete"
        icon: "folder"
        task: "Move Projects to Work"
        detail: "The original Projects has only a part of its files. The folder Work is not available. The copy was in it."
    }

    Ended {
        name: "The target folder was moved, and a part of two originals stays. The card names each new one."
        icon: "folder"
        task: "Move 2 items to Work"
        detail: "The original Photos has only a part of its files. The folder Work was moved. The complete Photos is in it. The original Projects has only a part of its files. The complete Projects is in it, with the name Projects 2."
    }

    Ended {
        name: "The target folder is not available, and it is not sure that the two copies are complete"
        icon: "folder"
        task: "Move 2 items to Work"
        detail: "The original Photos has only a part of its files. The folder Work is not available. The copy of Photos was in it. The original Projects has only a part of its files. The copy of Projects was in it."
    }

    Ended {
        name: "The target folder was moved before the copy was complete"
        icon: "copy"
        task: "Copy Projects to Work"
        detail: "The folder Work was moved. Projects is not copied."
    }

    Ended {
        name: "The same, and the incomplete copy could not be removed"
        icon: "copy"
        task: "Copy Projects to Work"
        detail: "The folder Work was moved. Projects is not copied. A hidden part of Projects stays in it."
    }

    Ended {
        name: "The target folder was deleted, and the incomplete copy could not be removed"
        icon: "copy"
        task: "Copy Projects to Work"
        detail: "The folder Work is not available. Projects is not copied. A hidden part of Projects was in it."
    }

    Ended {
        name: "The target folder was deleted after five copies with a hidden name, and the originals are gone"
        icon: "copy"
        task: "Copy 5 items to Work"
        detail: "The folder Work is not available. 0 of 5 items were in it. The original Projects does not exist any more. A complete copy with a hidden name was in it. The original Photos does not exist any more. A complete copy with a hidden name was in it. The original Plan.txt does not exist any more. A complete copy with a hidden name was in it. 2 more originals do not exist any more. " + "2 more complete copies with a hidden name were in it."
    }

    Ended {
        name: "The target folder was moved during a move of several items. The warning comes last."
        icon: "folder"
        task: "Move 9 items to Work"
        detail: "The folder Work was moved. 4 of 9 items are in it. The copy of Letters is in it. The original was not deleted. The original Photos has only a part of its files. Check the copy before you delete the original."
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

    Ended {
        name: "A rename of several items, and one of them keeps its old name"
        task: "Rename 3 items"
        detail: "Another program changed the files. 2 of 3 items have a new name."
    }

    Ended {
        name: "An archive of several items. All of it or nothing."
        icon: "package"
        task: "Pack 3 items into Archive.zip"
        detail: "The disk is full. Archive.zip is not made."
        action: "Try again"
    }

    Ended {
        name: "An archive, and one of the items cannot be in it"
        icon: "package"
        task: "Pack 3 items into Archive.zip"
        detail: "A pipe, a socket or a device cannot be packed. Archive.zip is not made."
    }

    Ended {
        name: "An archive, and one of the names cannot be in it"
        icon: "package"
        task: "Pack 3 items into Archive.zip"
        detail: "An archive cannot hold the name back\\slash.txt. Archive.zip is not made."
    }

    Ended {
        name: "An undo of a rename that failed"
        task: "Undo rename"
        detail: "Another program changed the files. The rename of notes.txt is not undone."
    }

    Ended {
        name: "An undo of a move that failed"
        task: "Undo move"
        detail: "Another program changed the files. The move of notes.txt is not undone."
    }

    Ended {
        name: "The same with another cause"
        task: "Undo move"
        detail: "The disk is full. The move of notes.txt is not undone."
    }

    Ended {
        name: "An undo of a move. Another program deleted the other one after the copy, and took the old name."
        task: "Undo move"
        detail: "Projects is back in Work, with the name Projects 2."
    }

    Ended {
        name: "An undo of a move that could not delete the other one"
        task: "Undo move"
        detail: "Projects is back on the desktop. The one in Work was not deleted."
    }

    Ended {
        name: "The same, but a part of the other one is deleted"
        task: "Undo move"
        detail: "Projects is back on the desktop. The one in Work has only a part of its files."
    }

    Ended {
        name: "The same, and a part of the other one has a hidden name"
        task: "Undo move"
        detail: "Projects is back on the desktop. The one in Work has only a part of its files. A part of the one in Work has a hidden name now."
    }

    Ended {
        name: "An undo of a move, and the disk does not show if the other one is gone"
        task: "Undo move"
        detail: "Projects is back on the desktop. The one in Work can still be there."
    }

    Ended {
        name: "An undo of a move, and another program deleted the other one during the copy"
        task: "Undo move"
        detail: "Projects is back on the desktop, but it can be incomplete. The one in Work does not exist any more."
    }

    Ended {
        name: "The same, but the copy is complete, and the disk refused each name for it"
        task: "Undo move"
        detail: "The one in Work does not exist any more. A complete copy with a hidden name is on the desktop."
    }

    Ended {
        name: "An undo of a move, and another program deleted the item that was back while the undo deleted the other one"
        task: "Undo move"
        detail: "An error occurred. The move of Projects is not undone. The one in Work has only a part of its files."
    }

    Ended {
        name: "An undo of a move that failed, and the incomplete copy could not be removed"
        task: "Undo move"
        detail: "The disk is full. The move of Projects is not undone. A hidden part of Projects stays on the desktop."
    }

    Ended {
        name: "An undo of a move, and the old folder was moved"
        task: "Undo move"
        detail: "The folder Work was moved. Projects is in it. The one on the desktop was not deleted."
    }

    Ended {
        name: "The same, but the old folder is not found after the copy"
        task: "Undo move"
        detail: "The folder Work is not available. Projects was in it. The one on the desktop was not deleted."
    }

    Ended {
        name: "An undo of a move, and the disk reported an error at the last write"
        task: "Undo move"
        detail: "Projects is back on the desktop. The one in Work was not deleted. The disk reported an error. Check Projects."
    }

    Ended {
        name: "An undo of a move of five items. The card names three of them."
        task: "Undo move"
        detail: "The disk is full. 4 of 5 items are changed back. Projects is back on the desktop, but it can be incomplete. The one in Work does not exist any more. Photos is back on the desktop. The one in Work has only a part of its files. Music is back on the desktop. The one in Work was not deleted. Check 1 more item."
    }

    Ended {
        name: "An undo of a move to the trash, and the file was seen there"
        task: "Undo move to the trash"
        detail: "Another program changed the files. notes.txt is still in the trash."
    }

    Ended {
        name: "The same, but the file was not seen there"
        task: "Undo move to the trash"
        detail: "Another program changed the files. The move of notes.txt to the trash is not undone."
    }

    Ended {
        name: "An undo of a move to the trash that brought a folder back, and a part of its files is gone"
        task: "Undo move to the trash"
        detail: "The trash was emptied in part. Projects has only a part of its files."
    }

    Ended {
        name: "The same for several items, and the disk is full. The card names three of them."
        task: "Undo move to the trash"
        detail: "The disk is full. 5 of 6 items are changed back. The trash was emptied in part. Projects has only a part of its files. Photos has only a part of its files. Music has only a part of its files. 2 more items have only a part of their files."
    }

    Ended {
        name: "An undo of a copy that failed"
        task: "Undo copy"
        detail: "Another program changed the files. The copy of notes.txt is not undone."
    }

    Ended {
        name: "The same, and nobody can see if the copy is in the trash"
        task: "Undo copy"
        detail: "An error occurred. The copy of notes.txt can be in the trash."
    }

    Ended {
        name: "An undo of a new file that failed"
        task: "Undo new file"
        detail: "Another program changed the files. The new file notes.txt is not removed."
    }

    Ended {
        name: "The same, and nobody can see if the file is in the trash"
        task: "Undo new file"
        detail: "An error occurred. The new file notes.txt can be in the trash."
    }

    Ended {
        name: "An undo of a new folder that failed"
        task: "Undo new folder"
        detail: "Another program changed the files. The new folder Projects is not removed."
    }

    Ended {
        name: "An undo of a new link that failed"
        task: "Undo new link"
        detail: "Another program changed the files. The new link Studio server is not removed."
    }

    Ended {
        name: "An undo of a new archive that failed"
        task: "Undo new archive"
        detail: "Another program changed the files. The new archive Archive.zip is not removed."
    }

    Ended {
        name: "The same, and the disk does not show if it is in the trash"
        task: "Undo new archive"
        detail: "An error occurred. The new archive Archive.zip can be in the trash."
    }

    Ended {
        name: "An undo of several files that failed, and none is changed back"
        task: "Undo rename"
        detail: "Another program changed the files. 0 of 3 items are changed back."
    }

    Ended {
        name: "The same, and one file is changed back"
        task: "Undo rename"
        detail: "Another program changed the files. 1 of 3 items is changed back."
    }

    Ended {
        name: "The same, but two files are changed back"
        task: "Undo rename"
        detail: "Another program changed the files. 2 of 3 items are changed back."
    }

    Ended {
        name: "A trash that is not empty: one item, and it is not certain that it belongs in the trash"
        task: "Empty the trash"
        detail: "notes.txt is still in the trash. It is not certain that you deleted it. Open the trash to check it."
    }

    Ended {
        name: "One item, and a right is missing"
        task: "Empty the trash"
        detail: "You do not have permission. notes.txt is still in the trash."
    }

    Ended {
        name: "Several items, and a right is missing"
        task: "Empty the trash"
        detail: "You do not have permission. 3 of 12 items are still in the trash."
    }

    Ended {
        name: "The same, and one of them is not certain"
        task: "Empty the trash"
        detail: "You do not have permission. 3 of 12 items are still in the trash. It is not certain that you deleted notes.txt. Open the trash to check it."
    }

    Ended {
        name: "The same, and several of them are not certain"
        task: "Empty the trash"
        detail: "You do not have permission. 5 of 12 items are still in the trash. It is not certain that you deleted some of them. Check Photos. Check notes.txt. Check Music. Check 1 more item."
    }

    Ended {
        name: "Only items that are not certain"
        task: "Empty the trash"
        detail: "2 of 12 items are still in the trash. It is not certain that you deleted them. Open the trash to check them."
    }

    Ended {
        name: "One item, and nobody saw it in the trash after the error"
        task: "Empty the trash"
        detail: "Another program changed the files. notes.txt can still be in the trash."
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
