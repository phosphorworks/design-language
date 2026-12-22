// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook

// AppButton shows one pinned or running application. AppStrip arranges a row or column of
// AppButton items with separators, overflow, optional magnification and name tags.
Story {
    id: story

    readonly property var sampleApps: [
        {
            "name": "Afterglow",
            "iconName": "terminal",
            "running": true,
            "focused": true,
            "windows": 2
        },
        {
            "name": "Browser",
            "iconName": "globe",
            "running": true,
            "windows": 3
        },
        {
            "name": "Files",
            "iconName": "folder",
            "running": false
        },
        {
            "name": "Messages",
            "iconName": "chat",
            "running": true,
            "count": 4
        },
        {
            "separator": true
        },
        {
            "name": "Downloads",
            "iconName": "download",
            "running": true,
            "progress": 0.65
        },
        {
            "name": "Editor",
            "iconName": "edit",
            "running": true,
            "attention": true
        }
    ]

    Variant {
        name: "AppButton states: pinned, running, multiple windows, focused, progress, count, attention and active"
        surface: true

        Row {
            spacing: Metrics.space8

            AppButton {
                text: "Pinned"
                iconName: "folder"
            }

            AppButton {
                text: "Running"
                iconName: "globe"
                running: true
            }

            AppButton {
                text: "Multiple windows"
                iconName: "terminal"
                running: true
                windows: 3
            }

            AppButton {
                text: "Focused"
                iconName: "edit"
                running: true
                focused: true
            }

            AppButton {
                text: "Launching"
                iconName: "music"
                launching: !Session.capture
                running: Session.capture
            }

            AppButton {
                text: "Progress"
                iconName: "download"
                running: true
                progress: 0.62
            }

            AppButton {
                text: "Count"
                iconName: "chat"
                running: true
                count: 5
            }

            AppButton {
                text: "Attention"
                iconName: "bell"
                running: true
                attention: true
            }

            AppButton {
                text: "Panel open"
                iconName: "tune"
                running: true
                active: true
            }
        }
    }

    Variant {
        name: "AppStrip: horizontal with separator and interactive open state"
        surface: true

        AppStrip {
            model: story.sampleApps
            open: -1
            onActivated: index => open = open === index ? -1 : index
        }
    }

    Variant {
        name: "AppStrip overflow: narrow width moves extra apps behind More apps and keeps the focused app visible"
        surface: true

        AppStrip {
            width: 156
            model: story.sampleApps.map((app, index) => Object.assign({}, app, {
                    "focused": index === 5
                }))
        }
    }

    Variant {
        name: "AppStrip dock style: larger icons, magnification and name tag at pointer"
        surface: true

        Item {
            width: 360
            height: 92

            AppStrip {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                iconSize: 32
                edge: "bottom"
                magnify: 1.4
                names: true
                pointer: 92
                model: story.sampleApps
            }
        }
    }

    Variant {
        name: "AppStrip vertical: column layout for a left or right edge"
        surface: true

        AppStrip {
            vertical: true
            edge: "left"
            model: story.sampleApps.slice(0, 4)
        }
    }

    Variant {
        name: "AppStrip options: no focus pill, no badges and no counts"
        surface: true

        AppStrip {
            model: story.sampleApps
            focusPill: false
            badges: false
            counts: false
        }
    }
}
