// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtQuick.Controls
import Phosphor.Design
import Phosphor.Storybook

// This page reads each value from Theme. If you change a color in Theme, the page changes.
Doc {
    id: doc

    readonly property var dark: Theme.palettes.dark
    readonly property var light: Theme.palettes.light

    function rows(names: var, uses: var): var {
        return names.map((name, i) => [Theme[name].toString(), name, doc.dark[name].toUpperCase(), doc.light[name].toUpperCase(), uses[i]]);
    }

    // One row of the pair table: the two colors, the measured contrast and the necessary contrast.
    function pairing(what: string, front: color, back: color, needs: real): var {
        const ratio = Theme.contrast(front, back);
        return [what, ratio.toFixed(1) + " : 1", needs + " : 1", ratio >= needs ? "Passes" : "Fails"];
    }

    // The table of the roles that a theme gives.
    readonly property var roleTable: [
        {
            "title": "Role",
            "width": 190,
            "mono": true
        },
        {
            "title": "From the palette",
            "width": 190,
            "mono": true
        },
        {
            "title": "Means",
            "width": 420
        }
    ]

    readonly property var table: [
        {
            "title": "",
            "width": 56,
            "swatch": true
        },
        {
            "title": "Token",
            "width": 110
        },
        {
            "title": "Dark",
            "width": 110,
            "mono": true
        },
        {
            "title": "Light",
            "width": 110,
            "mono": true
        },
        {
            "title": "Means",
            "width": 420
        }
    ]

    Para {
        text: "A surface is dark and does not move. Color shows a state: focus, selection, activity or an error. Remove a color that does not show a state."
    }

    Heading {
        text: "Brand colors"
    }
    Para {
        text: "The brand is the built-in theme. It has four brand colors, and two colors that show only a result. In the light scheme each color is darker, so that white ink is readable on it. Each color gives its value to a role, and a component reads the role."
    }
    Spec {
        columns: doc.table
        rows: doc.rows(["blue", "cyan", "purple", "rose", "green", "amber"], ["Theme.accent shows an action, hover or an on state. It also colors the frame of the focused window. A selection that stays when the cursor moves takes the text role. Blue is the default accent.", "Theme.focus shows keyboard focus. It colors the focus ring, the cursor of the arrow keys, the cursor of the terminal and the text cursor of a field. It also colors the edge of a text field that has active focus. The ring is outside the control with a 2 px gap. The frame of the focused window takes the accent, and a selection that stays when the cursor moves takes the text role.", "Theme.target shows a second selection near the first, such as a drop target or the other window of a swap. Purple is the default target.", "Theme.danger shows an error, a destructive action or an unread item. Do not use danger as decoration. In the light scheme the danger is a darker tone of rose, " + doc.light.danger.toUpperCase() + ", so that it has 4.5 to 1 as text.", "Theme.success shows a good result, for example a test that passes. Do not use success for a control that is on.", "Theme.warning shows a state that the user must know about, such as caps lock or a low battery."])
    }
    Para {
        text: "A component reads a role, such as Theme.accent, Theme.focus or Theme.danger. It does not read a brand color by its name. Only a component that shows the brand itself reads Theme.cyan, Theme.blue, Theme.purple or Theme.rose. An example is the swatches of the brand colors."
    }
    Para {
        text: "Sample content in a story can name a brand color, for example a wallpaper or the tone of an app. That color is content and does not show a state. Sample art, such as the glow behind a dialog or a picture, can use a tint of the accent."
    }

    Heading {
        text: "Themes"
    }
    Para {
        text: "The brand is a part of the theme, and it is not forced. A theme, such as a palette from the wallpaper, gives a value to every role. The roles are the grounds, the accent, the focus, the spectrum and the status colors. With no theme, the roles have the brand values."
    }
    Spec {
        columns: doc.roleTable
        rows: [["Theme.accent", "primary", "The primary role of the theme."], ["Theme.focus", "secondary", "Keyboard focus, as in Material. It keeps 3 to 1 on the desktop, the surface, the card and the field. It keeps a distance of Theme.focusDistance from the accent and from the red of danger. If the color fails, its tone moves toward the text."], ["Theme.target", "tertiary", "A drop target. Its hue first turns away from the accent by half the angle, 15 degrees at most. When the two hues are less than 30 degrees apart, it turns 30 degrees. It keeps 3 to 1 on the surface and the card. It keeps a distance of Theme.focusDistance from the accent and twice that distance from the focus. If the color fails, its tone moves the smallest step toward the text or the surface that passes."], ["Theme.spectrum", "primary, secondary, tertiary, source_color", "The four stops. Each keeps 3 to 1 on the surface."], ["Theme.logo", "primary", "The logo of the suite. With no palette it is the cyan of the brand."], ["Theme.danger", "error", "Red. It turns toward the primary hue by half the angle, 15 degrees at most, when it then stays Theme.statusDistance from the accent and the focus. Else it keeps its brand hue, or its hue turns away from the accent. When no hue is far enough, its tone moves until it is. It keeps 4.5 to 1 on the surface and the card."], ["Theme.success, Theme.warning", "none", "Green and amber, with the same turn and the same checks."]]
    }
    Para {
        text: "The same checks apply in every scheme. Without a palette, the focus starts from cyan and the target from purple. In the system scheme, the focus starts from the system accent and the target from purple. The target hue turns away from the accent, so accent, focus and target are three colors and not three tints of one hue."
    }
    Para {
        text: "The red of danger is Theme.palette.danger when the palette gives it. Else it is the error role of the palette. Without them it is the danger of the scheme: rose, or its darker tone in the light scheme. Theme.focusDistance is 0.05, a distance in OKLab."
    }
    Para {
        text: "The user can also select a stop of the spectrum for focus with Theme.focusStop, from 0 to 3. The stop gets the same checks as the focus. For example, the rose stop moves away from the red of danger. The target then keeps its distance from that focus. The default, -1, follows the theme."
    }

    Heading {
        text: "Desktop appearance"
    }
    Para {
        text: "An app that links Phosphor.Design reads the roles and focus stop of the Phosphor shell through DesktopAppearance. Theme checks three sources in order: Theme.palette first, then the desktop appearance while Theme.followDesktop is true, and then Theme.scheme, Theme.accentName and Theme.focusStop."
    }
    Spec {
        columns: [
            {
                "title": "Property",
                "width": 200,
                "mono": true
            },
            {
                "title": "Now",
                "width": 120,
                "mono": true
            },
            {
                "title": "Means",
                "width": 480
            }
        ]
        rows: [["Theme.followDesktop", String(Theme.followDesktop), "True by default. Set it to false in an app that uses colors of its own."], ["Theme.desktopActive", String(Theme.desktopActive), "True while DesktopAppearance supplies the roles of the shell. False when Theme.palette is not empty or the standalone storybook runs without the native plugin."], ["DesktopAppearance", "native type", "Reads the saved appearance of the shell and updates its roles and focusStop live while active."]]
    }
    Para {
        text: "The shell itself sets Theme.followDesktop to false through ThemeSync, because the shell owns the live preview and supplies its own roles through Theme.palette."
    }

    Heading {
        text: "Grounds"
    }
    Para {
        text: "A ground is a background color. There are six grounds, from the back to the front. To show depth, use the next ground and a 1 px line. Do not use a shadow."
    }
    Spec {
        columns: doc.table
        rows: doc.rows(["desktop", "sidebar", "surface", "card", "field", "track"], ["The background of the screen. In the dark scheme, ink has the same value.", "The navigation column of a window.", "The background of a window, and the color of the shell body.", "A group of related rows on a window.", "A text field, and a button that the user does not touch.", "The part of a control that has no accent: a switch that is off, the empty part of a slider."])
    }

    Para {
        text: "The shell has a material: glass or solid. The shell body and each panel use Theme.shellSurface, which is the surface color with that material. With glass, a small part of the desktop shows through, and the compositor adds the blur. The part is 7% in the dark mode and 1% in the light mode. With 7%, a dark wallpaper makes light glass gray, and a resting button is almost not visible. Glass that knows its wallpaper (Theme.backdropLuminance) has 7% in the two modes. A window of an app is always solid."
    }

    Heading {
        text: "Text"
    }
    Spec {
        columns: doc.table
        rows: doc.rows(["text", "muted", "ink"], ["Names and values. All text that the user reads or presses.", "A less important value, an icon that is not active, a page that is not open.", "Text and icons on an accent fill. Do not use Theme.text on an accent fill."])
    }

    Heading {
        text: "States"
    }
    Spec {
        columns: [
            {
                "title": "",
                "width": 56,
                "swatch": true
            },
            {
                "title": "Token",
                "width": 110
            },
            {
                "title": "Value",
                "width": 220,
                "mono": true
            },
            {
                "title": "Means",
                "width": 420
            }
        ]
        rows: [[Theme.hover.toString(), "hover", doc.dark.hover + "  " + doc.light.hover, "A layer on the item that is below the pointer."], [Theme.selected.toString(), "selected", "accent at " + Theme.selectedAlpha * 100 + "%", "The current row of a list. The row keeps Theme.text."], [Theme.line.toString(), "line", doc.dark.line + "  " + doc.light.line, "The edge between two grounds, " + Metrics.lineWidth + " px."], [Theme.shade.toString(), "shade", doc.dark.shade + "  " + doc.light.shade, "Behind a modal surface."], ["transparent", "disabled", "opacity " + Theme.disabled, "A control that the user cannot use. The control also ignores the pointer."]]
    }

    Heading {
        text: "Color pairs"
    }
    Para {
        text: "The table shows the contrast for the scheme and the accent in the toolbar. Text must have a contrast of 4.5 to 1. The part that identifies a control (a knob, a fill, a ring) must have 3 to 1 against the area around it."
    }
    Spec {
        columns: [
            {
                "title": "Pair",
                "width": 260
            },
            {
                "title": "Measures",
                "width": 120,
                "mono": true
            },
            {
                "title": "Needs",
                "width": 120,
                "mono": true
            },
            {
                "title": "",
                "width": 120
            }
        ]
        rows: [doc.pairing("Text on surface", Theme.text, Theme.surface, 4.5), doc.pairing("Text on card", Theme.text, Theme.card, 4.5), doc.pairing("Text on field", Theme.text, Theme.field, 4.5), doc.pairing("Muted on surface", Theme.muted, Theme.surface, 4.5), doc.pairing("Muted on card", Theme.muted, Theme.card, 4.5), doc.pairing("Muted on sidebar", Theme.muted, Theme.sidebar, 4.5), doc.pairing("Ink on the accent", Theme.ink, Theme.accent, 4.5), doc.pairing("Ink on danger", Theme.ink, Theme.danger, 4.5), doc.pairing("Accent as text on surface", Theme.accent, Theme.surface, 4.5), doc.pairing("Danger as text on card", Theme.danger, Theme.card, 4.5), doc.pairing("Focus ring on surface", Theme.focus, Theme.surface, 3), doc.pairing("Accent fill on track", Theme.accent, Theme.track, 3), doc.pairing("Knob on track", Theme.muted, Theme.track, 3)]
    }
    Para {
        text: "A track is a ground and not an outline. Its color is near the color of the card. The knob, the fill or the label identifies the control, and the table measures those pairs."
    }

    Heading {
        text: "Rules"
    }
    Para {
        text: "When a small control is on, its fill is the accent and its content is ink. The current row of a list has the Theme.selected tint and keeps its text color."
    }
    Row {
        spacing: Metrics.gapLoose

        Button {
            text: "Accent fill, ink"
            highlighted: true
        }
        Rectangle {
            width: 220
            height: Metrics.navRowHeight
            radius: Metrics.radiusControl
            color: Theme.selected

            Label {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: Metrics.padRow
                text: "Tinted row, text"
                font.weight: Metrics.weightStrong
            }
        }
    }
    Heading {
        text: "System palette"
    }
    Para {
        text: "Set Theme.scheme to system to follow the active Qt platform palette through SystemPalette. Theme reads Qt.styleHints.colorScheme for dark mode and falls back to the luminance of the window role. Contrast checks keep text, muted text and ink at 4.5 to 1 or higher, and control marks at 3 to 1 or higher."
    }
    Spec {
        columns: [
            {
                "title": "Token",
                "width": 160,
                "mono": true
            },
            {
                "title": "SystemPalette source",
                "width": 520
            }
        ]
        rows: [["desktop", "window darkened slightly in dark mode, or muted slightly in light mode"], ["sidebar", "alternateBase, or a blend of window and base"], ["surface", "window"], ["card", "base"], ["field", "button"], ["track", "mid when near button, else a blend of button and windowText"], ["text", "windowText with contrast check"], ["muted", "placeholderText over surface, or a blend of windowText and surface"], ["accent", "accent, with a fallback to highlight, with 3 to 1 on surface and track"], ["focus", "The accent, moved toward cyan when it has less than 3 to 1 on the surface. Then its tone moves toward the text until it has 3 to 1 on each ground and the distances from the accent and danger."], ["target", "Purple, turned away from the accent. Then its tone moves toward the text or the surface until it has 3 to 1 on the surface and the card. It also keeps its distances from the accent and the focus."], ["ink", "highlightedText, or white or black when contrast is below 4.5 to 1"], ["line", "text at 14% opacity"], ["hover", "text at 7% opacity"], ["shade", "scheme default"], ["danger, success, warning", "scheme defaults because QPalette has no status roles"]]
    }
    Para {
        text: "QPalette has no status roles, so danger, success, warning and shade keep the dark or light defaults in system mode. A platform bridge can still supply those colors through Theme.palette. A palette replaces each system role that it gives, also in system mode."
    }

    Para {
        text: "A preset, a wallpaper or a platform bridge gives a theme through Theme.palette. It takes the role names of matugen: background, surface_dim, surface, the five surface_container roles, surface_variant, primary, secondary, tertiary, error, source_color, on_primary, on_surface and on_surface_variant. It also takes focus, target, danger, success, warning, line, hover and shade, and brand_stop_0 to brand_stop_3 for the spectrum. Such a name replaces the role as it is. A role that the palette omits keeps its scheme value. The Settings story has the Paper preset and the Ember preset of phosphor-theme."
    }
    Para {
        text: "Matugen makes a container darker in the light mode, so Theme reads a different role for a ground in each mode. In the dark mode each ground reads the role one step lighter than its name, so that the hue of the palette shows. Desktop is surface_container_low, sidebar is surface_container, and surface is surface_container_high. Card is surface_container_highest, field is surface_bright, and track is surface_variant. The light mode also reads one step higher. Desktop is surface_dim or background, sidebar is surface_container_high, and surface is surface_container. Card is surface, and field is surface_container_highest. Track is surface_variant, or surface_dim when surface_variant is almost the color of the field. Each ground in front is lighter: desktop, sidebar, surface and card. A palette that knows its mode gives a dark key, true or false. Theme then reads the roles of that mode, also for a mid-gray ground. Without the key, the luminance of the background decides."
    }
    Para {
        text: "Glass lets a part of the wallpaper show through. Set Theme.backdropLuminance to the mean luminance of the wallpaper, and Theme.glassOpacity to the opacity of the host. Theme.shellSurface then moves the lightness of the glass, or makes the glass more opaque. Text then keeps its contrast over a light or a dark wallpaper. Also set Theme.backdropLuminanceLow and Theme.backdropLuminanceHigh to the luminance of the darkest and the lightest part of the wallpaper. The glass then moves toward the wallpaper, at most 0.6 of the way in the dark mode and 0.12 in the light mode. The text and the muted text keep 4.7 to 1 over the worst part."
    }
    Para {
        text: "The spectrum is the gradient of the four stops of the theme: the brand colors in the built-in theme. The spectrum does not show a state. Use it only on the edge of the shell body and in the visualizer. The logo of the suite is Theme.logo, the cyan of the brand. With the colors of a wallpaper or of another theme, it is the first stop of the spectrum. The logo moves toward the text until it has 3 to 1 on the surface, the sidebar and the glass. In a row of a list, the logo is an icon and has the color of the row."
    }
    Para {
        text: "Do not use color as the only signal. A tile that is on is also rounder. A chosen row also has a check. An error also has an icon."
    }
    Para {
        text: "A component does not contain a color value. If a role is missing, add the role to Theme for the two schemes."
    }
}
