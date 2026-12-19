import QtQuick
import "../theme"

// An 8x8 fish with four tail frames. Mirrors cleanly with flip.
PixelSprite {
    id: root

    property string variant: "gold"
    property bool flip: false

    readonly property var variants: ({
        gold: {
            "#": "#ffa63d",
            "+": "#ffd27a",
            "-": "#d9741a",
            "o": "#0a1220"
        },
        neon: {
            "#": "#3fd0d4",
            "+": "#ff5f9e",
            "-": "#0a1220",
            "o": "#c9fff6"
        },
        guppy: {
            "#": "#ff8fb8",
            "+": "#9b8cff",
            "-": "#0a1220",
            "o": "#c9fff6"
        },
        betta: {
            "#": "#2b5fd9",
            "+": "#ff4d6d",
            "-": "#0a1220",
            "o": "#c9fff6"
        },
        clown: {
            "#": "#ffa63d",
            "+": "#fffaf0",
            "-": "#0a1220",
            "o": "#0a1220"
        },
        jelly: {
            "#": "#c4b8ff",
            "+": "#7ff0c8",
            "-": "#0a1220",
            "o": "#7ff0c8"
        }
    })

    // Body faces left, tail right; only the tail moves between the four
    // frames so the fish glides instead of thrashing.
    readonly property var swimFrames: [
        [
            "........",
            "..####..",
            ".#####++",
            "#o####++",
            ".#####++",
            "..####..",
            "........",
            "........"
        ],
        [
            "........",
            "..####.+",
            ".#####++",
            "#o####+.",
            ".#####..",
            "..####..",
            "........",
            "........"
        ],
        [
            "........",
            "..####..",
            ".#####++",
            "#o####++",
            ".#####++",
            "..####..",
            "........",
            "........"
        ],
        [
            "........",
            "..####..",
            ".#####..",
            "#o####+.",
            ".#####++",
            "..####.+",
            "........",
            "........"
        ]
    ]

    palette: root.variants[root.variant] ?? root.variants.gold
    frames: root.swimFrames
    pixelSize: 2
    animated: true
    fps: 6

    transform: Scale {
        origin.x: root.width / 2
        xScale: root.flip ? -1 : 1
    }
}
