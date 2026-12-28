// SPDX-FileCopyrightText: 2026 Phosphor Works Team
// SPDX-License-Identifier: LGPL-2.1-or-later

pragma Singleton

import QtQuick
import Phosphor.Design

// Sample data and semantic syntax token mapping for the Limn code editor stories.
// Each code token is [role, text, mark, weight].
// Valid marks are "", "selected", "match", "currentMatch", "caret",
// "errorSquiggle", "warningSquiggle" and "infoSquiggle".
QtObject {
    // Registers the monochrome Limn logo path once.
    function ensureIcons() {
        if (!Icons.has("limn")) {
            Icons.register("limn", {
                "fill": true,
                "box": [194, 194, 636],
                "d": "M278 706 C360.6 661.9 482.7 648.7 558 571.7 C610.4 517.6 662.1 422.2 687.8 347.2 Q582.7 316 527 221.6 C460.4 264.6 380.3 337.9 340.5 401.8 C284.1 493.5 300.8 615.2 278 706 Z M278 706 L421.5 507.7 A40 40 0 1 1 435.7 518.8 Z M278 706 C388 796 578 802 746 672 C598 734 418 736 278 706 Z"
            });
        }
    }

    // Maps a syntax role to a semantic Theme role for dark and light contrast.
    function tokenColor(role: string): color {
        if (role === "keyword")
            return Theme.target;
        if (role === "type")
            return Theme.focus;
        if (role === "func")
            return Theme.accent;
        if (role === "string")
            return Theme.success;
        if (role === "number")
            return Theme.warning;
        if (role === "error")
            return Theme.danger;
        if (role === "comment" || role === "muted")
            return Theme.muted;
        return Theme.text;
    }

    readonly property var editorTabs: [
        {
            "text": "renderer.cpp",
            "status": "blocked"
        },
        {
            "text": "glyph_atlas.h"
        },
        {
            "text": "architecture.md"
        },
        {
            "text": "CMakeLists.txt"
        }
    ]

    readonly property var previewTabs: [
        {
            "text": "architecture.md"
        },
        {
            "text": "renderer.cpp",
            "status": "blocked"
        },
        {
            "text": "README.md"
        }
    ]

    readonly property var splitLeftTabs: [
        {
            "text": "renderer.cpp",
            "locked": true,
            "status": "blocked"
        },
        {
            "text": "shaper.cpp"
        }
    ]

    readonly property var splitRightTabs: [
        {
            "text": "glyph_atlas.h",
            "locked": true
        },
        {
            "text": "CMakeLists.txt"
        }
    ]

    readonly property var splitBottomTabs: [
        {
            "text": "Theme.qml",
            "status": "blocked"
        },
        {
            "text": "architecture.md"
        }
    ]

    // Project file tree with folders, Git status badges and unsaved dots.
    readonly property var projectTree: [
        {
            "name": "src",
            "folder": true,
            "expanded": true,
            "depth": 0
        },
        {
            "name": "renderer.cpp",
            "icon": "code",
            "depth": 1,
            "active": true,
            "modified": true,
            "git": "M",
            "errors": 1
        },
        {
            "name": "shaper.cpp",
            "icon": "code",
            "depth": 1,
            "git": "M"
        },
        {
            "name": "atlas_pack.cpp",
            "icon": "code",
            "depth": 1,
            "git": "A"
        },
        {
            "name": "include",
            "folder": true,
            "expanded": true,
            "depth": 0
        },
        {
            "name": "glyph_atlas.h",
            "icon": "code",
            "depth": 1
        },
        {
            "name": "line_run.h",
            "icon": "code",
            "depth": 1
        },
        {
            "name": "docs",
            "folder": true,
            "expanded": true,
            "depth": 0
        },
        {
            "name": "architecture.md",
            "icon": "text",
            "depth": 1
        },
        {
            "name": "CMakeLists.txt",
            "icon": "file",
            "depth": 0
        },
        {
            "name": "README.md",
            "icon": "text",
            "depth": 0
        }
    ]

    readonly property var documentOutline: [
        {
            "text": "Text pipeline",
            "depth": 0,
            "line": "1",
            "active": false
        },
        {
            "text": "Pipeline diagram",
            "depth": 1,
            "line": "10",
            "active": true
        },
        {
            "text": "Shaping API",
            "depth": 1,
            "line": "20",
            "active": false
        },
        {
            "text": "Frame budget",
            "depth": 1,
            "line": "29",
            "active": false
        }
    ]

    readonly property var codeOutline: [
        {
            "text": "PhosphorText",
            "kind": "namespace",
            "icon": "package",
            "depth": 0,
            "line": "7",
            "active": false
        },
        {
            "text": "GlyphAtlas::shapeLine",
            "kind": "function",
            "icon": "code",
            "depth": 1,
            "line": "10",
            "active": true
        },
        {
            "text": "GlyphAtlas::lookup",
            "kind": "function",
            "icon": "code",
            "depth": 1,
            "line": "42",
            "active": false
        },
        {
            "text": "GlyphAtlas::uploadDirtyRows",
            "kind": "function",
            "icon": "code",
            "depth": 1,
            "line": "68",
            "active": false
        },
        {
            "text": "RenderError",
            "kind": "enum",
            "icon": "tag",
            "depth": 1,
            "line": "94",
            "active": false
        }
    ]

    readonly property list<string> cppBreadcrumbs: ["src", "renderer.cpp", "GlyphAtlas::shapeLine"]
    readonly property list<string> headerBreadcrumbs: ["include", "glyph_atlas.h", "class GlyphAtlas"]
    readonly property list<string> qmlBreadcrumbs: ["qml", "Theme.qml", "QtObject"]
    readonly property list<string> mdBreadcrumbs: ["docs", "architecture.md", "Pipeline diagram"]

    readonly property var cppLines: [
        {
            "number": 1,
            "tokens": [["comment", "// SPDX-FileCopyrightText: 2026 Phosphor Works Team"]]
        },
        {
            "number": 2,
            "tokens": [["comment", "// SPDX-License-Identifier: LGPL-2.1-or-later"]]
        },
        {
            "number": 3,
            "tokens": []
        },
        {
            "number": 4,
            "tokens": [["keyword", "#include"], ["text", " "], ["string", "\"glyph_atlas.h\""]]
        },
        {
            "number": 5,
            "tokens": [["keyword", "#include"], ["text", " "], ["string", "<expected>"]]
        },
        {
            "number": 6,
            "tokens": []
        },
        {
            "number": 7,
            "tokens": [["keyword", "namespace"], ["text", " "], ["type", "PhosphorText"], ["text", " {"]]
        },
        {
            "number": 8,
            "tokens": []
        },
        {
            "number": 9,
            "tokens": [["keyword", "std::expected"], ["text", "<"], ["type", "LineRun"], ["text", ", "], ["type", "RenderError"], ["text", ">"]]
        },
        {
            "number": 10,
            "tokens": [["type", "GlyphAtlas"], ["text", "::"], ["func", "shapeLine", "", "strong"], ["text", "("], ["type", "QStringView"], ["text", " text, "], ["keyword", "const"], ["text", " "], ["type", "FontFace"], ["text", "& face) {"]]
        },
        {
            "number": 11,
            "tokens": [["text", "    "], ["type", "LineRun"], ["text", " run{};"]]
        },
        {
            "number": 12,
            "git": "added",
            "tokens": [["text", "    run.glyphs."], ["func", "reserve"], ["text", "(text."], ["func", "size"], ["text", "());"]]
        },
        {
            "number": 13,
            "tokens": []
        },
        {
            "number": 14,
            "tokens": [["text", "    "], ["keyword", "double"], ["text", " cursorX = "], ["number", "0.0"], ["text", ";"]]
        },
        {
            "number": 15,
            "git": "modified",
            "tokens": [["text", "    "], ["keyword", "for"], ["text", " ("], ["keyword", "const"], ["text", " "], ["type", "char32_t"], ["text", " codepoint : text."], ["func", "toUcs4"], ["text", "()) {"]]
        },
        {
            "number": 16,
            "git": "modified",
            "tokens": [["text", "        "], ["keyword", "auto"], ["text", " entry = "], ["func", "lookup"], ["text", "(face."], ["func", "id"], ["text", "(), codepoint);"]]
        },
        {
            "number": 17,
            "tokens": [["text", "        "], ["keyword", "if"], ["text", " (!entry) {"]]
        },
        {
            "number": 18,
            "active": true,
            "git": "added",
            "tokens": [["text", "            "], ["keyword", "return"], ["text", " "], ["keyword", "std::unexpected"], ["text", "("], ["type", "RenderError"], ["text", "::"], ["text", "AtlasFull", "selected"], ["text", "", "caret"], ["text", ");"]]
        },
        {
            "number": 19,
            "tokens": [["text", "        }"]]
        },
        {
            "number": 20,
            "tokens": []
        },
        {
            "number": 21,
            "tokens": [["text", "        "], ["keyword", "const"], ["text", " "], ["keyword", "float"], ["text", " px = "], ["keyword", "static_cast"], ["text", "<"], ["keyword", "float"], ["text", ">(cursorX);"]]
        },
        {
            "number": 22,
            "git": "added",
            "tokens": [["text", "        run.glyphs."], ["func", "push_back"], ["text", "({entry->uv, px, entry->advance});"]]
        },
        {
            "number": 23,
            "git": "deleted",
            "tokens": [["text", "        cursorX += entry->advance + face."], ["func", "tracking"], ["text", "();"]]
        },
        {
            "number": 24,
            "tokens": [["text", "    }"]]
        },
        {
            "number": 25,
            "tokens": []
        },
        {
            "number": 26,
            "tokens": [["text", "    run.bounds = {"], ["number", "0"], ["text", ", "], ["number", "0"], ["text", ", "], ["keyword", "static_cast"], ["text", "<"], ["keyword", "int"], ["text", ">(cursorX), face."], ["func", "lineHeight"], ["text", "()};"]]
        },
        {
            "number": 27,
            "tokens": [["text", "    "], ["keyword", "if"], ["text", " (m_dirtyRows > "], ["number", "0"], ["text", ") {"]]
        },
        {
            "number": 28,
            "tokens": [["text", "        "], ["func", "uploadDirtyRows"], ["text", "(m_atlasTexture, "], ["string", "\"glyph-atlas\""], ["text", ");"]]
        },
        {
            "number": 29,
            "tokens": [["text", "    }"]]
        },
        {
            "number": 30,
            "tokens": [["text", "    "], ["keyword", "return"], ["text", " run;"]]
        },
        {
            "number": 31,
            "tokens": [["text", "}"]]
        },
        {
            "number": 32,
            "tokens": []
        },
        {
            "number": 33,
            "tokens": [["text", "} "], ["comment", "// namespace PhosphorText"]]
        }
    ]

    readonly property var cppHeaderLines: [
        {
            "number": 1,
            "tokens": [["comment", "// SPDX-FileCopyrightText: 2026 Phosphor Works Team"]]
        },
        {
            "number": 2,
            "tokens": [["keyword", "#pragma"], ["text", " once"]]
        },
        {
            "number": 3,
            "tokens": []
        },
        {
            "number": 4,
            "tokens": [["keyword", "#include"], ["text", " "], ["string", "<QRect>"]]
        },
        {
            "number": 5,
            "tokens": [["keyword", "#include"], ["text", " "], ["string", "<QStringView>"]]
        },
        {
            "number": 6,
            "tokens": [["keyword", "#include"], ["text", " "], ["string", "<expected>"]]
        },
        {
            "number": 7,
            "tokens": [["keyword", "#include"], ["text", " "], ["string", "<vector>"]]
        },
        {
            "number": 8,
            "tokens": []
        },
        {
            "number": 9,
            "tokens": [["keyword", "namespace"], ["text", " "], ["type", "PhosphorText"], ["text", " {"]]
        },
        {
            "number": 10,
            "tokens": []
        },
        {
            "number": 11,
            "tokens": [["keyword", "enum class"], ["text", " "], ["type", "RenderError"], ["text", " {"]]
        },
        {
            "number": 12,
            "tokens": [["text", "    AtlasFull,"]]
        },
        {
            "number": 13,
            "tokens": [["text", "    InvalidFont,"]]
        },
        {
            "number": 14,
            "tokens": [["text", "    UploadFailed"]]
        },
        {
            "number": 15,
            "tokens": [["text", "};"]]
        },
        {
            "number": 16,
            "tokens": []
        },
        {
            "number": 17,
            "tokens": [["keyword", "struct"], ["text", " "], ["type", "GlyphQuad"], ["text", " {"]]
        },
        {
            "number": 18,
            "tokens": [["text", "    "], ["type", "QRectF"], ["text", " uv;"]]
        },
        {
            "number": 19,
            "tokens": [["text", "    "], ["keyword", "float"], ["text", " x = "], ["number", "0.0f"], ["text", ";"]]
        },
        {
            "number": 20,
            "tokens": [["text", "    "], ["keyword", "float"], ["text", " advance = "], ["number", "0.0f"], ["text", ";"]]
        },
        {
            "number": 21,
            "tokens": [["text", "};"]]
        },
        {
            "number": 22,
            "tokens": []
        },
        {
            "number": 23,
            "active": true,
            "tokens": [["keyword", "class"], ["text", " "], ["type", "GlyphAtlas"], ["text", " {"]]
        },
        {
            "number": 24,
            "tokens": [["keyword", "public"], ["text", ":"]]
        },
        {
            "number": 25,
            "tokens": [["text", "    "], ["keyword", "explicit"], ["text", " "], ["func", "GlyphAtlas"], ["text", "("], ["keyword", "int"], ["text", " shelfSize = "], ["number", "1024"], ["text", ");"]]
        },
        {
            "number": 26,
            "tokens": [["text", "    "], ["keyword", "std::expected"], ["text", "<"], ["type", "LineRun"], ["text", ", "], ["type", "RenderError"], ["text", "> "], ["func", "shapeLine"], ["text", "("]]
        },
        {
            "number": 27,
            "tokens": [["text", "        "], ["type", "QStringView"], ["text", " text, "], ["keyword", "const"], ["text", " "], ["type", "FontFace"], ["text", "& face);"]]
        },
        {
            "number": 28,
            "tokens": [["text", "};"]]
        },
        {
            "number": 29,
            "tokens": []
        },
        {
            "number": 30,
            "tokens": [["text", "} "], ["comment", "// namespace PhosphorText"]]
        }
    ]

    readonly property var qmlLines: [
        {
            "number": 1,
            "tokens": [["keyword", "import"], ["text", " QtQuick"]]
        },
        {
            "number": 2,
            "tokens": [["keyword", "import"], ["text", " Phosphor.Design"]]
        },
        {
            "number": 3,
            "tokens": []
        },
        {
            "number": 4,
            "tokens": [["type", "Rectangle"], ["text", " {"]]
        },
        {
            "number": 5,
            "tokens": [["text", "    id: card"]]
        },
        {
            "number": 6,
            "git": "modified",
            "tokens": [["text", "    radius: "], ["type", "Metrics"], ["text", ".radiusCard"]]
        },
        {
            "number": 7,
            "active": true,
            "tokens": [["text", "    color: "], ["type", "Theme"], ["text", ".card", "caret"]]
        },
        {
            "number": 8,
            "tokens": [["text", "    border.width: "], ["type", "Metrics"], ["text", ".lineWidth"]]
        },
        {
            "number": 9,
            "tokens": [["text", "    border.color: "], ["type", "Theme"], ["text", ".line"]]
        },
        {
            "number": 10,
            "tokens": [["text", "}"]]
        }
    ]

    readonly property var cppLinesFind: [
        {
            "number": 9,
            "tokens": [["keyword", "std::expected"], ["text", "<"], ["type", "LineRun"], ["text", ", "], ["type", "RenderError"], ["text", ">"]]
        },
        {
            "number": 10,
            "tokens": [["type", "GlyphAtlas"], ["text", "::"], ["func", "shapeLine", "", "strong"], ["text", "("], ["type", "QStringView"], ["text", " text, "], ["keyword", "const"], ["text", " "], ["type", "FontFace"], ["text", "& face) {"]]
        },
        {
            "number": 11,
            "tokens": [["text", "    "], ["type", "LineRun"], ["text", " run{};"]]
        },
        {
            "number": 12,
            "tokens": [["text", "    run.glyphs."], ["func", "reserve"], ["text", "(text."], ["func", "size"], ["text", "());"]]
        },
        {
            "number": 13,
            "tokens": []
        },
        {
            "number": 14,
            "tokens": [["text", "    "], ["keyword", "double"], ["text", " cursorX = "], ["number", "0.0"], ["text", ";"]]
        },
        {
            "number": 15,
            "tokens": [["text", "    "], ["keyword", "for"], ["text", " ("], ["keyword", "const"], ["text", " "], ["type", "char32_t"], ["text", " codepoint : text."], ["func", "toUcs4"], ["text", "()) {"]]
        },
        {
            "number": 16,
            "tokens": [["text", "        "], ["keyword", "auto"], ["text", " "], ["text", "entry", "match"], ["text", " = "], ["func", "lookup"], ["text", "(face."], ["func", "id"], ["text", "(), codepoint);"]]
        },
        {
            "number": 17,
            "active": true,
            "tokens": [["text", "        "], ["keyword", "if"], ["text", " (!"], ["text", "entry", "currentMatch"], ["text", ") {"]]
        },
        {
            "number": 18,
            "tokens": [["text", "            "], ["keyword", "return"], ["text", " "], ["keyword", "std::unexpected"], ["text", "("], ["type", "RenderError"], ["text", "::AtlasFull);"]]
        },
        {
            "number": 19,
            "tokens": [["text", "        }"]]
        },
        {
            "number": 20,
            "tokens": []
        },
        {
            "number": 21,
            "tokens": [["text", "        "], ["keyword", "const"], ["text", " "], ["keyword", "float"], ["text", " px = "], ["keyword", "static_cast"], ["text", "<"], ["keyword", "float"], ["text", ">(cursorX);"]]
        },
        {
            "number": 22,
            "tokens": [["text", "        run.glyphs."], ["func", "push_back"], ["text", "({"], ["text", "entry", "match"], ["text", "->uv, px, "], ["text", "entry", "match"], ["text", "->advance});"]]
        },
        {
            "number": 23,
            "tokens": [["text", "        cursorX += "], ["text", "entry", "match"], ["text", "->advance + face."], ["func", "tracking"], ["text", "();"]]
        },
        {
            "number": 24,
            "tokens": [["text", "    }"]]
        },
        {
            "number": 25,
            "tokens": []
        },
        {
            "number": 26,
            "tokens": [["text", "    run.bounds = {"], ["number", "0"], ["text", ", "], ["number", "0"], ["text", ", "], ["keyword", "static_cast"], ["text", "<"], ["keyword", "int"], ["text", ">(cursorX), face."], ["func", "lineHeight"], ["text", "()};"]]
        },
        {
            "number": 27,
            "tokens": [["text", "    "], ["keyword", "return"], ["text", " run;"]]
        },
        {
            "number": 28,
            "tokens": [["text", "}"]]
        }
    ]

    readonly property var cppLinesDiagnostics: [
        {
            "number": 9,
            "tokens": [["keyword", "std::expected"], ["text", "<"], ["type", "LineRun"], ["text", ", "], ["type", "RenderError"], ["text", ">"]]
        },
        {
            "number": 10,
            "tokens": [["type", "GlyphAtlas"], ["text", "::"], ["func", "shapeLine", "", "strong"], ["text", "("], ["type", "QStringView"], ["text", " text, "], ["keyword", "const"], ["text", " "], ["type", "FontFace"], ["text", "& face) {"]]
        },
        {
            "number": 11,
            "tokens": [["text", "    "], ["type", "LineRun"], ["text", " run{};"]]
        },
        {
            "number": 12,
            "diag": "info",
            "tokens": [["text", "    run.glyphs."], ["func", "reserve"], ["text", "(text."], ["func", "size", "infoSquiggle"], ["text", "());"]]
        },
        {
            "number": 13,
            "tokens": []
        },
        {
            "number": 14,
            "tokens": [["text", "    "], ["keyword", "double"], ["text", " cursorX = "], ["number", "0.0"], ["text", ";"]]
        },
        {
            "number": 15,
            "tokens": [["text", "    "], ["keyword", "for"], ["text", " ("], ["keyword", "const"], ["text", " "], ["type", "char32_t"], ["text", " codepoint : text."], ["func", "toUcs4"], ["text", "()) {"]]
        },
        {
            "number": 16,
            "diag": "error",
            "active": true,
            "tokens": [["text", "        "], ["keyword", "auto"], ["text", " entry = "], ["func", "lookup", "errorSquiggle"], ["text", "(face."], ["func", "id"], ["text", "(), codepoint);"]]
        },
        {
            "number": 17,
            "tokens": [["text", "        "], ["keyword", "if"], ["text", " (!entry) {"]]
        },
        {
            "number": 18,
            "tokens": [["text", "            "], ["keyword", "return"], ["text", " "], ["keyword", "std::unexpected"], ["text", "("], ["type", "RenderError"], ["text", "::AtlasFull);"]]
        },
        {
            "number": 19,
            "tokens": [["text", "        }"]]
        },
        {
            "number": 20,
            "tokens": []
        },
        {
            "number": 21,
            "diag": "warning",
            "tokens": [["text", "        "], ["keyword", "const"], ["text", " "], ["keyword", "float"], ["text", " px = "], ["text", "cursorX", "warningSquiggle"], ["text", ";"]]
        },
        {
            "number": 22,
            "tokens": [["text", "        run.glyphs."], ["func", "push_back"], ["text", "({entry->uv, px, entry->advance});"]]
        },
        {
            "number": 23,
            "tokens": [["text", "        cursorX += entry->advance + face."], ["func", "tracking"], ["text", "();"]]
        },
        {
            "number": 24,
            "tokens": [["text", "    }"]]
        },
        {
            "number": 25,
            "tokens": [["text", "    "], ["keyword", "return"], ["text", " run;"]]
        },
        {
            "number": 26,
            "tokens": [["text", "}"]]
        }
    ]

    readonly property var markdownLines: [
        {
            "number": 1,
            "tokens": [["func", "# Text pipeline", "", "strong"]]
        },
        {
            "number": 2,
            "tokens": []
        },
        {
            "number": 3,
            "tokens": [["text", "The text engine shapes runs through "], ["keyword", "`GlyphAtlas`"], ["text", " and"]]
        },
        {
            "number": 4,
            "tokens": [["text", "caches rasterized rows in one GPU texture."]]
        },
        {
            "number": 5,
            "tokens": []
        },
        {
            "number": 6,
            "tokens": [["type", "> [!NOTE]", "", "strong"]]
        },
        {
            "number": 7,
            "tokens": [["comment", "> "], ["text", "Every surface reads colors from "], ["keyword", "`Theme`"], ["text", " and spacing"]]
        },
        {
            "number": 8,
            "tokens": [["comment", "> "], ["text", "from "], ["keyword", "`Metrics`"], ["text", ". No renderer stores raw color values."]]
        },
        {
            "number": 9,
            "tokens": []
        },
        {
            "number": 10,
            "tokens": [["func", "## Pipeline diagram", "", "strong"]]
        },
        {
            "number": 11,
            "tokens": []
        },
        {
            "number": 12,
            "tokens": [["comment", "```mermaid"]]
        },
        {
            "number": 13,
            "tokens": [["keyword", "flowchart"], ["text", " "], ["type", "LR"]]
        },
        {
            "number": 14,
            "tokens": [["text", "    "], ["type", "Source"], ["text", " --> "], ["type", "Parser"]]
        },
        {
            "number": 15,
            "active": true,
            "tokens": [["text", "    "], ["type", "Parser"], ["text", " --> "], ["type", "GlyphAtlas", "caret"]]
        },
        {
            "number": 16,
            "tokens": [["text", "    "], ["type", "GlyphAtlas"], ["text", " --> "], ["type", "RenderPass"]]
        },
        {
            "number": 17,
            "tokens": [["text", "    "], ["type", "GlyphAtlas"], ["text", " -. "], ["string", "dirty rows"], ["text", " .-> "], ["type", "ShelfCache"]]
        },
        {
            "number": 18,
            "tokens": [["comment", "```"]]
        },
        {
            "number": 19,
            "tokens": []
        },
        {
            "number": 20,
            "tokens": [["func", "## Shaping API", "", "strong"]]
        },
        {
            "number": 21,
            "tokens": []
        },
        {
            "number": 22,
            "tokens": [["comment", "```cpp"]]
        },
        {
            "number": 23,
            "tokens": [["keyword", "auto"], ["text", " run = atlas."], ["func", "shapeLine"], ["text", "(line, face);"]]
        },
        {
            "number": 24,
            "tokens": [["keyword", "if"], ["text", " (!run) {"]]
        },
        {
            "number": 25,
            "tokens": [["text", "    "], ["keyword", "return"], ["text", " "], ["func", "resetAtlas"], ["text", "(run."], ["func", "error"], ["text", "());"]]
        },
        {
            "number": 26,
            "tokens": [["text", "}"]]
        },
        {
            "number": 27,
            "tokens": [["comment", "```"]]
        },
        {
            "number": 28,
            "tokens": []
        },
        {
            "number": 29,
            "tokens": [["func", "## Frame budget", "", "strong"]]
        },
        {
            "number": 30,
            "tokens": []
        },
        {
            "number": 31,
            "tokens": [["comment", "| "], ["type", "Stage"], ["comment", " | "], ["type", "Budget"], ["comment", " | "], ["type", "Target"], ["comment", " |"]]
        },
        {
            "number": 32,
            "tokens": [["comment", "| --- | --- | --- |"]]
        },
        {
            "number": 33,
            "tokens": [["comment", "| "], ["text", "Shape"], ["comment", " | "], ["number", "0.4 ms"], ["comment", " | "], ["text", "120 Hz"], ["comment", " |"]]
        }
    ]

    readonly property var docSnippet: [[["keyword", "auto"], ["text", " run = atlas."], ["func", "shapeLine"], ["text", "(line, face);"]], [["keyword", "if"], ["text", " (!run) {"]], [["text", "    "], ["keyword", "return"], ["text", " "], ["func", "resetAtlas"], ["text", "(run."], ["func", "error"], ["text", "());"]], [["text", "}"]]]

    readonly property var docBudgetRows: [["Shape", "0.4 ms", "120 Hz", "Pass"], ["Upload", "0.2 ms", "Dirty rows", "Pass"], ["Draw", "0.3 ms", "Instanced", "Pass"]]

    readonly property var workspaceSearchResults: [
        {
            "file": "src/renderer.cpp",
            "count": 5,
            "hits": [
                {
                    "line": 16,
                    "before": "auto ",
                    "match": "entry",
                    "after": " = lookup(face.id(), cp);"
                },
                {
                    "line": 17,
                    "before": "if (!",
                    "match": "entry",
                    "after": ") {",
                    "active": true
                },
                {
                    "line": 22,
                    "before": "push_back({",
                    "match": "entry",
                    "after": "->uv, px});"
                }
            ]
        },
        {
            "file": "include/glyph_atlas.h",
            "count": 2,
            "hits": [
                {
                    "line": 42,
                    "before": "const ",
                    "match": "Entry",
                    "after": "* lookup(int id);"
                },
                {
                    "line": 58,
                    "before": "std::vector<",
                    "match": "Entry",
                    "after": "> m_table;"
                }
            ]
        },
        {
            "file": "src/shaper.cpp",
            "count": 4,
            "hits": [
                {
                    "line": 31,
                    "before": "cache.",
                    "match": "entry",
                    "after": "Count();"
                },
                {
                    "line": 84,
                    "before": "evict(",
                    "match": "entry",
                    "after": ".shelf);"
                }
            ]
        }
    ]

    readonly property var quickOpenFiles: [
        {
            "text": "renderer.cpp",
            "icon": "code",
            "detail": "src · Recent"
        },
        {
            "text": "glyph_atlas.h",
            "icon": "code",
            "detail": "include · Recent"
        },
        {
            "text": "architecture.md",
            "icon": "text",
            "detail": "docs · Recent"
        },
        {
            "text": "atlas_pack.cpp",
            "icon": "code",
            "detail": "src"
        },
        {
            "text": "shaper.cpp",
            "icon": "code",
            "detail": "src"
        },
        {
            "text": "CMakeLists.txt",
            "icon": "file",
            "detail": "root"
        }
    ]

    readonly property var commandPaletteItems: [
        {
            "text": "Quick open file",
            "icon": "file",
            "keys": ["Ctrl", "P"],
            "group": "File"
        },
        {
            "text": "Save all files",
            "icon": "save",
            "keys": ["Ctrl", "Shift", "S"],
            "group": "File"
        },
        {
            "text": "Format document",
            "icon": "code",
            "keys": ["Ctrl", "Shift", "I"],
            "group": "Edit"
        },
        {
            "text": "Find and replace",
            "icon": "search",
            "keys": ["Ctrl", "H"],
            "group": "Edit"
        },
        {
            "text": "Split editor right",
            "icon": "paneRight",
            "keys": ["Ctrl", "\\"],
            "group": "View"
        },
        {
            "text": "Toggle Zen mode",
            "icon": "fullscreen",
            "keys": ["Ctrl", "K", "Z"],
            "group": "View"
        },
        {
            "text": "Stage current hunk",
            "icon": "check",
            "keys": ["Ctrl", "Alt", "S"],
            "group": "Git"
        }
    ]

    readonly property var symbolPaletteItems: [
        {
            "text": "GlyphAtlas::shapeLine",
            "icon": "code",
            "detail": "Line 10 · function"
        },
        {
            "text": "GlyphAtlas::lookup",
            "icon": "code",
            "detail": "Line 42 · function"
        },
        {
            "text": "GlyphAtlas::uploadDirtyRows",
            "icon": "code",
            "detail": "Line 68 · function"
        },
        {
            "text": "LineRun",
            "icon": "package",
            "detail": "Line 17 · struct"
        },
        {
            "text": "RenderError",
            "icon": "tag",
            "detail": "Line 11 · enum"
        }
    ]

    readonly property var problemsList: [
        {
            "severity": "error",
            "message": "No matching member function for call to lookup",
            "code": "clang(ovl_no_viable)",
            "file": "src/renderer.cpp",
            "location": "16:22",
            "active": true
        },
        {
            "severity": "warning",
            "message": "Implicit conversion narrows double to float",
            "code": "clang-tidy(narrowing)",
            "file": "src/renderer.cpp",
            "location": "21:26"
        },
        {
            "severity": "info",
            "message": "Convert size to std::size_t before reserve",
            "code": "clang-tidy(sign-conv)",
            "file": "src/renderer.cpp",
            "location": "12:24"
        }
    ]

    readonly property var outputLines: [
        {
            "role": "muted",
            "text": "[1/3] Building CXX object src/renderer.cpp.o"
        },
        {
            "role": "error",
            "text": "src/renderer.cpp:16:22: error: no matching member function for call to lookup"
        },
        {
            "role": "warning",
            "text": "src/renderer.cpp:21:26: warning: implicit conversion narrows double to float"
        },
        {
            "role": "muted",
            "text": "ninja: build stopped: subcommand failed."
        }
    ]

    readonly property var terminalLines: [
        {
            "prefix": "❯ ",
            "prefixRole": "accent",
            "text": "ctest --preset dev --output-on-failure"
        },
        {
            "prefix": "✓ ",
            "prefixRole": "success",
            "text": "1/3 glyph-atlas-pack   0.04 sec"
        },
        {
            "prefix": "✓ ",
            "prefixRole": "success",
            "text": "2/3 shaper-runs        0.07 sec"
        },
        {
            "prefix": "❯ ",
            "prefixRole": "accent",
            "text": "",
            "caret": true
        }
    ]

    readonly property var diffHunkRows: [
        {
            "kind": "hunk",
            "header": "@@ -11,11 +11,14 @@ GlyphAtlas::shapeLine(QStringView text, const FontFace& face)"
        },
        {
            "kind": "context",
            "oldNum": 11,
            "newNum": 11,
            "oldText": "    LineRun run{};",
            "newText": "    LineRun run{};"
        },
        {
            "kind": "added",
            "oldNum": 0,
            "newNum": 12,
            "oldText": "",
            "newText": "    run.glyphs.reserve(text.size());"
        },
        {
            "kind": "context",
            "oldNum": 12,
            "newNum": 13,
            "oldText": "    double cursorX = 0.0;",
            "newText": "    double cursorX = 0.0;"
        },
        {
            "kind": "changed",
            "oldNum": 13,
            "newNum": 14,
            "oldText": "    for (QChar ch : text) {",
            "newText": "    for (const char32_t cp : text.toUcs4()) {"
        },
        {
            "kind": "changed",
            "oldNum": 14,
            "newNum": 15,
            "oldText": "        auto entry = lookup(ch.unicode());",
            "newText": "        auto entry = lookup(face.id(), cp);"
        },
        {
            "kind": "context",
            "oldNum": 15,
            "newNum": 16,
            "oldText": "        if (!entry) {",
            "newText": "        if (!entry) {"
        },
        {
            "kind": "removed",
            "oldNum": 16,
            "newNum": 0,
            "oldText": "            return {};",
            "newText": ""
        },
        {
            "kind": "added",
            "oldNum": 0,
            "newNum": 17,
            "oldText": "",
            "newText": "            return std::unexpected(RenderError::AtlasFull);"
        },
        {
            "kind": "context",
            "oldNum": 17,
            "newNum": 18,
            "oldText": "        }",
            "newText": "        }"
        },
        {
            "kind": "added",
            "oldNum": 0,
            "newNum": 19,
            "oldText": "",
            "newText": "        run.glyphs.push_back({entry->uv, px, entry->advance});"
        },
        {
            "kind": "context",
            "oldNum": 18,
            "newNum": 20,
            "oldText": "        cursorX += entry->advance + face.tracking();",
            "newText": "        cursorX += entry->advance + face.tracking();"
        }
    ]

    readonly property var gitStagedFiles: [
        {
            "name": "atlas_pack.cpp",
            "path": "src",
            "status": "A"
        },
        {
            "name": "glyph_atlas.h",
            "path": "include",
            "status": "M"
        }
    ]

    readonly property var gitUnstagedFiles: [
        {
            "name": "renderer.cpp",
            "path": "src",
            "status": "M",
            "active": true
        },
        {
            "name": "shaper.cpp",
            "path": "src",
            "status": "M"
        },
        {
            "name": "legacy_cache.cpp",
            "path": "src",
            "status": "D"
        }
    ]

    readonly property var recentProjects: [
        {
            "name": "phosphor-text",
            "path": "~/Projects/phosphor-works/phosphor-text",
            "branch": "main",
            "when": "2m"
        },
        {
            "name": "design-language",
            "path": "~/Projects/phosphor-works/design-language",
            "branch": "feat/atlas",
            "when": "1h"
        },
        {
            "name": "phosphor-components",
            "path": "~/Projects/phosphor-works/phosphor-components",
            "branch": "main",
            "when": "1d"
        }
    ]

    readonly property var encodingOptions: [
        {
            "name": "UTF-8",
            "detail": "Default",
            "checked": true
        },
        {
            "name": "UTF-16 LE",
            "detail": "Unicode"
        },
        {
            "name": "ISO-8859-1",
            "detail": "Western"
        }
    ]

    readonly property var eolOptions: [
        {
            "name": "LF",
            "detail": "Unix",
            "checked": true
        },
        {
            "name": "CRLF",
            "detail": "Windows"
        }
    ]
}
