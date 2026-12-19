import QtQuick
import Quickshell
import Quickshell.Io
import "../../../components"
import "../../../theme"

// Updates: the NixOS side of the machine. Local facts (generation, build date,
// locked nixpkgs) come from one shell call; "проверить" asks GitHub for the
// head of nixos-unstable and compares it with flake.lock; "обновить" opens a
// real terminal on `nix flake update && doas nixos-rebuild switch`.
Column {
    id: root

    width: parent ? parent.width : implicitWidth
    spacing: Theme.s3

    // Repo path comes from $HOME, so nothing here depends on the user name.
    // Point MEW_NIXOS_REPO at another directory if the flake lives elsewhere.
    readonly property string repo: {
        const custom = Quickshell.env("MEW_NIXOS_REPO");
        if (custom)
            return custom;
        const home = Quickshell.env("HOME") ?? "";
        return home + "/nixos-config";
    }
    readonly property string flakeRef: "path:" + repo + "#nixos"

    property var info: []
    property bool loading: false

    property bool checking: false
    property bool checked: false
    property string state: ""            // fresh | behind | error
    property string detail: ""

    readonly property string statusText: {
        if (root.checking)
            return "спрашиваю github…";
        if (!root.checked)
            return "не проверялось";
        if (root.state === "fresh")
            return "последний коммит";
        if (root.state === "behind")
            return root.detail;
        return "нет связи";
    }

    function load(): void {
        if (infoProc.running)
            return;
        root.loading = true;
        infoProc.running = true;
    }

    function check(): void {
        if (checkProc.running)
            return;
        root.checking = true;
        root.checked = false;
        root.state = "";
        root.detail = "";
        checkProc.running = true;
    }

    function update(): void {
        Quickshell.execDetached(["foot", "-e", "sh", "-lc",
            "cd " + root.repo + " && nix flake update && doas nixos-rebuild switch --flake "
            + root.flakeRef]);
    }

    Component.onCompleted: root.load()

    Process {
        id: infoProc

        command: ["sh", "-c",
            "repo=" + root.repo + "; "
            + "printf 'поколение\\t%s\\n' \"$(readlink /nix/var/nix/profiles/system"
            + " | sed -n 's/^system-\\([0-9]*\\)-link$/\\1/p')\"; "
            + "printf 'собрано\\t%s\\n' \"$(stat -c %y /nix/var/nix/profiles/system | cut -d. -f1)\"; "
            + "printf 'система\\t%s\\n' \"$(nixos-version 2>/dev/null | cut -d' ' -f1)\"; "
            + "printf 'nixpkgs\\t%s\\n' \"$(jq -r '.nodes.nixpkgs.locked.rev' \"$repo/flake.lock\""
            + " | cut -c1-7)\"; "
            + "printf 'flake.lock\\t%s\\n' \"$(date -d @$(stat -c %Y \"$repo/flake.lock\")"
            + " '+%d.%m.%Y %H:%M')\""]

        stdout: StdioCollector {
            onStreamFinished: {
                const rows = [];
                for (const line of text.split("\n")) {
                    if (line.trim() === "")
                        continue;
                    const parts = line.split("\t");
                    rows.push({
                        label: parts[0] ?? "",
                        value: (parts[1] ?? "").trim()
                    });
                }
                root.info = rows;
            }
        }

        onExited: root.loading = false
    }

    Process {
        id: checkProc

        command: ["sh", "-c",
            "repo=" + root.repo + "; "
            + "cur=$(jq -r '.nodes.nixpkgs.locked.rev' \"$repo/flake.lock\"); "
            + "body=$(curl -fsS --max-time 10 "
            + "https://api.github.com/repos/NixOS/nixpkgs/commits/nixos-unstable) || exit 0; "
            + "sha=$(printf '%s' \"$body\" | jq -r '.sha // empty'); "
            + "day=$(printf '%s' \"$body\" | jq -r '.commit.committer.date // empty' | cut -dT -f1); "
            + "[ -n \"$sha\" ] || exit 0; "
            + "printf '%s\\t%s\\t%s\\n' \"$cur\" \"$sha\" \"$day\""]

        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim();
                if (line === "") {
                    root.state = "error";
                    root.detail = "github не ответил — проверь сеть";
                    return;
                }
                const parts = line.split("\t");
                const cur = parts[0] ?? "";
                const next = parts[1] ?? "";
                const day = parts[2] ?? "";
                if (cur === next) {
                    root.state = "fresh";
                    root.detail = cur.slice(0, 7);
                } else {
                    root.state = "behind";
                    root.detail = cur.slice(0, 7) + " → " + next.slice(0, 7)
                        + (day !== "" ? " · " + day : "");
                }
            }
        }

        onExited: {
            root.checking = false;
            root.checked = true;
        }
    }

    SettingsCard {
        width: root.width
        title: "система"

        Column {
            width: parent.width

            Repeater {
                model: root.info

                delegate: InfoRow {
                    required property var modelData

                    width: parent.width
                    label: modelData.label
                    value: modelData.value !== "" ? modelData.value : "—"
                }
            }

            Row {
                x: Theme.s2
                height: Theme.listRow
                spacing: Theme.s1

                PixelButton {
                    width: 108
                    height: Theme.control
                    text: "проверить"
                    onClicked: root.check()
                }

                PixelButton {
                    width: 132
                    height: Theme.control
                    text: "обновить"
                    active: root.state === "behind"
                    onClicked: root.update()
                }
            }

            CardNote {
                width: parent.width
                visible: !root.loading && root.info.length === 0
                text: "не смог прочитать поколения — проверь /nix/var/nix/profiles/system"
            }

            CardNote {
                width: parent.width
                text: "«обновить» открывает foot и запускает nix flake update, а потом "
                    + "doas nixos-rebuild switch: пароль спрашивает doas, оболочка его не видит"
            }
        }
    }

    SettingsCard {
        width: root.width
        title: "nixpkgs"

        Column {
            width: parent.width

            InfoRow {
                width: parent.width
                label: "nixos-unstable"
                icon: "restart"
                value: root.statusText
            }

            CardNote {
                width: parent.width
                text: "«проверить» спрашивает github, какой коммит сейчас на nixos-unstable, "
                    + "и сравнивает его с flake.lock — локальные файлы не меняются"
            }

            CardNote {
                width: parent.width
                visible: root.checked && root.state === "fresh"
                text: "nixpkgs на последнем коммите — обновлять нечего"
            }

            CardNote {
                width: parent.width
                visible: root.checked && root.state === "behind"
                text: "upstream ушёл вперёд: «обновить» подтянет его и пересоберёт систему"
            }

            CardNote {
                width: parent.width
                visible: root.checked && root.state === "error"
                text: root.detail
            }
        }
    }
}
