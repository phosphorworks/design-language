// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Apps
import Phosphor.Storybook.Shell

// The release notes. Each app of the suite shows them with the same view. In Facet they are a
// page that opens from About, and the list has the releases of each app. No dialog opens by
// itself after an update: the badge at About tells the user that an app has a new release.
Story {
    Variant {
        name: "After an update: the badge is at About, at the release notes and at the app"

        FacetSettings {
            page: "about"
            variant: "update"
            news: 1
        }
    }

    Variant {
        name: "The release notes of one app. The two releases at the top are new for the user."

        FacetSettings {
            page: "about"
            variant: "whatsnew"
        }
    }

    Variant {
        name: "On the Phosphor desktop: the releases of each app in one list"

        FacetSettings {
            modules: ["placement", "phosphor", "lambent", "afterglow"]
            page: "about"
            variant: "whatsnew"
        }
    }

    Variant {
        name: "One kind of change"

        FacetSettings {
            page: "about"
            variant: "fixed"
        }
    }

    Variant {
        name: "A search"

        FacetSettings {
            page: "about"
            variant: "search"
        }
    }

    Variant {
        name: "A search with no result is an icon"

        FacetSettings {
            page: "about"
            variant: "none"
        }
    }

    Variant {
        name: "The app cannot read its release file"

        FacetSettings {
            page: "about"
            variant: "failed"
        }
    }

    Variant {
        name: "In a dialog, for an app that has its own window"

        DialogCard {
            title: "What is new"
            acceptText: "Close"
            rejectText: ""
            width: 600

            ReleaseNotes {
                width: parent.width
                height: 420
                releases: ReleaseSamples.unseen(ReleaseSamples.afterglow.concat(ReleaseSamples.plasmazones.slice(2)).map(release => Object.assign({}, release, {
                        "name": ""
                    })), 1)
            }
        }
    }

    Variant {
        name: "In a narrow panel of the shell, with no filter"

        PanelFrame {
            Item {
                width: 340
                height: 420

                PanelHeader {
                    id: panelHeader

                    x: Metrics.pad
                    y: Metrics.pad
                    width: parent.width - 2 * Metrics.pad
                    canGoBack: false
                    text: "What is new"

                    IconButton {
                        iconName: "close"
                        text: "Close"
                    }
                }

                ReleaseNotes {
                    x: Metrics.pad
                    y: panelHeader.y + panelHeader.height + Metrics.gap
                    width: parent.width - 2 * Metrics.pad
                    height: parent.height - y - Metrics.pad
                    filterVisible: false
                    releases: ReleaseSamples.unseen(ReleaseSamples.lambent.concat(ReleaseSamples.plasmazones.slice(3)).map(release => Object.assign({}, release, {
                            "name": ""
                        })), 1)
                }
            }
        }
    }

    Variant {
        name: "A module for a different version of Facet, in the list of About"

        FacetSettings {
            modules: ["placement", "plasmazones", "afterglow"]
            page: "about"
            variant: "refused"
            whole: true
        }
    }
}
