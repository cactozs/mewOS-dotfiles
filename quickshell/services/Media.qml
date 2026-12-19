pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick

// Now playing over MPRIS: one player picked out of all reported ones (the
// playing one wins), play/pause/next/previous, a 1s position tick for the
// quick settings progress bar and an OSD when the track changes.
Singleton {
    id: root

    readonly property var players: {
        const values = Mpris.players?.values;
        if (!values)
            return [];
        if (Array.isArray(values))
            return values;
        const out = [];
        const count = values.length ?? values.count ?? 0;
        for (let i = 0; i < count; i++)
            out.push(values[i]);
        return out;
    }

    readonly property var player: {
        for (const p of root.players) {
            if (p && p.isPlaying)
                return p;
        }
        for (const p of root.players) {
            if (p && p.canControl)
                return p;
        }
        return root.players.length > 0 ? root.players[0] : null;
    }

    readonly property bool hasPlayer: root.player !== null
    readonly property bool playing: root.player?.isPlaying ?? false
    readonly property bool canToggle: root.player?.canControl ?? false
    readonly property bool canNext: root.player?.canGoNext ?? false
    readonly property bool canPrevious: root.player?.canGoPrevious ?? false
    readonly property bool canSeek: root.player?.positionSupported ?? false
    readonly property string title: root.player?.trackTitle ?? ""
    readonly property string artist: root.player?.trackArtist ?? ""
    readonly property string album: root.player?.trackAlbum ?? ""
    readonly property string identity: root.player?.identity ?? ""
    readonly property real length: root.player?.length ?? 0
    // MprisPlayer.position is not reactive; the timer below ticks it once a
    // second while something is playing.
    property real position: 0
    readonly property real progress: root.length > 0
        ? Math.max(0, Math.min(1, root.position / root.length)) : 0

    readonly property string subtitle: root.artist !== ""
        ? root.artist
        : (root.album !== "" ? root.album : root.identity)

    readonly property bool hasTrack: root.hasPlayer
        && (root.title !== "" || root.subtitle !== "")

    // What the OSD remembers: one announcement per new track, not per poll.
    property string lastKey: ""
    property bool primed: false

    function togglePlaying(): void {
        const p = root.player;
        if (!p || !p.canControl)
            return;
        if (p.canTogglePlaying)
            p.togglePlaying();
        else
            p.isPlaying = !p.isPlaying;
    }

    function next(): void {
        if (root.canNext)
            root.player.next();
    }

    function previous(): void {
        if (root.canPrevious)
            root.player.previous();
    }

    function seek(seconds: real): void {
        const p = root.player;
        if (!p || !root.canSeek || root.length <= 0)
            return;
        const target = Math.max(0, Math.min(root.length, seconds));
        p.position = target;
        root.position = target;
    }

    function clock(seconds: real): string {
        if (!Number.isFinite(seconds) || seconds < 0)
            seconds = 0;
        const total = Math.floor(seconds);
        const m = Math.floor(total / 60);
        const s = total % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    function announce(): void {
        if (!root.primed || !root.player || !root.playing || root.title === "")
            return;
        const key = root.identity + "|" + root.title + "|" + root.artist;
        if (key === root.lastKey)
            return;
        root.lastKey = key;
        Osd.show("media", -1, root.title, "");
    }

    // The first read after a shell start must not pop an OSD for the song
    // that was already playing.
    Timer {
        id: prime
        interval: 1500
        running: true
        onTriggered: root.primed = true
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: root.position = root.player?.position ?? 0
    }

    onPlayerChanged: {
        root.position = root.player?.position ?? 0;
        root.announce();
    }
    onTitleChanged: root.announce()
    onArtistChanged: root.announce()
    onPlayingChanged: root.announce()

    IpcHandler {
        target: "media"

        function toggle(): void { root.togglePlaying(); }
        function next(): void { root.next(); }
        function previous(): void { root.previous(); }
        function status(): string {
            if (!root.hasTrack)
                return "stopped";
            return (root.playing ? "playing" : "paused") + ": " + root.subtitle
                + (root.subtitle !== "" && root.title !== "" ? " — " : "") + root.title;
        }
    }
}
