pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

// Weather from wttr.in: current conditions and a three-day outlook, cached in
// state/weather.json so the page opens fast and keeps the last reading when
// the network is down. City comes from Settings.weatherCity; an empty city
// lets wttr.in pick the place by IP.
Singleton {
    id: root

    readonly property string city: Settings.weatherCity
    readonly property bool hasData: root.current !== null
    readonly property string url: root.city.trim() === ""
        ? "https://wttr.in/?format=j1&lang=ru"
        : "https://wttr.in/" + encodeURIComponent(root.city.trim()) + "?format=j1&lang=ru"

    property bool loading: false
    property bool pending: false
    property string error: ""
    property string place: ""
    // { temp, feels, desc, humidity, wind, windDir, code }
    property var current: null
    // [{ date, min, max, desc, code }]
    property var days: []
    // Today's sky from wttr.in: { sunrise, sunset, moonrise, moonset, moonPhase }
    property var astronomy: null
    property real updatedAt: 0          // ms since epoch
    property string raw: ""
    property string requestCity: ""

    readonly property var weekdays: [
        "вс", "пн", "вт", "ср", "чт", "пт", "сб"
    ]

    // wttr.in translates most descriptions with lang=ru, but some codes come
    // back in English (smog, nearby showers). WW code -> Russian fallback.
    readonly property var descriptions: ({
        113: "ясно", 116: "переменная облачность", 119: "облачно", 122: "пасмурно",
        143: "туман", 152: "смог", 176: "местами дождь", 179: "местами снег",
        182: "местами мокрый снег", 185: "ледяная морось", 200: "гроза",
        227: "метель", 230: "вьюга", 248: "туман", 260: "туман",
        263: "морось", 266: "морось", 281: "ледяная морось", 284: "ледяная морось",
        293: "дождь", 296: "дождь", 299: "дождь", 302: "дождь",
        305: "дождь", 308: "дождь", 311: "ледяной дождь", 314: "ледяной дождь",
        317: "мокрый снег", 320: "мокрый снег", 323: "снег", 326: "снег",
        329: "снег", 332: "снег", 335: "снег", 338: "снег",
        350: "ледяная крупа", 353: "ливень", 356: "ливень", 359: "ливень",
        362: "мокрый снег", 365: "мокрый снег", 368: "снег", 371: "снег",
        386: "гроза", 389: "гроза", 392: "гроза со снегом", 395: "снегопад"
    })

    function refresh(): void {
        if (fetchProc.running) {
            root.pending = true;
            return;
        }
        root.error = "";
        root.raw = "";
        root.requestCity = root.city;
        root.loading = true;
        fetchProc.command = ["curl", "-fsS", "--max-time", "15",
            "-H", "Accept-Language: ru", root.url];
        fetchProc.running = true;
    }

    function describe(entry): string {
        if (!entry)
            return "";
        const ru = entry.lang_ru?.[0]?.value ?? "";
        if (ru !== "")
            return ru;
        const fallback = entry.weatherDesc?.[0]?.value ?? "";
        const mapped = root.descriptions[Number(entry.weatherCode ?? 0)];
        return mapped !== undefined ? mapped : fallback;
    }

    function parse(body: string): void {
        // A response for the old city must not be cached under the new one.
        if (root.requestCity !== root.city)
            return;

        let data = null;
        try {
            data = JSON.parse(body);
        } catch (e) {
            root.error = "не смог разобрать ответ wttr.in";
            return;
        }

        const cond = data?.current_condition?.[0] ?? null;
        if (!cond) {
            root.error = "wttr.in вернул пустоту";
            return;
        }

        const area = data?.nearest_area?.[0] ?? null;
        const place = area?.areaName?.[0]?.value ?? "";
        const nextCurrent = {
            temp: Math.round(Number(cond.temp_C ?? 0)),
            feels: Math.round(Number(cond.FeelsLikeC ?? 0)),
            desc: root.describe(cond),
            humidity: Math.round(Number(cond.humidity ?? 0)),
            wind: Math.round(Number(cond.windspeedKmph ?? 0)),
            windDir: cond.winddir16Point ?? "",
            code: Number(cond.weatherCode ?? 0)
        };

        const list = Array.isArray(data?.weather) ? data.weather : [];
        const nextDays = list.slice(0, 3).map(d => {
            const hourly = Array.isArray(d.hourly) ? d.hourly : [];
            const noon = hourly.find(h => String(h.time) === "1200")
                ?? hourly[Math.floor(hourly.length / 2)] ?? null;
            return {
                date: d.date ?? "",
                min: Math.round(Number(d.mintempC ?? 0)),
                max: Math.round(Number(d.maxtempC ?? 0)),
                desc: root.describe(noon),
                code: Number(noon?.weatherCode ?? 0)
            };
        });

        const astro = data?.weather?.[0]?.astronomy?.[0] ?? null;
        const nextAstronomy = astro ? {
            sunrise: astro.sunrise ?? "",
            sunset: astro.sunset ?? "",
            moonrise: astro.moonrise ?? "",
            moonset: astro.moonset ?? "",
            moonPhase: astro.moon_phase ?? ""
        } : null;

        root.current = nextCurrent;
        root.days = nextDays;
        root.astronomy = nextAstronomy;
        root.place = place !== "" ? place : root.city;
        root.updatedAt = Date.now();
        root.error = "";

        store.setText(JSON.stringify({
            city: root.city,
            place: root.place,
            updatedAt: root.updatedAt,
            current: nextCurrent,
            days: nextDays,
            astronomy: nextAstronomy
        }, null, 2));
    }

    function dayLabel(date: string): string {
        if (date === "")
            return "";
        const pad = n => (n < 10 ? "0" : "") + n;
        const key = d => d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate());
        const today = new Date();
        if (date === key(today))
            return "сегодня";
        const tomorrow = new Date(today.getFullYear(), today.getMonth(), today.getDate() + 1);
        if (date === key(tomorrow))
            return "завтра";
        const d = new Date(date + "T12:00:00");
        if (isNaN(d.getTime()))
            return date;
        return root.weekdays[d.getDay()] + ", " + d.getDate() + "." + pad(d.getMonth() + 1);
    }

    function iconFor(code: int): string {
        if (code === 113)
            return "sun";
        const rain = [176, 200, 263, 266, 281, 284, 293, 296, 299, 302, 305, 308, 353,
            356, 359, 386, 389];
        const snow = [179, 182, 185, 227, 230, 317, 320, 323, 326, 329, 332, 335, 338,
            362, 365, 368, 371, 392, 395];
        if (rain.includes(code))
            return "rain";
        if (snow.includes(code))
            return "snow";
        return "cloud";
    }

    Process {
        id: fetchProc

        stdout: StdioCollector {
            onStreamFinished: {
                root.raw = text;
                if (text.trim() !== "")
                    root.parse(text);
            }
        }

        onExited: exitCode => {
            root.loading = false;
            if (exitCode !== 0 && root.raw.trim() === "" && root.error === "")
                root.error = "wttr.in не ответил — проверь сеть";
            if (root.pending) {
                root.pending = false;
                root.refresh();
            }
        }
    }

    FileView {
        id: store

        path: Qt.resolvedUrl("../state/weather.json")
        preload: true
        printErrors: false

        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (data && data.city === root.city && data.current) {
                    root.current = data.current;
                    root.days = Array.isArray(data.days) ? data.days : [];
                    root.astronomy = data.astronomy ?? null;
                    root.place = data.place ?? "";
                    root.updatedAt = Number(data.updatedAt) || 0;
                }
            } catch (e) {
                console.warn("mew.aqua: weather cache parse failed:", e);
            }
            if (root.updatedAt === 0 || Date.now() - root.updatedAt > 1800000
                    || root.astronomy === null)
                root.refresh();
        }

        onLoadFailed: root.refresh()
    }

    Timer {
        interval: 1800000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Connections {
        target: Settings

        function onWeatherCityChanged(): void {
            root.current = null;
            root.days = [];
            root.astronomy = null;
            root.place = "";
            root.updatedAt = 0;
            root.refresh();
        }
    }
}
