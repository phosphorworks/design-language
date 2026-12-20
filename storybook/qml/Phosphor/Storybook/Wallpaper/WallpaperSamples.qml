// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton
import QtQuick
import Phosphor.Design

// The sample data of the wallpaper mockups. It has a library of pictures, the screens of the user
// and the colors that the shell takes from a picture.
//
// A picture is { path, name, source, size, folder, favorite, video, look }. `path`, `name` and
// `source` have the shape of a wallpaper candidate of the shell. `source` is "file" for a picture
// file. It is "package" for a wallpaper package, a folder with `contents/images`. `folder` is the
// last part of the directory that has the picture. `look` is what WallpaperPicture draws:
// { kind, tone, colors, seed }. No picture is a file. Each one is a drawing from four colors, so
// the library can have hundreds of items.
//
// The colors of a look are the colors of the picture. They are not states of the interface.
QtObject {
    id: root

    readonly property var _tones: [["#FFB86B", "#F4683F", "#B23A48", "#3D1E3B"], ["#9BE7F5", "#3BA7D9", "#1F5FA8", "#12264D"], ["#DDE8A6", "#8DBF6A", "#3E7D5A", "#173A38"], ["#E3C6FF", "#A78BFA", "#6D4BD1", "#261B52"], ["#FFD0D6", "#F58CA5", "#C24D7C", "#4A1D45"], ["#FFD9A0", "#F28F6B", "#7D5BA6", "#232347"], ["#F4EBDD", "#D9C2A3", "#A98B6E", "#4D4038"], ["#C9D1DC", "#8793A6", "#4A5568", "#1B212C"], ["#C8F7E4", "#5FD4B1", "#2A8F8A", "#12363F"], ["#FFF0B8", "#F2C14E", "#C77E2B", "#4A2C1A"], ["#E6F4FF", "#A9CCEB", "#5D8FC2", "#1E3A5F"], ["#7DF9FF", "#C77DFF", "#FF5C8A", "#1A1033"]]
    readonly property var _kinds: ["dunes", "horizon", "strata", "orbit", "aurora", "night"]
    readonly property var _first: ["Quiet", "Low", "First", "Glass", "Salt", "Slow", "North", "Far", "Soft", "Late", "Paper", "Still", "High", "Open", "Warm", "Clear"]
    readonly property var _second: ["dunes", "harbor", "ridge", "orbit", "signal", "meadow", "tide", "ember", "field", "hours", "coast", "garden", "lantern", "valley", "drift"]
    readonly property var _sizes: ["3840 × 2160", "2560 × 1440", "5120 × 2880", "1920 × 1080"]

    // The directories of the library. "Phone" has no picture, and "System" has the packages.
    readonly property var folders: ["Abstract", "Landscapes", "Night", "Phone", "System"]

    readonly property var library: make(240)
    // The pictures that the user applied last, the newest first.
    readonly property var recent: [12, 3, 41, 7, 9, 88].map(index => path(index))

    readonly property var screens: [
        {
            "name": "DP-1",
            "x": 0,
            "y": 0,
            "width": 2560,
            "height": 1440
        },
        {
            "name": "HDMI-A-1",
            "x": 2560,
            "y": 180,
            "width": 1920,
            "height": 1080
        }
    ]

    // A library of `count` pictures. The sequence is the same in each run.
    function make(count: int): var {
        const list = [];
        const names = _first.length * _second.length;
        for (let i = 0; i < count; ++i) {
            // 89 has no common factor with the number of names, so each name occurs one time in
            // the first `names` pictures.
            const j = (i * 89 + 7) % names;
            const kind = _kinds[(i * 7 + (i >> 3)) % _kinds.length];
            const video = i % 17 === 5;
            const packaged = i % 13 === 6;
            const name = i === 9 ? "Screenshot of the north coast from the long weekend, edited" : _first[j % 16] + " " + _second[Math.floor(j / 16)];
            const folder = packaged ? "System" : kind === "night" || kind === "aurora" ? "Night" : kind === "orbit" || kind === "strata" ? "Abstract" : "Landscapes";
            list.push({
                "path": packaged ? "/usr/share/wallpapers/" + name.replace(" ", "") + "/contents/images/3840x2160.png" : "/home/sam/Pictures/Wallpapers/" + folder + "/" + name + (video ? ".mp4" : ".png"),
                "name": name,
                "source": packaged ? "package" : "file",
                "size": packaged ? "3840 × 2160" : _sizes[(i * 3 + (i >> 2)) % _sizes.length],
                "folder": folder,
                "favorite": i % 11 === 3,
                "video": video,
                "look": {
                    "kind": kind,
                    "tone": (i * 5 + (i >> 1)) % _tones.length,
                    "colors": _tones[(i * 5 + (i >> 1)) % _tones.length],
                    "seed": ((i * 37) % 101) / 101
                }
            });
        }
        return list;
    }

    // The path of the picture at `index` of the library.
    function path(index: int): string {
        return library[index].path;
    }

    function find(path: string): var {
        return library.find(entry => entry.path === path) ?? null;
    }

    // The palette that the shell gives for one picture of each set of tones, in the dark mode and in
    // the light mode. The wallpaper scheme code of phosphor-theme made it with the default settings
    // of the shell. It measured a render of the picture, and the automatic scheme chose the scheme
    // type from the colorfulness and the OKLab chroma. Then it ran `matugen image FILE --json hex
    // --dry-run --prefer saturation --type scheme-TYPE` with matugen 4.2. ShellPalette::roles gave
    // the grounds the medium tint, or a gray key color to a gray scheme. The palette also has the
    // four stops of the spectrum, brand_stop_0 to brand_stop_3. The sequence of the roles is the
    // sequence in `_roles`. The palette of a set comes from its first picture in the library.
    //
    // `_backdrop` has the luminance of each kind of picture in each set of tones, as
    // [tone][kind] = [mean, low, high]. The low and the high value are the 1st and the 99th
    // percentiles of the relative luminance of the pixels (WallpaperScheme::measure). They differ
    // much between the kinds, so each kind has its own values.
    //
    // A program in C++ made the tables. It rendered WallpaperPicture at 1920 by 1080 with the
    // pinned modules. Then it measured the render, ran matugen and called ShellPalette::roles. Make
    // the tables again when a new phosphor-shell-libs pin changes the wallpaper scheme code.
    readonly property var _roles: ["background", "surface_dim", "surface", "surface_bright", "surface_container_lowest", "surface_container_low", "surface_container", "surface_container_high", "surface_container_highest", "surface_variant", "primary", "on_primary", "secondary", "tertiary", "error", "source_color", "on_surface", "on_surface_variant", "brand_stop_0", "brand_stop_1", "brand_stop_2", "brand_stop_3"]
    readonly property var _backdrop: [[[0.311, 0.022, 0.639], [0.250, 0.024, 0.639], [0.277, 0.022, 0.639], [0.072, 0.023, 0.295], [0.083, 0.010, 0.238], [0.047, 0.010, 0.566]], [[0.368, 0.021, 0.811], [0.291, 0.021, 0.811], [0.334, 0.021, 0.811], [0.067, 0.021, 0.336], [0.083, 0.009, 0.277], [0.047, 0.009, 0.707]], [[0.427, 0.035, 0.943], [0.362, 0.037, 0.943], [0.391, 0.035, 0.943], [0.099, 0.036, 0.440], [0.115, 0.015, 0.329], [0.068, 0.015, 0.758]], [[0.351, 0.018, 0.821], [0.285, 0.019, 0.821], [0.313, 0.018, 0.821], [0.071, 0.018, 0.336], [0.070, 0.008, 0.245], [0.045, 0.008, 0.639]], [[0.404, 0.028, 0.893], [0.339, 0.029, 0.893], [0.363, 0.028, 0.893], [0.099, 0.028, 0.409], [0.105, 0.012, 0.291], [0.061, 0.012, 0.712]], [[0.403, 0.020, 0.811], [0.326, 0.021, 0.811], [0.358, 0.020, 0.811], [0.080, 0.021, 0.396], [0.102, 0.009, 0.316], [0.052, 0.009, 0.734]], [[0.523, 0.055, 0.984], [0.452, 0.059, 0.984], [0.465, 0.055, 0.984], [0.161, 0.057, 0.560], [0.156, 0.023, 0.399], [0.104, 0.023, 0.839]], [[0.348, 0.015, 0.815], [0.255, 0.016, 0.815], [0.294, 0.015, 0.815], [0.053, 0.016, 0.288], [0.063, 0.007, 0.236], [0.039, 0.007, 0.632]], [[0.496, 0.031, 0.945], [0.418, 0.033, 0.945], [0.441, 0.031, 0.945], [0.119, 0.032, 0.527], [0.131, 0.014, 0.361], [0.076, 0.014, 0.844]], [[0.532, 0.033, 0.921], [0.452, 0.036, 0.921], [0.465, 0.033, 0.921], [0.141, 0.034, 0.576], [0.133, 0.014, 0.370], [0.082, 0.014, 0.870]], [[0.550, 0.041, 1.000], [0.459, 0.044, 1.000], [0.476, 0.041, 1.000], [0.142, 0.043, 0.576], [0.149, 0.017, 0.416], [0.092, 0.017, 0.887]], [[0.435, 0.008, 0.827], [0.314, 0.010, 0.827], [0.349, 0.008, 0.827], [0.120, 0.009, 0.340], [0.094, 0.004, 0.290], [0.060, 0.004, 0.793]]]
    readonly property var _dark: [["#1E1003", "#1E1003", "#1E1003", "#562F12", "#180C02", "#2A1705", "#311A07", "#412209", "#522B0E", "#663D1F", "#FFB786", "#502400", "#E5BFA8", "#C9CA93", "#FFB4AB", "#FC9F5D", "#F0DFD7", "#D7C3B7", "#FFB786", "#E5BFA8", "#C9CA93", "#FC9F5D"], ["#04151E", "#04151E", "#04151E", "#143D52", "#021018", "#061E2A", "#082230", "#0D2D3E", "#12384C", "#1A4C65", "#91CEF5", "#00344B", "#B6C9D8", "#CBC1E9", "#FFB4AB", "#4493BE", "#DFE3E7", "#C1C7CE", "#91CEF5", "#B6C9D8", "#CBC1E9", "#95C2DA"], ["#0E1503", "#0E1503", "#0E1503", "#264014", "#0A1002", "#141F06", "#162407", "#1A2F09", "#223B10", "#344D21", "#ADD28E", "#1B3704", "#BECBAE", "#A0CFCE", "#FFB4AB", "#94C26F", "#E2E3D9", "#C4C8BA", "#ADD28E", "#BECBAE", "#A0CFCE", "#94C26F"], ["#160C34", "#160C34", "#160C34", "#3F315E", "#13042F", "#1F143D", "#241842", "#2F224D", "#3B2D59", "#4D3E6C", "#CCBDFF", "#34275E", "#CAC3DC", "#EEB8CA", "#FFB4AB", "#5138A0", "#E6E1E9", "#CAC4CF", "#CCBDFF", "#CAC3DC", "#EEB8CA", "#A695DA"], ["#2A041A", "#2A041A", "#2A041A", "#5D2644", "#220215", "#380724", "#3F0829", "#4C1534", "#58203F", "#6C3351", "#FDB0D4", "#521D3A", "#E0BDCB", "#F2BB99", "#FFB4AB", "#81335E", "#EEDFE3", "#D4C2C8", "#FDB0D4", "#E0BDCB", "#F2BB99", "#D799BB"], ["#200F03", "#200F03", "#200F03", "#5B2C17", "#190A02", "#2F1506", "#361807", "#481E09", "#552713", "#6B3A24", "#FFB596", "#542106", "#E6BEAD", "#D2C78F", "#FFB4AB", "#F49A72", "#F1DFD8", "#D8C2BA", "#FFB596", "#E6BEAD", "#D2C78F", "#F49A72"], ["#1B1203", "#1B1203", "#1B1203", "#49361F", "#150D02", "#261905", "#2C1D07", "#382610", "#44311A", "#57432B", "#DEC2A5", "#3E2D19", "#D3C4B6", "#C5C9AA", "#FFB4AB", "#B89E83", "#E8E1DD", "#D1C4B9", "#DEC2A5", "#D3C4B6", "#C5C9AA", "#B89E83"], ["#061423", "#061423", "#061423", "#2E3A4B", "#030F1D", "#101C2C", "#142030", "#1F2B3B", "#2A3546", "#3C4759", "#A5C8FF", "#00315E", "#BCC7DC", "#DABDE2", "#FFB4AB", "#394353", "#E1E2E9", "#C3C6CF", "#A5C8FF", "#BCC7DC", "#DABDE2", "#AAB5C5"], ["#031711", "#031711", "#031711", "#114134", "#02110C", "#052018", "#06241C", "#0A3025", "#0F3C2F", "#165040", "#88D6BB", "#00382B", "#B2CCC1", "#A8CBE2", "#FFB4AB", "#5FD4B1", "#DEE4DF", "#BFC9C3", "#88D6BB", "#B2CCC1", "#A8CBE2", "#5FD4B1"], ["#1C1103", "#1C1103", "#1C1103", "#53320E", "#160C02", "#271805", "#2E1C07", "#3D2409", "#4D2E0B", "#623F1B", "#FDB876", "#4A2800", "#E2C0A4", "#C1CC99", "#FFB4AB", "#C0792A", "#EFE0D5", "#D5C3B6", "#FDB876", "#E2C0A4", "#C1CC99", "#E5BA8A"], ["#041423", "#041423", "#041423", "#163B5C", "#020F1C", "#071D31", "#092137", "#0E2B46", "#143756", "#1D4971", "#9FCAFE", "#003258", "#B8C8DE", "#E9B5F0", "#FFB4AB", "#4873A2", "#E2E2E6", "#C2C7D0", "#9FCAFE", "#B8C8DE", "#E9B5F0", "#9CB6D3"], ["#1F0830", "#1F0830", "#1F0830", "#482F5A", "#1B0229", "#271139", "#2C153D", "#38204A", "#432A55", "#563C69", "#DEB8F7", "#402357", "#D2C1D9", "#F4B7BB", "#FFB4AB", "#C77DFF", "#E8E0E8", "#CDC3CE", "#DEB8F7", "#D2C1D9", "#F4B7BB", "#C77DFF"]]
    readonly property var _light: [["#FFF8F5", "#FAD2BA", "#FFF8F5", "#FFF8F5", "#FFFFFF", "#FFF1EA", "#FDEBE1", "#FCE4D5", "#FBDCCA", "#FBDCCA", "#8B5023", "#FFFFFF", "#755846", "#606134", "#BA1A1A", "#FC9F5D", "#221A15", "#52443C", "#8B5023", "#755846", "#606134", "#954C18"], ["#F5FAFE", "#BADFF9", "#F5FAFE", "#F5FAFE", "#FFFFFF", "#EBF5FD", "#E0F0FC", "#D5EBFC", "#CBE6FB", "#CBE6FB", "#1F6587", "#FFFFFF", "#4F616D", "#62597C", "#BA1A1A", "#4493BE", "#181C1F", "#41484D", "#1F6587", "#4F616D", "#62597C", "#2D6381"], ["#EFFEE1", "#C6E3AD", "#EFFEE1", "#EFFEE1", "#FFFFFF", "#E0FDC6", "#DAF7C0", "#D4F1BA", "#CFEBB5", "#CFEBB5", "#48672F", "#FFFFFF", "#56624B", "#386665", "#BA1A1A", "#94C26F", "#1A1D16", "#44483E", "#48672F", "#56624B", "#386665", "#44642A"], ["#FDF7FF", "#E2D4F9", "#FDF7FF", "#FDF7FF", "#FFFFFF", "#F6F2FD", "#F2EBFC", "#EDE4FC", "#E9DEFB", "#E9DEFB", "#625690", "#FFFFFF", "#615B71", "#7D5262", "#BA1A1A", "#5138A0", "#1C1B20", "#48454E", "#625690", "#615B71", "#7D5262", "#5138A0"], ["#FEF8FB", "#FACEE2", "#FEF8FB", "#FEF8FB", "#FFFFFF", "#FFF0F4", "#FCE9F1", "#FCE1ED", "#FBDAE9", "#FBDAE9", "#884A6A", "#FFFFFF", "#725763", "#7F553A", "#BA1A1A", "#81335E", "#21191D", "#504348", "#884A6A", "#725763", "#7F553A", "#81335E"], ["#FFF8F6", "#FAD1C0", "#FFF8F6", "#FFF8F6", "#FFFFFF", "#FFF1EC", "#FCEAE2", "#FCE3D8", "#FBDCD0", "#FBDCD0", "#8E4D2F", "#FFFFFF", "#77574A", "#675F30", "#BA1A1A", "#F49A72", "#231A16", "#53443E", "#8E4D2F", "#77574A", "#675F30", "#9E421A"], ["#FEF8F3", "#F2D5B9", "#FEF8F3", "#FEF8F3", "#FFFFFF", "#FDF1E6", "#FDEBDB", "#FCE5CD", "#FADEC1", "#FADEC1", "#705B43", "#FFFFFF", "#685C51", "#5D6148", "#BA1A1A", "#B89E83", "#1E1B19", "#4E453D", "#705B43", "#685C51", "#5D6148", "#6E573F"], ["#F9F9FF", "#CFDBF1", "#F9F9FF", "#F9F9FF", "#FFFFFF", "#EFF4FD", "#E6EEFC", "#DFE9FC", "#D7E3F9", "#D7E3F9", "#3C608F", "#FFFFFF", "#545F71", "#6D5676", "#BA1A1A", "#394353", "#191C20", "#43474E", "#3C608F", "#545F71", "#6D5676", "#394353"], ["#E9FEF6", "#9BE9CF", "#E9FEF6", "#E9FEF6", "#FFFFFF", "#D0FDED", "#B2FDE3", "#AAF8DD", "#A4F2D7", "#A4F2D7", "#146B55", "#FFFFFF", "#4B635A", "#406376", "#BA1A1A", "#5FD4B1", "#171D1A", "#3F4945", "#146B55", "#4B635A", "#406376", "#1C6952"], ["#FEF8F4", "#FAD2B0", "#FEF8F4", "#FEF8F4", "#FFFFFF", "#FFF1E8", "#FDEBDC", "#FCE4D0", "#FBDDC5", "#FBDDC4", "#865319", "#FFFFFF", "#735A42", "#596339", "#BA1A1A", "#C0792A", "#211A14", "#51443A", "#865319", "#735A42", "#596339", "#86541D"], ["#F7FAFE", "#C8DCF9", "#F7FAFE", "#F7FAFE", "#FFFFFF", "#EEF4FD", "#E5EEFC", "#DEE9FC", "#D5E4FB", "#D5E4FB", "#2D5A88", "#FFFFFF", "#506073", "#73487B", "#BA1A1A", "#4873A2", "#1A1C1F", "#42474F", "#2D5A88", "#506073", "#73487B", "#3C5F86"], ["#FFF7FD", "#EAD1F9", "#FFF7FD", "#FFF7FD", "#FFFFFF", "#F9F1FD", "#F5EAFC", "#F2E3FC", "#EFDCFB", "#EFDBFB", "#715188", "#FFFFFF", "#675A6E", "#815155", "#BA1A1A", "#C77DFF", "#1E1A20", "#4B454D", "#715188", "#675A6E", "#815155", "#6B1BA7"]]

    // The palette that the shell gets for a picture, for Theme.palette. It has no "dark" key: the
    // scheme of the storybook gives the mode. Theme reads the roles that it knows.
    function roles(look: var, dark: bool): var {
        const palette = {};
        if (!look)
            return palette;
        const values = (dark ? _dark : _light)[look.tone];
        _roles.forEach((role, index) => palette[role] = values[index]);
        return palette;
    }

    // The colors that the picker shows for a picture: the four stops of the spectrum that the shell
    // takes from it. They are the values of Theme.spectrum after the shell takes the palette.
    function swatches(look: var, dark: bool): var {
        const palette = roles(look, dark);
        return look ? [0, 1, 2, 3].map(index => palette["brand_stop_" + index]) : [];
    }

    // The luminance behind the glass for a picture: [mean, low, high] for
    // Theme.backdropLuminance, Theme.backdropLuminanceLow and Theme.backdropLuminanceHigh. With no
    // picture each value is -1, which is not known.
    function backdrop(look: var): var {
        return look ? _backdrop[look.tone][_kinds.indexOf(look.kind)] : [-1, -1, -1];
    }
}
