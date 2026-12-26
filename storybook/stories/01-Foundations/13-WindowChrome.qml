// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import Phosphor.Design
import Phosphor.Storybook
import Phosphor.Storybook.Chrome as Chrome

Doc {
    id: doc

    readonly property bool _glassMode: Theme.material === "glass"
    readonly property bool _compactMode: Metrics.compact
    readonly property string _unfocusedTitlePct: Math.round(Chrome.ChromeSpec.unfocusedTitleOpacity * 100) + "%"

    Para {
        text: "Phosphor server-side window chrome shares every surface ground, radius and stroke with the Lambent shell. A glass title bar has the same opacity in the two modes. Focus stays clear through border weight, elevation and title contrast."
    }

    Heading {
        text: "Live preview"
    }
    Para {
        text: "Switch scheme, accent, material, corners or density in the toolbar to inspect how every chrome mode responds."
    }

    Flow {
        width: parent.width
        spacing: Metrics.space16

        Chrome.WindowFrame {
            width: 220
            height: 124
            mode: "floating"
            focused: true
            icon: "terminal"
            title: "Afterglow"

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space10
                spacing: Metrics.space6

                Rectangle {
                    width: parent.width * 0.72
                    height: 8
                    radius: 4
                    color: Theme.tint(Theme.accent, 0.32)
                }
                Rectangle {
                    width: parent.width * 0.54
                    height: 8
                    radius: 4
                    color: Theme.field
                }
            }
        }

        Chrome.WindowFrame {
            width: 220
            height: 124
            mode: "floating"
            focused: false
            icon: "file"
            title: "Notes"

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space10
                spacing: Metrics.space6

                Rectangle {
                    width: parent.width * 0.65
                    height: 8
                    radius: 4
                    color: Theme.field
                }
                Rectangle {
                    width: parent.width * 0.45
                    height: 8
                    radius: 4
                    color: Theme.field
                }
            }
        }

        Chrome.WindowFrame {
            width: 220
            height: 124
            mode: "tiled"
            focused: true
            icon: "code"
            title: "Tile"
            showPinButton: true

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space10
                spacing: Metrics.space6

                Rectangle {
                    width: parent.width * 0.8
                    height: 8
                    radius: 4
                    color: Theme.tint(Theme.accent, 0.25)
                }
                Rectangle {
                    width: parent.width * 0.58
                    height: 8
                    radius: 4
                    color: Theme.field
                }
            }
        }

        Chrome.WindowFrame {
            width: 220
            height: 124
            mode: "maximized"
            focused: true
            icon: "globe"
            title: "Maximized"

            Column {
                anchors.fill: parent
                anchors.margins: Metrics.space10
                spacing: Metrics.space6

                Rectangle {
                    width: parent.width * 0.76
                    height: 8
                    radius: 4
                    color: Theme.field
                }
                Rectangle {
                    width: parent.width * 0.48
                    height: 8
                    radius: 4
                    color: Theme.field
                }
            }
        }
    }

    Heading {
        text: "Dimensions and tokens"
    }
    Spec {
        columns: [
            {
                "title": "Part",
                "width": 170
            },
            {
                "title": "Now",
                "width": 90,
                "mono": true
            },
            {
                "title": "Rule",
                "width": 560
            }
        ]
        rows: [["Titlebar height", Chrome.ChromeSpec.titleBarHeight(doc._compactMode) + " px", Chrome.ChromeSpec.titleBarComfortable + " px comfortable and " + Chrome.ChromeSpec.titleBarCompact + " px compact. Matches bar proportion without bulky headers."], ["Button hit target", Chrome.ChromeSpec.buttonSize(doc._compactMode) + " px", Chrome.ChromeSpec.buttonComfortable + " px comfortable and " + Chrome.ChromeSpec.buttonCompact + " px compact with " + Chrome.ChromeSpec.buttonGap + " px spacing."], ["Button radius", Math.round(Chrome.ChromeSpec.buttonRadius(doc._compactMode)) + " px", "Soft squircle hit target derived from Metrics.radiusControl so buttons nest cleanly."], ["Button icon stroke", Metrics.iconStroke + " u", "Drawn on the 24 unit icon grid with round caps and round joins."], ["Floating corner radius", Math.round(Chrome.ChromeSpec.floatingRadius) + " px", "Tracks Metrics.radiusCard and scales with the toolbar corners slider."], ["Tiled corner radius", Math.round(Chrome.ChromeSpec.tiledRadius) + " px", "Tracks Metrics.radiusControl for crisp architectural gutters in tiled layouts."], ["Maximized radius", Chrome.ChromeSpec.maximizedRadius + " px", "Square outer corners meet screen edges and the Lambent bar with a flush hairline."], ["Outer border", Chrome.ChromeSpec.floatingBorderWidth + " / " + Chrome.ChromeSpec.tiledFocusedBorderWidth + " px", Chrome.ChromeSpec.floatingBorderWidth + " px crisp rim on floating and unfocused frames, and " + Chrome.ChromeSpec.tiledFocusedBorderWidth + " px active ring on tiled panes."], ["Inner hairline rim", Metrics.lineWidth + " px", "Subtle luminous top edge inside glass titlebars echoing Lambent shell surfaces."], ["Focus fade", Chrome.ChromeSpec.focusFadeMs + " ms", "Smooth focus tint transition matching Phosphor compositor focusFadeMs."]]
    }

    Heading {
        text: "Focus and elevation"
    }
    Spec {
        columns: [
            {
                "title": "",
                "width": 56,
                "swatch": true
            },
            {
                "title": "State",
                "width": 165
            },
            {
                "title": "Token",
                "width": 205,
                "mono": true
            },
            {
                "title": "Behavior",
                "width": 394
            }
        ]
        rows: [[Chrome.ChromeSpec.borderColor("floating", true, false).toString(), "Focused floating", "Theme.accent", Chrome.ChromeSpec.floatingBorderWidth + " px focused rim, subtle outer glow and layered ambient plus contact shadow."], [Chrome.ChromeSpec.borderColor("floating", false, false).toString(), "Unfocused floating", "Theme.line", "Quiet " + Chrome.ChromeSpec.unfocusedBorderWidth + " px border, softer shadow, " + doc._unfocusedTitlePct + " title opacity and muted buttons."], [Chrome.ChromeSpec.borderColor("tiled", true, false).toString(), "Active tiled pane", "Theme.accent (" + Chrome.ChromeSpec.tiledFocusedBorderWidth + " px)", "Crisp " + Chrome.ChromeSpec.tiledFocusedBorderWidth + " px architectural focus ring with zero floating drop shadow bleed."], [Theme.danger.toString(), "Urgent alert", "Theme.danger", "Subtle danger titlebar wash, danger status dot and danger rim highlight."], [Theme.tint(Theme.danger, 0.2).toString(), "Close hover", "Theme.tint(danger, 0.2)", "Close stays quiet at rest and shows danger tint only on hover or press."], [Theme.shade.toString(), "Modal parent scrim", "Theme.shade", "Dims the parent window body while a focused modal child sheet stays elevated."], [Chrome.ChromeSpec.headerFill(true, doc._glassMode, false).toString(), "Focused header", "Theme.card / glass", "Elevated card ground in solid mode and glassOpacity translucent fill in glass mode."], [Chrome.ChromeSpec.headerFill(false, doc._glassMode, false).toString(), "Unfocused header", "Theme.surface / glass", "Calmer surface ground steps back behind the active window without losing legibility."]]
    }

    Heading {
        text: "Compositor mapping"
    }
    Para {
        text: "Every design token maps directly to Phosphor::DecorationStyle and TabIndicatorConfig in Phosphor so compositor rendering stays faithful to the guide."
    }
    Spec {
        columns: [
            {
                "title": "Compositor field",
                "width": 220,
                "mono": true
            },
            {
                "title": "Design token",
                "width": 240,
                "mono": true
            },
            {
                "title": "Role",
                "width": 360
            }
        ]
        rows: [["titleBarHeight / compact", "ChromeSpec.titleBarHeight", Chrome.ChromeSpec.titleBarComfortable + " px comfortable or " + Chrome.ChromeSpec.titleBarCompact + " px compact, and 0 px for border-only tiled panes."], ["borderWidth", "ChromeSpec.borderWidth", Chrome.ChromeSpec.floatingBorderWidth + " px focused floating rim or " + Chrome.ChromeSpec.tiledFocusedBorderWidth + " px active tiled focus ring."], ["inactiveBorderWidth", "Metrics.lineWidth", Metrics.lineWidth + " px quiet border on unfocused windows and maximized seams."], ["cornerRadii[4]", "ChromeSpec.windowRadius", Math.round(Chrome.ChromeSpec.floatingRadius) + " px floating, " + Math.round(Chrome.ChromeSpec.tiledRadius) + " px tiled and " + Chrome.ChromeSpec.maximizedRadius + " px maximized, scaled by Metrics.corners."], ["activeTitleColor", "ChromeSpec.headerFill(true)", "Elevated card fill with glassOpacity when material is glass."], ["inactiveTitleColor", "ChromeSpec.headerFill(false)", "Surface ground fill so unfocused windows recede cleanly."], ["activeBorderColor", "Theme.accent", "Follows the active scheme and toolbar accent swatch."], ["inactiveBorderColor", "Theme.line", "Subtle " + Metrics.lineWidth + " px divider between window edges and wallpaper."], ["textColor / mutedTextColor", "Theme.text / Theme.muted", "Full title contrast on focus and " + doc._unfocusedTitlePct + " muted contrast when unfocused."], ["hoverFillColor / dangerColor", "Theme.hover / Theme.danger", "Neutral button hover state and danger close hover or urgent alert accent."], ["shadowEnabled / shadowRadius", "mode === floating", "Enabled for floating elevation layers and disabled on tiled and maximized frames."], ["TabIndicatorConfig", "Chrome.TabStrip", "Integrated column tab strip for scrolling columns with two or more tabbed windows."]]
    }

    Heading {
        text: "Rules"
    }
    DoDont {
        good: "Keep the close button quiet at rest and apply Theme.danger only on hover or press."
        bad: "Paint a permanent red close disc in every titlebar across the desktop."
        why: "A quiet resting bar lets active content and urgent alerts stand out without visual noise."
    }
    DoDont {
        good: "Replace the single title with an integrated TabStrip when a column holds multiple windows."
        bad: "Stack a second tab bar below the titlebar and double the header height."
        why: "Keeping one " + Chrome.ChromeSpec.titleBarComfortable + " px header aligns single and tabbed columns along a uniform baseline."
    }
    DoDont {
        good: "Use crisp " + Chrome.ChromeSpec.tiledFocusedBorderWidth + " px accent borders and clean gutters with zero shadows on tiled panes."
        bad: "Drop large blurred floating shadows across narrow gaps between tiled windows."
        why: "Shadows muddy tiled gutters, while architectural borders keep focus unmistakable."
    }
}
