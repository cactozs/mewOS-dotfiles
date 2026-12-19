import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import "../../components"
import "../../services"
import "../../theme"

PixelPopup {
    id: root

    open: Panels.launcherScreen === root.screenName
    panelWidth: 620
    panelHeight: 520
    panelNamespace: "quickshell:mew-launcher"
    anchorSide: "left"
    onCloseRequested: Panels.closeAll()

    readonly property var terminalCommand: {
        const raw = Quickshell.env("TERMINAL") || "foot";
        return raw.split(/\s+/).filter(part => part !== "").concat(["-e"]);
    }

    // Commands run through interactive fish so its aliases (ll, gs, ...) work,
    // and the window waits for a key after the command exits so the output of
    // one-shot commands (ls, free, lsblk) does not flash by.
    function shellScript(payload: string): string {
        return payload
            + "\nset -l launcher_rc $status"
            + "\necho"
            + "\nif test $launcher_rc -ne 0"
            + "\n    echo \"код выхода: $launcher_rc\""
            + "\nend"
            + "\nread -n 1 -P 'нажми enter, чтобы закрыть'";
    }

    property string query: ""
    property int currentIndex: 0

    // Frecency: launch count plus last-used time per app id, kept in
    // state/launcher.json. It lifts frequent apps over alphabetical ties
    // without outranking a real name match.
    property var frecency: ({})

    function frecencyKey(entry): string {
        return String(entry?.id ?? entry?.name ?? "");
    }

    function frecencyScore(entry): real {
        const stat = root.frecency[root.frecencyKey(entry)];
        if (!stat)
            return 0;
        const count = Number(stat.n ?? 0);
        const ageDays = Math.max(0, (Date.now() - Number(stat.t ?? 0)) / 86400000);
        const recency = ageDays < 1 ? 8 : ageDays < 7 ? 5 : ageDays < 30 ? 2 : 0;
        return Math.min(30, Math.log2(1 + count) * 6) + recency;
    }

    function recordLaunch(entry): void {
        const key = root.frecencyKey(entry);
        if (key === "")
            return;
        const next = Object.assign({}, root.frecency);
        const stat = next[key] ?? { n: 0, t: 0 };
        next[key] = { n: Number(stat.n ?? 0) + 1, t: Date.now() };
        root.frecency = next;
        frecencyStore.setText(JSON.stringify(next, null, 2));
    }

    function formatNumber(value: real): string {
        if (!Number.isFinite(value))
            return "?";
        const rounded = Math.round(value * 1e9) / 1e9;
        if (Number.isInteger(rounded))
            return String(rounded);
        return String(Number(rounded.toFixed(6)));
    }

    // What counts as a calculator query without `=`: digits, operators,
    // parentheses, at least one operator. So `2+2` just works, while `7zip`
    // stays an app search.
    function looksLikeMath(text: string): bool {
        if (text === "" || !/[0-9]/.test(text) || !/[+\-*/%^(]/.test(text))
            return false;
        return /^[0-9\s+\-*/%^().,]+$/.test(text);
    }

    // Tiny recursive-descent parser: numbers, + - * / %, ^ / **,
    // parentheses and unary minus; a comma works as a decimal point. No eval,
    // so the launcher never runs text typed into it.
    function evaluate(input: string): var {
        let i = 0;
        const source = input.replace(/,/g, ".");

        function skip() {
            while (i < source.length && " \t".indexOf(source.charAt(i)) !== -1)
                i++;
        }

        function peek() {
            skip();
            return i < source.length ? source.charAt(i) : "";
        }

        function number() {
            skip();
            const start = i;
            while (i < source.length && "0123456789.".indexOf(source.charAt(i)) !== -1)
                i++;
            if (start === i)
                throw new Error("число");
            const value = parseFloat(source.slice(start, i));
            if (!Number.isFinite(value))
                throw new Error("число");
            return value;
        }

        function primary() {
            const c = peek();
            if (c === "(") {
                i++;
                const value = expr();
                if (peek() !== ")")
                    throw new Error("скобка");
                i++;
                return value;
            }
            if (c === "-") {
                i++;
                return -primary();
            }
            if (c === "+") {
                i++;
                return primary();
            }
            return number();
        }

        function power() {
            const base = primary();
            if (peek() === "^") {
                i++;
                return Math.pow(base, power());
            }
            return base;
        }

        function term() {
            let value = power();
            for (;;) {
                skip();
                if (source.charAt(i) === "*" && source.charAt(i + 1) === "*") {
                    i += 2;
                    value = Math.pow(value, power());
                    continue;
                }
                const c = peek();
                if (c === "*") {
                    i++;
                    value *= power();
                } else if (c === "/") {
                    i++;
                    const d = power();
                    if (d === 0)
                        throw new Error("деление");
                    value /= d;
                } else if (c === "%") {
                    i++;
                    const d = power();
                    if (d === 0)
                        throw new Error("деление");
                    value %= d;
                } else {
                    break;
                }
            }
            return value;
        }

        function expr() {
            let value = term();
            for (;;) {
                const c = peek();
                if (c === "+") {
                    i++;
                    value += term();
                } else if (c === "-") {
                    i++;
                    value -= term();
                } else {
                    break;
                }
            }
            return value;
        }

        const value = expr();
        skip();
        if (i < source.length || !Number.isFinite(value))
            throw new Error("хвост");
        return value;
    }

    function urlFrom(text: string): string {
        if (text === "" || /\s/.test(text))
            return "";
        if (/^https?:\/\//i.test(text))
            return text;
        if (/^www\.[\w-]+(\.[\w-]+)+(:\d+)?(\/\S*)?$/i.test(text))
            return "https://" + text;
        if (/^[\w-]+(\.[\w-]+)*\.[a-z]{2,}(:\d+)?(\/\S*)?$/i.test(text))
            return "https://" + text;
        return "";
    }

    FileView {
        id: frecencyStore

        path: Qt.resolvedUrl("../../state/launcher.json")
        preload: true
        printErrors: false

        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (data && typeof data === "object" && !Array.isArray(data))
                    root.frecency = data;
            } catch (e) {
                console.warn("mew.aqua: launcher frequency parse failed:", e);
            }
        }
    }

    readonly property var allEntries: {
        const values = DesktopEntries.applications?.values ?? [];
        const out = [];
        const count = values.length ?? 0;
        for (let i = 0; i < count; i++) {
            const entry = values[i];
            if (entry && !entry.noDisplay)
                out.push(entry);
        }
        return out;
    }

    function appResult(entry, score: real): var {
        return {
            kind: "app",
            name: entry.name ?? "",
            subtitle: entry.genericName || entry.comment || "",
            appId: entry.id ?? "",
            icon: entry.icon ?? "",
            payload: "",
            entry: entry,
            score: score
        };
    }

    function calcResult(name: string, subtitle: string, payload: string): var {
        return {
            kind: "calc",
            name: name,
            subtitle: subtitle,
            appId: "",
            icon: "",
            payload: payload,
            entry: null,
            score: 1000
        };
    }

    // `= formula` or a bare `2+2` counts, `> command` runs in a terminal, a
    // bare host or https link opens in the browser; everything else is the
    // app search.
    readonly property var results: {
        const trimmed = root.query.trim();
        const q = trimmed.toLowerCase();

        const explicitMath = trimmed.startsWith("=");
        const bareMath = !explicitMath && root.looksLikeMath(trimmed);

        if (explicitMath || bareMath) {
            const body = explicitMath ? trimmed.slice(1).trim() : trimmed;
            if (body === "")
                return [];
            try {
                const text = root.formatNumber(root.evaluate(body));
                return [root.calcResult("= " + text, "enter — скопировать", text)];
            } catch (e) {
                if (explicitMath)
                    return [root.calcResult("= " + body, "не считается", "")];
            }
        }

        if (trimmed.startsWith(">")) {
            const cmd = trimmed.slice(1).trim();
            if (cmd === "")
                return [];
            return [{
                kind: "cmd",
                name: cmd,
                subtitle: "выполнить в терминале",
                appId: "",
                icon: "",
                payload: cmd,
                entry: null,
                score: 1000
            }];
        }

        const synthetic = [];
        const url = root.urlFrom(trimmed);
        if (url !== "") {
            synthetic.push({
                kind: "url",
                name: url,
                subtitle: "открыть в браузере",
                appId: "",
                icon: "",
                payload: url,
                entry: null,
                score: 1000
            });
        }

        const apps = [];
        if (q === "") {
            for (const entry of root.allEntries)
                apps.push(root.appResult(entry, root.frecencyScore(entry)));
        } else {
            for (const entry of root.allEntries) {
                const score = root.scoreEntry(entry, q);
                if (score > 0)
                    apps.push(root.appResult(entry, score + root.frecencyScore(entry)));
            }
        }
        apps.sort((a, b) => b.score - a.score || a.name.localeCompare(b.name));
        return synthetic.concat(apps);
    }

    function matchQuality(text: string, q: string): int {
        if (q === "")
            return 1;
        if (text === q)
            return 100;
        if (text.startsWith(q))
            return 80;
        const at = text.indexOf(q);
        if (at > 0) {
            const prev = text.charAt(at - 1);
            if (" -_.,:;()[]/".indexOf(prev) !== -1)
                return 60;
            return 40;
        }
        let pos = 0;
        let gaps = 0;
        for (let i = 0; i < q.length; i++) {
            const found = text.indexOf(q.charAt(i), pos);
            if (found === -1)
                return 0;
            gaps += found - pos;
            pos = found + 1;
        }
        return Math.max(1, 20 - gaps);
    }

    function fieldScore(text, q: string, weight: int, minQuality: int): int {
        const quality = root.matchQuality(String(text ?? "").toLowerCase(), q);
        return quality >= minQuality ? quality * weight : 0;
    }

    function scoreEntry(entry, q: string): int {
        let score = root.fieldScore(entry.name, q, 3, 1);
        score = Math.max(score, root.fieldScore(entry.genericName, q, 2, 20));
        score = Math.max(score, root.fieldScore(entry.id, q, 1, 40));
        score = Math.max(score, root.fieldScore(entry.comment, q, 1, 40));
        const keywords = entry.keywords ?? [];
        const count = keywords.length ?? 0;
        for (let i = 0; i < count; i++)
            score = Math.max(score, root.fieldScore(keywords[i], q, 2, 20));
        if (score > 0)
            score += Math.max(0, 20 - String(entry.name ?? "").length);
        return score;
    }

    function moveFocus(delta: int): void {
        if (root.results.length === 0)
            return;
        root.currentIndex = Math.max(0, Math.min(root.results.length - 1,
            root.currentIndex + delta));
        list.positionViewAtIndex(root.currentIndex, ListView.Contain);
    }

    function activate(index: int): void {
        const result = root.results[index];
        if (!result)
            return;
        if (result.kind === "calc") {
            if (result.payload === "")
                return;
            Quickshell.execDetached(["wl-copy", String(result.payload)]);
            Osd.show("copy", -1, "= " + result.payload);
            Panels.closeAll();
            return;
        }
        if (result.kind === "cmd") {
            Panels.closeAll();
            Quickshell.execDetached({
                command: root.terminalCommand.concat(["fish", "-ic", root.shellScript(result.payload)])
            });
            return;
        }
        if (result.kind === "url") {
            Panels.closeAll();
            Quickshell.execDetached(["xdg-open", result.payload]);
            return;
        }
        const entry = result.entry;
        if (!entry)
            return;
        root.recordLaunch(entry);
        Panels.closeAll();
        if (entry.runInTerminal) {
            Quickshell.execDetached({
                command: root.terminalCommand.concat(entry.command),
                workingDirectory: entry.workingDirectory
            });
        } else {
            entry.execute();
        }
    }

    onOpenChanged: {
        if (!root.open)
            return;
        root.query = "";
        root.currentIndex = 0;
        search.text = "";
        focusTimer.restart();
    }

    onResultsChanged: {
        if (root.currentIndex >= root.results.length)
            root.currentIndex = Math.max(0, root.results.length - 1);
    }

    Timer {
        id: focusTimer
        interval: 40
        onTriggered: search.forceFocus()
    }

    PanelTitle {
        id: header

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        title: "запуск"
        icon: "tank"
        meta: root.results.length + "/" + root.allEntries.length
    }

    PixelInput {
        id: search

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: Theme.s3
        placeholder: "найти приложение · = 2+2 · > команда"

        onTextChanged: {
            root.query = text;
            root.currentIndex = 0;
        }

        onAccepted: root.activate(root.currentIndex)
        onUpPressed: root.moveFocus(-1)
        onDownPressed: root.moveFocus(1)
        onEscapePressed: Panels.closeAll()
    }

    Item {
        id: listBox

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: search.bottom
        anchors.topMargin: Theme.s2
        anchors.bottom: footer.top
        anchors.bottomMargin: Theme.s2

        ListView {
            id: list

            anchors.fill: parent
            clip: true
            currentIndex: root.currentIndex
            // Selection is moved by hover/keys only; without this, ListView
            // scrolls back to the current row while the scrollbar is dragged.
            highlightFollowsCurrentItem: false
            model: root.results
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: row

                required property var modelData
                required property int index

                readonly property bool selected: index === root.currentIndex
                property bool hovered: false

                width: list.width
                height: Theme.listRow

                Rectangle {
                    anchors.fill: parent
                    color: row.selected || row.hovered ? Theme.raised : "transparent"

                    Behavior on color {
                        enabled: Theme.motion
                        ColorAnimation { duration: Theme.animFast }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: Theme.border
                    color: Theme.accent
                    visible: row.selected
                }

                Item {
                    id: iconBox

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20

                    AppIcon {
                        id: appIcon

                        anchors.centerIn: parent
                        visible: row.modelData.kind === "app"
                        size: 20
                        source: (row.modelData.icon ?? "") !== ""
                            ? Quickshell.iconPath(row.modelData.icon, true)
                            : ""
                    }

                    PixelIcon {
                        anchors.centerIn: parent
                        visible: row.modelData.kind !== "app"
                            || ((row.modelData.icon ?? "") === "" && !appIcon.hasIcon)
                        name: row.modelData.kind === "calc" ? "equals"
                            : row.modelData.kind === "cmd" ? "terminal"
                            : row.modelData.kind === "url" ? "web" : "fish"
                        color: Theme.accent
                        accent: Theme.dot
                        pixelSize: 2
                    }
                }

                Column {
                    anchors.left: iconBox.right
                    anchors.leftMargin: Theme.s2
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.s2
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    PixelText {
                        width: parent.width
                        text: row.modelData.name ?? ""
                        pixelSize: Theme.body
                        bold: row.selected
                        color: Theme.text
                        elide: Text.ElideRight
                    }

                    PixelText {
                        width: parent.width
                        visible: (row.modelData.subtitle ?? "") !== ""
                        text: row.modelData.subtitle ?? ""
                        pixelSize: Theme.micro
                        color: Theme.muted
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: {
                        row.hovered = true;
                        if (!scrollbar.dragging)
                            root.currentIndex = row.index;
                    }
                    onExited: row.hovered = false
                    onClicked: root.activate(row.index)
                }
            }

            EmptyState {
                anchors.centerIn: parent
                visible: root.results.length === 0
                icon: "fish"
                title: root.query === "" ? "тут пусто" : "mew?"
                hint: root.query === "" ? "ни одного приложения" : "ничего не нашлось"
            }
        }

        Item {
            anchors.right: parent.right
            anchors.rightMargin: -Theme.s1
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Theme.border

            PixelScrollBar {
                id: scrollbar

                anchors.left: parent.left
                anchors.right: parent.right
                flickable: list
            }
        }
    }

    Item {
        id: footer

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 16

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            KeyCap { text: "enter" }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                text: "открыть"
                pixelSize: Theme.micro
                color: Theme.muted
            }

            Item { width: Theme.s2; height: 1 }

            KeyCap { text: "esc" }

            PixelText {
                anchors.verticalCenter: parent.verticalCenter
                text: "закрыть"
                pixelSize: Theme.micro
                color: Theme.muted
            }
        }
    }
}
