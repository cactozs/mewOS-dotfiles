import QtQuick
import "../theme"

// Tiny pixel icon set. Grids use:
//   # body, + accent, - ink outline/shadow, o lit edge, . transparent
// Each logical pixel is Theme.unit screen pixels.
Item {
    id: root

    property string name: "fish"
    property color color: Theme.text
    property color accent: Theme.accent
    property color dark: Theme.ink
    property int pixelSize: 2

    // Lit edge for `o`, derived from the palette instead of Qt.lighter().
    readonly property color lit: Theme.blend(String(root.color), String(Theme.p.raised), 0.35)

    // One grammar for the whole set: `#` body fill, `o` lit pixel on the
    // top-left of a fill, `-` ink detail (eye, water line, shadow), `+` the
    // accent. Shapes read as silhouettes, so they survive the mono callers
    // that set color and accent to the same role.
    // Most glyphs are 8x8 so a 16px slot stays 16px at pixelSize 2; the tank is
    // 10x10 and bluetooth 9x9, which still fit the 20px slot.
    readonly property var icons: ({
        paw: [
            "........",
            ".#.#.#..",
            ".#.#.#..",
            "........",
            "..####..",
            ".######.",
            ".######.",
            "..####.."
        ],
        // Launcher: a ten-wide aquarium on a stand, water in accent, fish in ink.
        tank: [
            "..........",
            ".--------.",
            ".-o+++++-.",
            ".-++++++-.",
            ".-+----+-.",
            ".-+-+--+-.",
            ".-++++++-.",
            ".--------.",
            "..------..",
            ".........."
        ],
        fish: [
            "........",
            "...####.",
            "..#####+",
            "-#o###-#",
            "-#o#####",
            "..#####+",
            "...####.",
            "........"
        ],
        wifi: [
            "........",
            ".######.",
            "#......#",
            "..####..",
            ".#....#.",
            "...##...",
            "...##...",
            "........"
        ],
        volume: [
            "....#...",
            "...##...",
            "..###.+.",
            "#####..+",
            "#####..+",
            "..###.+.",
            "...##...",
            "....#..."
        ],
        battery: [
            "........",
            "........",
            "------..",
            "-oooo#+.",
            "-oooo#+.",
            "------..",
            "........",
            "........"
        ],
        cpu: [
            "..#..#..",
            ".------.",
            "#-o###-#",
            ".-#--#-.",
            ".-#--#-.",
            "#-####-#",
            ".------.",
            "..#..#.."
        ],
        ram: [
            "........",
            "........",
            "--------",
            "-o#####-",
            "-######-",
            "-+-+-+-+",
            "........",
            "........"
        ],
        bell: [
            "...--...",
            "..-##-..",
            ".-o###-.",
            ".-####-.",
            "-######-",
            "--------",
            "...++...",
            "........"
        ],
        gear: [
            ".#.##.#.",
            ".######.",
            "##....##",
            "#......#",
            "#......#",
            "##....##",
            ".######.",
            ".#.##.#."
        ],
        sun: [
            "........",
            ".#.##.#.",
            "..o###..",
            "#.####.#",
            "#.####.#",
            "..####..",
            ".#.##.#.",
            "........"
        ],
        moon: [
            "........",
            "..####..",
            ".o###-..",
            ".o##-...",
            ".o##-...",
            ".o###-..",
            "..####..",
            "........"
        ],
        bubble: [
            "..####..",
            ".o####+.",
            "#o######",
            "########",
            ".######.",
            "..#.....",
            ".#......",
            "........"
        ],
        cloud: [
            "........",
            "...####.",
            "..o#####",
            ".o######",
            "########",
            "########",
            ".######.",
            "........"
        ],
        rain: [
            "...####.",
            "..o#####",
            ".o######",
            "########",
            ".######.",
            "........",
            ".#..#..#",
            "+..+..+."
        ],
        snow: [
            "...####.",
            "..o#####",
            ".o######",
            "########",
            ".######.",
            "........",
            "..+..+..",
            ".+..+..+"
        ],
        close: [
            "#......#",
            "##....##",
            ".##..##.",
            "..####..",
            "..####..",
            ".##..##.",
            "##....##",
            "#......#"
        ],
        power: [
            "...##...",
            "...##...",
            "..#..#..",
            ".#....#.",
            "#......#",
            "#......#",
            ".#....#.",
            "..####.."
        ],
        // The real rune: a full-height stem, the X crossing at its midpoint and
        // the two right-hand bows running from the stem ends to the X.
        bluetooth: [
            "....#....",
            ".#..##...",
            "..#.#.#..",
            "...###...",
            "....#....",
            "...###...",
            "..#.#.#..",
            ".#..##...",
            "....#...."
        ],
        calendar: [
            ".#....#.",
            "--------",
            "-++++++-",
            "--------",
            "-#-##-#-",
            "-#-##-#-",
            "--------",
            "........"
        ],
        mic: [
            "...--...",
            "..-o#-..",
            "..-o#-..",
            "..-o#-..",
            "..-o#-..",
            ".-####-.",
            "..-..-..",
            "...##..."
        ],
        layout: [
            "........",
            "--------",
            "-o##-##-",
            "-o##-##-",
            "-o##-##-",
            "-o##-##-",
            "--------",
            "........"
        ],
        search: [
            "..###...",
            ".#o..#..",
            "#.....#.",
            "#.....#.",
            ".#...#..",
            "..###.#.",
            "......##",
            "........"
        ],
        arrowLeft: [
            "........",
            "..#.....",
            ".###....",
            "#######.",
            "#######.",
            ".###....",
            "..#.....",
            "........"
        ],
        arrowRight: [
            "........",
            ".....#..",
            "....###.",
            ".#######",
            ".#######",
            "....###.",
            ".....#..",
            "........"
        ],
        lock: [
            "..----..",
            ".-#..#-.",
            ".-#..#-.",
            "--------",
            "-o##+##-",
            "-o##+##-",
            "-######-",
            "--------"
        ],
        drop: [
            "........",
            "...##...",
            "..####..",
            ".#o####.",
            "#o######",
            "#o######",
            ".######.",
            "..####.."
        ],
        check: [
            "........",
            "......##",
            ".....##.",
            "....##..",
            "#..##...",
            "##.##...",
            ".###....",
            "..#....."
        ],
        coffee: [
            "........",
            ".+..+...",
            "..+..+..",
            "--------",
            "-o####-.",
            "-######+",
            "-o####-.",
            "..----.."
        ],
        // Caps lock: the ⇪ arrow over a base. Used by the OSD.
        caps: [
            "........",
            "...##...",
            "..####..",
            ".######.",
            "########",
            "...##...",
            "........",
            ".######."
        ],
        // A grid of four tiles with the live one in accent: the icon set itself.
        icons: [
            "........",
            "+++..###",
            "+++..###",
            "+++..###",
            "........",
            "###..###",
            "###..###",
            "###..###"
        ],
        clipboard: [
            "...++...",
            "--------",
            "-o#####-",
            "-o#---#-",
            "-o#####-",
            "-o##--#-",
            "--------",
            "........"
        ],
        image: [
            "--------",
            "-o#####-",
            "-o#++##-",
            "-##++##-",
            "-##---#-",
            "-#---##-",
            "--------",
            "........"
        ],
        restart: [
            "..####..",
            ".#....+.",
            "#....+++",
            "#....++.",
            "#......#",
            ".#....#.",
            "..####..",
            "........"
        ],
        // A doorway and an arrow leaving it to the right.
        logout: [
            "..----..",
            "..#.....",
            "..#..+..",
            "..#.+++.",
            "..#..+..",
            "..#.....",
            "..----..",
            "........"
        ],
        // Bell with one accent stroke struck through it, corner to corner.
        bellOff: [
            "...--..+",
            "..-##-+.",
            ".-o##+-.",
            ".-##+#-.",
            "-##+###-",
            "--+-----",
            "...++...",
            "........"
        ],
        wifiOff: [
            ".......+",
            ".#####+.",
            "#....+.#",
            "..##+#..",
            ".#.+..#.",
            "..+##...",
            "...##...",
            "........"
        ],
        // Speaker with the accent cross where its waves used to be.
        volumeOff: [
            "....#...",
            "...##+.+",
            "..###.+.",
            "#####+.+",
            "#####...",
            "..###...",
            "...##...",
            "........"
        ],
        // A note: now playing in the bar, in quick settings and in the OSD.
        music: [
            "....####",
            "....#..#",
            "....#..#",
            "....#...",
            "..###...",
            ".####...",
            ".###....",
            "........"
        ],
        play: [
            "........",
            "..#.....",
            "..##....",
            "..###...",
            "..####..",
            "..###...",
            "..##....",
            "..#....."
        ],
        pause: [
            "........",
            ".##..##.",
            ".##..##.",
            ".##..##.",
            ".##..##.",
            ".##..##.",
            ".##..##.",
            "........"
        ],
        prev: [
            "........",
            "..#....#",
            "..#...##",
            "..#..###",
            "..#..###",
            "..#...##",
            "..#....#",
            "........"
        ],
        next: [
            "........",
            "#....#..",
            "##...#..",
            "###..#..",
            "###..#..",
            "##...#..",
            "#....#..",
            "........"
        ],
        // Launcher `>` prefix: a tiny window with a prompt.
        terminal: [
            "--------",
            "-o....+-",
            "--------",
            "-#....+-",
            "-#..#..-",
            "-#...#.-",
            "--------",
            "........"
        ],
        // Launcher url prefix: a globe with a meridian.
        web: [
            "..####..",
            ".#.##.#.",
            "#..##..#",
            "#..##..#",
            "#..##..#",
            "#..##..#",
            ".#.##.#.",
            "..####.."
        ],
        // Mains power: a small bolt next to the battery while on AC.
        bolt: [
            "....++..",
            "...++...",
            "..+++...",
            ".+++++..",
            "...++...",
            "..++....",
            ".++.....",
            "........"
        ],
        // Launcher `=` prefix: two bars, the whole calculator.
        equals: [
            "........",
            "........",
            ".######.",
            "........",
            "........",
            ".######.",
            "........",
            "........"
        ],
        // Desktop widgets: round clock face, hourglass, favourite heart.
        clock: [
            "..####..",
            ".#....#.",
            "#...#..#",
            "#...##.#",
            "#......#",
            ".#....#.",
            "..####..",
            "........"
        ],
        timer: [
            "########",
            ".#....#.",
            "..#..#..",
            "...##...",
            "...##...",
            "..#..#..",
            ".#....#.",
            "########"
        ],
        heart: [
            "........",
            ".##.##..",
            "#######.",
            "#######.",
            ".#####..",
            "..###...",
            "...#....",
            "........"
        ]
    })

    readonly property var grid: root.icons[root.name] !== undefined ? root.icons[root.name] : root.icons.fish
    readonly property int cols: root.grid.length > 0 ? root.grid[0].length : 0
    readonly property int rows: root.grid.length

    implicitWidth: root.cols * root.pixelSize
    implicitHeight: root.rows * root.pixelSize

    function colorFor(ch: string): color {
        if (ch === "#")
            return root.color;
        if (ch === "+")
            return root.accent;
        if (ch === "-")
            return root.dark;
        if (ch === "o")
            return root.lit;
        return "transparent";
    }

    Canvas {
        id: canvas

        anchors.centerIn: parent
        width: root.implicitWidth
        height: root.implicitHeight
        antialiasing: false
        renderTarget: Canvas.Image

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const s = root.pixelSize;
            const data = root.grid;
            for (let y = 0; y < data.length; y++) {
                const row = data[y];
                for (let x = 0; x < row.length; x++) {
                    const ch = row[x];
                    if (ch === "." || ch === " ")
                        continue;
                    ctx.fillStyle = root.colorFor(ch);
                    ctx.fillRect(x * s, y * s, s, s);
                }
            }
        }
    }

    onNameChanged: canvas.requestPaint()
    onColorChanged: canvas.requestPaint()
    onAccentChanged: canvas.requestPaint()
    onDarkChanged: canvas.requestPaint()
    onLitChanged: canvas.requestPaint()
    onPixelSizeChanged: canvas.requestPaint()
}
