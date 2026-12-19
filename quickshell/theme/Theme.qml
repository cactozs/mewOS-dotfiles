pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import "../services"

// mew.aqua design tokens.
// One logical pixel is two screen pixels. Keep every size on the 4px grid.
//
// Colors come from the wallpaper through matugen (services/Matugen.qml): the
// Material 3 roles matugen writes are mapped onto the pixel palette below.
// The two hand-built palettes stay as the fallback for a fresh clone before
// the first `matugen image ...`, so the shell never renders colorless.
Singleton {
    id: root

    readonly property string mode: Settings.themeMode
    readonly property bool motion: Settings.motion

    readonly property var fallbackNight: ({
        deepest: "#0b1a2b",
        bg: "#10243a",
        surface: "#17324d",
        raised: "#1f4263",
        outline: "#2f6a8f",
        ink: "#0a1220",
        text: "#e6f5ff",
        muted: "#8fb3c8",
        disabled: "#51708a",
        aqua: "#3fd0d4",
        mint: "#7ff0c8",
        pink: "#ff8fb8",
        coral: "#ff7a6b",
        orange: "#ffa63d",
        lemon: "#ffe27a",
        lilac: "#9b8cff",
        error: "#ff5f6d",
        shadow: "#060d18"
    })

    readonly property var fallbackDay: ({
        deepest: "#c9e8e4",
        bg: "#e4f6f3",
        surface: "#fdf5e4",
        raised: "#fffaf0",
        outline: "#2b4a63",
        ink: "#1d3347",
        text: "#1d3347",
        muted: "#5a7a90",
        disabled: "#8aa6b5",
        aqua: "#2ba8c4",
        mint: "#4fc9a8",
        pink: "#ff6fa5",
        coral: "#ef6a5a",
        orange: "#f29a2e",
        lemon: "#e7b93f",
        lilac: "#7b6fe0",
        error: "#d94a58",
        shadow: "#6a8a94"
    })

    // ---- wallpaper palette ---------------------------------------------------

    // "#rrggbb" / "#aarrggbb" -> [r, g, b] in 0..1. Garbage reads as black.
    function parseHex(value: string): var {
        let h = String(value).replace("#", "");
        if (h.length === 8)
            h = h.slice(2);
        const out = [0, 0, 0];
        for (let i = 0; i < 3; i++) {
            const v = parseInt(h.slice(i * 2, i * 2 + 2), 16);
            out[i] = isNaN(v) ? 0 : v / 255;
        }
        return out;
    }

    function hex2(v: real): string {
        const n = Math.max(0, Math.min(255, Math.round(v * 255)));
        const s = n.toString(16);
        return s.length < 2 ? "0" + s : s;
    }

    // Mixes `b` into `a` by t (0..1), both hex strings.
    function blend(a: string, b: string, t: real): string {
        const x = root.parseHex(a);
        const y = root.parseHex(b);
        return "#" + root.hex2(x[0] + (y[0] - x[0]) * t)
            + root.hex2(x[1] + (y[1] - x[1]) * t)
            + root.hex2(x[2] + (y[2] - x[2]) * t);
    }

    // Relative luminance of a hex color, 0..1.
    function luma(value: string): real {
        const c = root.parseHex(value);
        const ch = (v) => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * ch(c[0]) + 0.7152 * ch(c[1]) + 0.0722 * ch(c[2]);
    }

    // Keeps a palette role only while it stays legible on `against` (M3
    // containers are pale in light schemes and deep in dark ones, so the same
    // role is not always the readable pick). Falls back to the sibling role.
    function readable(candidate: string, against: string, sibling: string): string {
        const a = root.luma(candidate);
        const b = root.luma(against);
        const ratio = (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
        return ratio >= 3 ? candidate : sibling;
    }

    // Material 3 roles -> mew.aqua roles. One accent (primary) for anything
    // you can act on, tertiary for the current selection and time, error for
    // danger. Everything else is a neutral surface.
    function buildPalette(fallback: var, m: var, dark: bool): var {
        if (!m || m.primary === undefined || m.surface === undefined)
            return fallback;
        return {
            deepest: m.surface_container_lowest,
            bg: m.surface,
            surface: m.surface_container,
            raised: m.surface_container_high,
            // outline_variant alone nearly vanishes on paper; lean it toward
            // the text color so the 2px frames stay frames.
            outline: root.blend(m.outline_variant, m.on_surface, 0.42),
            ink: m.on_primary,                                  // text on accent fills
            text: m.on_surface,
            muted: m.on_surface_variant,
            disabled: root.blend(m.on_surface_variant, m.surface, 0.45),
            aqua: m.primary,
            mint: m.secondary,
            pink: root.readable(m.tertiary_container, m.surface_container_low, m.tertiary),
            coral: m.error,
            orange: root.blend(m.tertiary, m.error, 0.35),      // warn
            lemon: m.tertiary,
            lilac: m.secondary_container,
            error: m.error,
            // A hard offset shadow only reads as a shadow when it is darker
            // than the plate. M3's lowest surface is white in light schemes,
            // so there the shadow is mixed out of the text colour instead.
            shadow: dark ? m.surface_container_lowest
                : root.blend(m.on_surface, m.surface_container, 0.22)
        };
    }

    readonly property var night: root.buildPalette(root.fallbackNight, Matugen.dark, true)
    readonly property var day: root.buildPalette(root.fallbackDay, Matugen.light, false)

    readonly property var p: root.mode === "day" ? root.day : root.night
    readonly property bool light: root.mode === "day"

    // A new wallpaper means a new system palette too (niri, foot, GTK, bat,
    // nvim, zed all derive from these tokens). Debounced: matugen writes the
    // two files one after another.
    Timer {
        id: systemThemeSync

        interval: 400
        onTriggered: {
            if (Settings.systemTheme)
                SystemTheme.applyAll();
        }
    }

    onNightChanged: systemThemeSync.restart()
    onDayChanged: systemThemeSync.restart()
    // Switching day/night flips the system palette to light/dark too.
    onModeChanged: systemThemeSync.restart()

    // Semantic roles. UI code talks in these, sprites in raw palette values.
    // One accent (aqua) marks anything you can act on, signal (lemon) marks
    // the current selection, alert marks danger. Everything else is neutral.
    readonly property color canvas: root.p.deepest
    readonly property color plate: root.p.surface
    readonly property color raised: root.p.raised
    readonly property color line: root.p.outline
    readonly property color ink: root.p.ink
    // A dark edge for hard offsets (key feet, 1px feet of raised blocks).
    // `ink` is the text colour "on accent" and turns white in the day theme,
    // where a foot drawn with it disappears into the cream plate.
    readonly property color edge: root.light ? root.p.text : root.p.ink
    readonly property color scrim: root.p.deepest
    readonly property color text: root.p.text
    readonly property color muted: root.p.muted
    readonly property color disabled: root.p.disabled
    readonly property color accent: root.p.aqua
    readonly property color signal: root.light ? root.p.orange : root.p.lemon
    readonly property color alert: root.p.coral
    readonly property color dot: root.p.pink
    readonly property color shadow: root.p.shadow

    // Night lights turn into ink on cream, so they get their own roles.
    readonly property color clockColor: root.light ? root.p.text : root.signal
    readonly property color attention: root.light ? root.p.text : root.signal
    readonly property color cool: root.light ? root.p.aqua : root.p.mint

    // Spacing scale: everything is 4/8/12/16.
    readonly property int unit: 2
    readonly property int border: 2
    readonly property int notch: 4
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int gapTight: 4
    readonly property int gapGroup: 12

    // Controls. The bar is one row of 24px controls; panels use 32/36/40.
    readonly property int control: 24
    readonly property int rowH: 32
    readonly property int rowHLoose: 36
    readonly property int listRow: 40
    readonly property int barHeight: Settings.barHeight
    readonly property int barPadding: 12

    // Type scale. Pixel sizes are even; 10 is the smallest legible step.
    readonly property int micro: 10
    readonly property int body: 12
    readonly property int title: 16
    readonly property int clock: 24
    readonly property int hero: 48

    readonly property int animFast: 90

    // Fonts are bundled so the shell looks the same on every machine.
    // Silkscreen has no Cyrillic, so it is only used for digits.
    readonly property string uiFont: pixel.name.length > 0 ? pixel.name : "Pixelify Sans"
    readonly property string headingFont: root.uiFont
    readonly property string displayFont: silkscreen.name.length > 0 ? silkscreen.name : "Silkscreen"
    readonly property string monoFont: mono.name.length > 0 ? mono.name : "Departure Mono"

    // The one allowed width calculation: equal cells inside a gap grid.
    function cellWidth(total: real, columns: int, gap: int): int {
        return Math.floor((total - gap * (columns - 1)) / columns);
    }

    function px(n: int): int {
        return n * root.unit;
    }

    function alpha(color: color, value: real): color {
        return Qt.rgba(color.r, color.g, color.b, value);
    }

    FontLoader {
        id: pixel
        source: Qt.resolvedUrl("../assets/fonts/PixelifySans.ttf")
    }

    FontLoader {
        id: silkscreen
        source: Qt.resolvedUrl("../assets/fonts/Silkscreen-Regular.ttf")
    }

    FontLoader {
        id: mono
        source: Qt.resolvedUrl("../assets/fonts/DepartureMono.otf")
    }
}
