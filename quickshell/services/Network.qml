pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

// Thin wrapper over the NetworkManager backend. The bar only needs "is there
// a connected device"; the quick settings panel will use the full list later.
Singleton {
    id: root

    readonly property var devices: {
        const values = Networking.devices?.values;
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
    readonly property var connectedDevice: {
        for (const device of root.devices) {
            if (device && device.connected)
                return device;
        }
        return null;
    }
    readonly property bool online: root.connectedDevice !== null
    readonly property bool wifiEnabled: Networking.wifiEnabled

    readonly property var wifiDevice: {
        for (const device of root.devices) {
            if (device && device.type === DeviceType.Wifi)
                return device;
        }
        return null;
    }

    // Bumped by a slow timer so the networks binding re-reads signal strength
    // and connection state: the ObjectModel underneath does not notify QML
    // about every property change of its members.
    property int revision: 0

    readonly property var networks: {
        root.revision;
        const device = root.wifiDevice;
        if (!device)
            return [];
        const values = device.networks?.values;
        if (!values)
            return [];
        let list = [];
        if (Array.isArray(values)) {
            list = values;
        } else {
            const count = values.length ?? values.count ?? 0;
            for (let i = 0; i < count; i++)
                list.push(values[i]);
        }
        return list
            .filter(n => n && String(n.name ?? "") !== "")
            .map(n => ({
                network: n,
                name: String(n.name),
                strength: n.signalStrength ?? 0,
                secured: n.security !== WifiSecurityType.Open,
                known: n.known ?? false,
                connected: n.connected ?? false,
                changing: n.stateChanging ?? false
            }))
            .sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0)
                || b.strength - a.strength);
    }

    function setWifiEnabled(value: bool): void {
        Networking.wifiEnabled = value;
        root.revision += 1;
    }

    function connectNetwork(network, psk: string): void {
        if (!network)
            return;
        if (psk !== "")
            network.connectWithPsk(psk);
        else
            network.connect();
    }

    function disconnectNetwork(network): void {
        if (network)
            network.disconnect();
    }

    property bool listed: false

    function setScanning(value: bool): void {
        root.listed = value;
        const device = root.wifiDevice;
        if (device && device.scannerEnabled !== undefined)
            device.scannerEnabled = value;
        if (value)
            root.revision += 1;
    }

    // Only the network page reads `networks`. Re-reading them while it is
    // closed makes NetworkManager re-fetch every access point every 5 s.
    Timer {
        interval: 5000
        repeat: true
        running: root.wifiEnabled && root.listed
        onTriggered: root.revision += 1
    }

    IpcHandler {
        target: "network"

        function toggle(): void { root.setWifiEnabled(!root.wifiEnabled); }
        function enable(): void { root.setWifiEnabled(true); }
        function disable(): void { root.setWifiEnabled(false); }
        function status(): string { return root.online ? "online" : "offline"; }
    }
}
