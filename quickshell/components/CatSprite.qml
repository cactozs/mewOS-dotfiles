// Code-defined 112x56 pixel cat. Edit the palette and row strings to change the sprite.
import QtQuick
import "../theme"

PixelSprite {
    id: root

    property string mood: "sleep" // sleep | awake | happy
    property bool blinking: false
    property int breathOffset: 0
    pixelSize: 1

    transform: Translate {
        y: root.mood === "sleep" && Theme.motion ? root.breathOffset : 0
    }

    SequentialAnimation on breathOffset {
        running: root.mood === "sleep" && Theme.motion
        loops: Animation.Infinite
        PauseAnimation { duration: 900 }
        NumberAnimation { to: 1; duration: 120 }
        PauseAnimation { duration: 900 }
        NumberAnimation { to: 0; duration: 120 }
    }

    // Each character selects one fur, shadow, face, or eye color; . is transparent.
    readonly property var catPalette: ({
        "#": "#070305",
        "a": "#2e1211",
        "b": "#5c1c15",
        "c": "#751605",
        "d": "#4a405a",
        "e": "#9a250f",
        "f": "#bf4126",
        "g": "#d64810",
        "h": "#e45519",
        "i": "#da5226",
        "j": "#f87732",
        "k": "#e77450",
        "l": "#539c46",
        "m": "#fd8139",
        "n": "#ee8959",
        "o": "#8edc51",
        "p": "#6d5396",
        "q": "#b66daa",
        "r": "#d6a1a5",
        "s": "#b79ddf",
        "t": "#b89de3",
        "u": "#d69cdf",
        "v": "#f0cdde",
        "w": "#f5d9f5",
        "x": "#fae4f7"
    })

    readonly property var sleepFrames: [
        [
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "................................................................................................................",
            "......................................cccccccccccccccccc........................................................",
            "...............................ceeghhghhhgggmmmmmgggmmmmccccc................................eeecc..............",
            ".............................cchhjmjjmjjgggghmmmmhggggmmmggggccc.............................gmmmc..............",
            "..........................cccjjmmhhjmmjjjggggmmmjjhgggmmmggggmmjeccc.......................juuuumc..............",
            "..........................cccjjmmhhjmmmmjggggmmmmjhgggmmmggggmmjeccc.......................juuuumc..............",
            ".......................cccjjjmmmjhgggghhjmjgggggmmmhgggmjjgggjmmjgggcc...................cnruuuuuc..............",
            ".......................ceejjjjmmmjmghghhjmmhggggjmmjgggmjjgggjmmggggee...................enquuuuuc..............",
            ".....................cejjjhgggmmmmmmmmmmhjmmggggjmmmgggmjmgggjmmgghhmjccc............cccerquuuuuec..............",
            "...................ecjjhgggjjhggggmmmmmmjjmmmhhggmmmggghhmgggjjjghmmmmgggccc.........cnuuquuuuuuec..............",
            ".................eejjjjjjjjjjjjmmjggmmmmmmmmmmmhghmmmmgggmmggjmmghmmmggghmmmgecccccccjuqquuuuuuuec..............",
            "................ejjjjhhhjjjgghhmmmmmggjjwmmmmmmjggjmmmgggmjggjjmhhmjmggjjmmmjmcmmmjjhjjjjgeeuuuue...............",
            "................ejjjjhhhjjjgghhmmmmmggjjxmmmmmmmggjmmmgggmjggjjmhhjjmggjjmmmjmcmmmmmhjjjjeccuuuue...............",
            "..............cejhhhggggggjjjjmmmmmmjjggqwwmmmmmmggmmmgggmjggjmmhgjjmhjjmmmjm#mjmmmmmmjmmmjjcukkc...............",
            ".............cjjhggggghjjjjjjjgggggggmmmj#swvmmmmjgmjjjgggmggjmmmgjjmmjjjmjm#ghjmmmmmmmmjjmmjeggc...............",
            "............chgggggghjjjjmhgggggggggggggjjm#xxxmjjjgmmmgghjhhmmmmhjjmmjjjmmh#ghgmmjmmmmhhgmjjjjjgc..............",
            "..........ccjhggghhhjjjhgggggggggjjmgggghjmm#wwxmmjgmmmggjmhhmmmmjmmmmmjmjj#jjhggggjmmmmmjghmmgggjec............",
            "..........ccigghhjjjjjhggggggjjjjjmmjmgggjjjjaawwjjgjjmggmjhhjmmjmvvmmmmjhh#jjmmhhgghmmmmjhgmmgggjgm............",
            ".........effggghjjjjjhgggggjjmjjjjjjjjmmghjjj##wwmjhjjmjjmmhhmmxmjnnmmmhhhh#jmmmmmjjghmjjjhhmmggjmgjfcc.........",
            ".........effggghjjjjjhgggggjjmjjjjjjmjmmghjjj##wwmjhjjmjjmmhhmmxmjnnmmmhhhh#jmmmmmjjghjjjjhhmmggjmgjfcc.........",
            ".........eggghhhjjjjggggjjjjjjjjjggggjjjjhhjwmm#wwxjmmjhmmmmmmmxwmmmmmmjg##jmjmmvvmmmg#jjmjjjjggjjgjjccccccccc..",
            ".........effhhhjjjjggggjjjjjgggggghhjjmmmjhjjxxdwwwxjjmjjxmmmmwxwxjmmjmmj##wxjmmjjmmmm#xxxmmjgmmjmgjmccjjjjjjjec",
            "........efgghjjjhgggghjjjjgggggggjjjmjjjmmmmjxxpswwwwwjmmwmmmmwwwmmmmmmhg##xwxxmmmjmmmx##xxnmgjjxmgmmjjajjheeeee",
            ".......eefhhhjjhgggghjjjgggghjjjhjmrwjhhmjjvwwwrtwwwwwmmmxmjjwwwwwwwmjggggg#wwxxvv#emmxxx#xxhjxxxgjmgmm#eeequuu.",
            ".....eehhgiijjggggggjjjgggjjjjwwwwwwjwjjmxjmwxxdtxwwxxnvwwmwwwwwtwwwwjggggg#swttxxxa#jxxx#xxjxxxxgmmjmm#qqquuu..",
            "...eehjjgfiihjggghhjjjjgjjjjwwwwwwwwwwwwwwwwxxxdttwwwwmwwwwwwwwwtwxxjjjjhffg#uwwttxxx#xwxx#xxxxxfxjgmjj#qquu....",
            "...eehjjgfiihjggghhjjjjgjjjjwwwwwwwwwwwwwwwwxxxdttwwwwnwwwwwwwwwtwxxjjjjhffg#uwwttxxx#xxxx#xxxxxfxjgmmj#qquu....",
            "..ehhjjjjeeehhgghhhhjjgjjjjwwwwwwwwwwwwwwwwwwtt#tttwwwxxwwwwwtwwpwwwwmvjjjmh#txwwwtxwxxxxxxxxxxxxjgjjhhcquu.....",
            ".egjjjjjee##egggfhhhh##########wwwwwtwwwwwwwt##tttttttwxtwxtttxtswwwwwwwwwwwj#ttwwwtwxxxwxxxxxxxjjrjjjjecq......",
            ".eiiijjejjee#eefe####ggjjjjjwxw####tvwttwttt#aaqqqqqppttttttttttptttwwwwwwwwww##ttwwwwxxwwfxxx##wxxmjjjf#.......",
            "eiiiijijjjjjh####ggghgjjjjjwwwwwxww##tttqwwwwwwxwwwv#######tttttptttwwwwwwwwwwwqssswwwxwww#ixx###xxmmjjb........",
            "eiiiigfjjjjjjjhhihhhgjjjjjxwwwwwwxjjj#qqwwwwwwwwwwxwxxxxxxx###ttpttttwwwwwwwwwwwdddpqxwwwxxa#xwwx##njii#........",
            "eiiiieehhjjjhhhhhhhhgjhhkktuuwwwwjjjjj##wwwwxwwwwwwwwwwxxxxrrqpsptttttwwvwwwwwwwwwv##ssvvw#xxxwxjjj#hee.........",
            "eiiiieehhjjjhhhhhhhhgjhhkktuuwwwwjjjjj##wwwwwwwwwwwwwwwxxxxrrqpsptttttwwvwwwwwwwwwv##ssvvw#xxxxxjjj#hee.........",
            ".eiiieehhjjjhehhhhhheiiittttttthhhhjjjjj#xwwxwwwwwwwwwxxxxxxxxx#sptttttttwwwxwwwttwwwtd#####wwtttxjj#...........",
            "..eeeeeefiiiiieeeeeeeeeeeepqsstiihhhjhjj#tuwtwwwwwwwwwwwxjxxxxx#p.pptttttttutwwpssxwwpqtttwx#####wxbeee.........",
            "......eeeeeeeee................eeeeiiiff#ttttttttwwwwwwwwwjxxxjx#...ptttttttttwsxxwwpttttwxxxxxxx###............",
            "...................................eee...pppptttttttttwwwwjwwxkx#....pppttttttttttvqstwwwwwxxxxxxxxx###.........",
            ".............................................pppppttttttwwqwwxft........pppppttttttqttwwwwwwxxxxxxxxxxx#........",
            "..................................................ppppttttstttq................pttpsttwwwwwwwwwxixxxixxx#.......",
            "..................................................ppppttttstttq................pttpsttwwwwwwwwxxixxxixxx#.......",
            "......................................................ppttsttt....................pppttttttvxwxxwgxxwkkx#.......",
            ".....................................................................................pppptttttwwwfxwxqqt#.......",
            ".........................................................................................ppppttttfttppp.........",
        ]
    ]

    readonly property var awakeFrames: [
        [
            "................................................................................................................",
            "...................................................................................bcb#.........................",
            "..................................................................................aeffba........................",
            ".................................................................................#mruukib.......................",
            ".................................................................................#kruucen.......................",
            "................................................................................abruuuqkn.......................",
            "................................................................................bcuuuuuqeca.....................",
            "...............................................................................bkkuuuuuqeca.....................",
            "...............................................................................ckkuuuuuuqea.....................",
            "...............................................................................ckkuuuuuuqca#....................",
            "..............................................................................#kefquuuqqqjfc...............ccccb",
            "..............................................................................#kffqquuqqejfcbbb.........#bbkkfcb",
            "..............................................................................#jffqqqqkffjieeeeaaa.....aaeejiecb",
            ".....................................#accccccccccccccccb##..#.................#jeeeefjjjjjjjgjjgjfcccccjjjeqqqeb",
            "................................cefiieggggggjjjjjggggjjnccccb.................#jeemkjjjjjjmjhjjgjjigiijjjeqqqqeb",
            ".............................aaafjjjjkjjggggjjjjjhgggjjmkfffebbba.............#jjjjjjjhhhjjjjmjjghjghjjeekqqquba",
            "..........................cccjjjjgghjjjjjgggggjjjjjgggjjjggggjjjjccc.........acjmmmmjghhhgjmmggjghjgjjjqqqquuua.",
            ".......................###eeejjjjgghjjjjjggggghjjjjggghjjjgggjjjjeee###......acjjjjmjjjjjghjmggmghjjhjjecqquuc..",
            ".......................bccjjjjjjjjjgggggjjjggggjjjjggggjjjgggjjjjgggccb.....bcijjjjjjjrvvnnjjgivghjjhjjecqqqba..",
            ".....................bbkkkhggghjjjjjjjjjhjjjhggjjjjjjggjjjgggjjjjgghkkfbba..cemjjjjjjmwwxvnnjgfwghmnhjjecqqfc...",
            "...................bcjjjhggjjjgggjjjjjjjjjjjjjhgghjjjggjjjgggjjjjggjjjjggec.ijjgggggf#ld##qxxjkwnrwihjjmjica....",
            ".................##eejjhhggjjjgggjjjjjjjjjjjjjhgghjjjggggjghgjjjjggjjjjggee.gggghjjrr#xr#la#wnnxvxvgjjjjjje.....",
            ".................bcjjjjjjjjjjjjjjggggjjjjjjjjjjgghjjjjgggjjhgjjjjggjjggghhj.gggghjmvv#xr#la#wnnxwxwfnnnmjjc.....",
            "................cjjjjhhghjjggghjjjjjgggjrjjjjjjjgggjjjgggjjhgjjjjggjjgggjjj.fgjvnmmvv####ol#wxxxxxxx###njjia....",
            "...............cjjjgggggggjjjjjjjjjjjjgfwwvwjjjjjhgjjjgggjjhgjjjjggjjhgjjjj.fgjjrvjnnvooool#sxxxwwv#q#l#amja....",
            ".............##cjgiiggggggjjjjjjjjjjjjjj#swwvkjjjhgjjjgggjjhgjjjjggjjhhjjjj.qnrjnnjjnrddddlpsxwwxrddd#l##iha....",
            ".............bcjiggggggjjjjjhjgggggggjjjja#wwrjjjjjjjjjgggjhgjjjjggjjjjhjjj.ssskkkjmmn####pxsxxwxp#l##l##gga....",
            "............ciiggggggjjjjjhgggggggggggggjjj##wwjjjjggjjgggjhhjjjjhgjjjjgjjjk#dswwwvvwwwwwwwxwvvxxp#lloowvjja....",
            "...........biigggggjjjjggggggggggjjjgggggjjjk#wvkjjggjjhgjjhgjjjjjhjjjjjjjjh#dswwwwwwwwxwwwwwkkknrva#aankjja....",
            "...........bigggggijjjjggggggggggjjjgggggjjjkavwnnjggjjhgjjhgjjjjjjnjjjjjjjhadswwwwwwwwxwwwwwkfknrx###akjjja....",
            ".........#bfgggghjjjgggggggjjjjjjggggjjjgghjnkbvwvrigjjjjjjjhjjvwkvrjjjjhhjgffpstswwwwwwwwwwwwx#xxxxwxvjjme.....",
            ".........acfggghgjjjgggggggjjjjjjggggjjjggghwnj#wwwnjjjhhjjjjjjvwnkkjjjjggggffpdstswwwwwwwwwwdaqxxxxwxwnnea.....",
            ".........acfghhgjjjggggggjjjhgggggggggjjjgggvvv#wwwvrjjhhnjjjkrvwvnjjjjjjhhgffp#qsswwwwwwwwww##sxxxwwwxrnc......",
            ".........befhhhhjjjggggjjjjjhggggggjjjjjjjjhjvw#wwwwrnjjhvjjjnwwwvnjjjjjjjjggksp##sssswwwwwwxuu#xxxwwwwwvb......",
            ".......bbefigjjjiggggjjjjgggghhhhjjkkjjhjjjnnvw#sswwwvjjjvjjjwwwwwwwjjjjgghjjifspp##astsswwwwwwwsvxwsup.........",
            ".......ccefigjjjgggihjjjjgggghjikkkrrjjhjjjnwww#sswwwvjjkvjjkwwwwwwwnjgggghjjjispp##asttswwwwwwwuvwwssp.........",
            ".....ccigiegjjjggggjjjjgggjjjjrwwwwwvknjjnjjwww#sswwwwjnwwjvwwwwwwwwwjggggggjjjssspppdssttvwwwwwwussp...........",
            "...#chjjjfeihjjggghjjjjggjjjrwwwwwwwwwwwwwwwwww#ssswwwnrwwwwwwwwwwwwjjjjjjjjgggirsttsstssppppppppppsqb..........",
            "..beijjjjieehhhggghjjjgjjjjvvwwwwwwwwwwwwwwwwssptstwwwwwwwwwwswwwwwwwrjnjjjjjjghkqwwwvtstpppppppssswqb..........",
            "..cehjjjjiebihggghhjjjgjjjnwwwwwwwwwwwwwwwwwwqssssswwwwwuvwwwswstwwwwrkwkjjjjjghffwwwwsstpppppppssswqb..........",
            ".#fgjjhjjee#egggffhihe##########wwwwuwwwwwwwsa#sssttsswwswwusswsswwwwwwwwwwrjjjjffswwwwutttsttsssvwwqb..........",
            "bciigjieejjc#eeeeeb##bfjjjjjrwww###ttutstttt########ppsssssstsstssttwwwwwwwwwwvvvvstsswwwwwwwwwwwwws##..........",
            "begggjffjjjjga####egggjjjjjvwwwwwvw##sttwwwwwwwwwwww#######pttssstttwwwwwwwwwwwwwwpssswwwwwwwwwwwwws#dd.........",
            "begggifijjjjhjifffiggjjjjjrvwwwwwrrbbssswwwwwwwwwwww#######pssttssttwwwwwwwwwwwwww#ssswwwwwwwwwwwwwpdww.........",
            "begggeeggjjjhggggggggjjhhnsuwuwwwjjjjjb#wwwwwwwwwwwwwwwwwwxxsppqssssstswwuwwwwwwwwvpppddduuuswwuspapwwwwwwrrr...",
            "bbiigeeghgjjhggggggffghhhrttutwwvhhjjjcavwwwwwwwwwwwwwwwwxwxxd#pssstttswwswwwwwwwwwssp###sssswwssd#swwwwwwwxx...",
            ".#eefeeggghigefggggeeigggrtttttuhggjjjjkptwwwtvwwwwwwwwwwxxwwxxa#ppstttssvwsswwwwswwwwppp####sss#psswwwwwwwwwxa.",
            "..bcceeeefffffeebbbbbaaaaaadddpqfffgjihipssstsstswwwwwwwwrvwwvkxw.#ptsststsssswspuwwvssttvwwwqpppppppssvuwwrwwvv",
            ".....beeeeeeeeee...............bceeiigfepttsssstssssuwwwwwjvwvjxv...pttsstsssttpswwwupssswwwwxxxa###dsstswwrwwvv",
            "..................................#eeea.dppppsssttttsswwwwjvwvkwv...#pppptttttsptsvspsswwwwwwwwwxxxxp##tsssrwwrs",
            "...................................###..addddqstststsswwwwvwwvkvv...#ddddtsttsspssssqtwwwwwwwwwwwwwwxxx#sssqssa.",
            "..................................................dpppssssqusuqd...............dpsppttwwwwwwwwwwivwwwfvx........",
            "..................................................adddststqstspd...............addppsswwwwwwwwwwwkrwwvrx........",
            "......................................................ppssqssp....................pppdtssssswwwwwfrwwwqx........",
            "......................................................................................###ssssstwvfkwwup.........",
            ".........................................................................................pppppsssfqsspp.........",
        ]
    ]
    function wagTail(rows, direction) {
        const result = rows.slice();
        for (let y = 38; y <= 50; y++) {
            const row = rows[y];
            const tip = row.slice(0, 36);
            result[y] = (direction > 0 ? "." + tip.slice(0, 35) : tip.slice(1) + ".")
                + row.slice(36);
        }
        return result;
    }

    readonly property var sleepTailFrames: [
        root.sleepFrames[0],
        root.wagTail(root.sleepFrames[0], 1),
        root.sleepFrames[0],
        root.wagTail(root.sleepFrames[0], -1)
    ]

    readonly property var awakeTailFrames: [
        root.awakeFrames[0],
        root.wagTail(root.awakeFrames[0], 1),
        root.awakeFrames[0],
        root.wagTail(root.awakeFrames[0], -1)
    ]

    function closeAwakeEyes(rows) {
        const result = rows.slice();
        const eyes = [
            {
                x: 83, y: 20,
                background: ["j", "j", "j", "j", "v", "v", "v"],
                lid: ["..........", "..........", "..a....a..", "...aaaa...",
                      "..a....a..", "..........", ".........."]
            },
            {
                x: 98, y: 22,
                background: ["j", "j", "j", "v", "v", "v", "w", "w"],
                lid: [".........", ".........", "..a...a..", "...aaa...",
                      "..a...a..", ".........", ".........", "........."]
            }
        ];
        for (const eye of eyes) {
            for (let dy = 0; dy < eye.background.length; dy++) {
                const row = result[eye.y + dy].split("");
                for (let dx = 0; dx < eye.lid[dy].length; dx++) {
                    row[eye.x + dx] = eye.lid[dy][dx] === "."
                        ? eye.background[dy]
                        : eye.lid[dy][dx];
                }
                result[eye.y + dy] = row.join("");
            }
        }
        return result;
    }

    readonly property var blinkFrames: [
        root.closeAwakeEyes(root.awakeFrames[0])
    ]

    readonly property var shownFrames: root.blinking
        && root.mood !== "sleep"
        ? root.blinkFrames
        : (root.mood === "sleep" ? root.sleepTailFrames : root.awakeTailFrames)

    Timer {
        id: blinkTimer

        running: Theme.motion && root.mood !== "sleep"
        repeat: true
        interval: 1800

        onTriggered: {
            root.blinking = true;
            blinkOff.restart();
            interval = 2400 + Math.floor(Math.random() * 2400);
        }
    }

    Timer {
        id: blinkOff

        interval: 160
        onTriggered: root.blinking = false
    }

    frames: root.shownFrames
    palette: root.catPalette
    animated: true
    fps: root.mood === "happy" ? 4 : (root.mood === "sleep" ? 1 : 2)
}
