pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io
import QtQuick

// BlueZ state for the bar icon, quick settings and the bluetooth page. Named
// BluetoothState so it does not collide with the Quickshell.Bluetooth module
// singleton that it wraps.
Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: root.adapter !== null && root.adapter !== undefined
    readonly property bool enabled: root.adapter?.enabled ?? false
    readonly property bool discovering: root.adapter?.discovering ?? false

    // Bumped by a slow timer so the device list re-reads names and states;
    // the ObjectModel underneath does not notify about every change.
    property int revision: 0

    // BlueZ puts the address in the alias when a device has not announced a
    // name, and scanning picks up a pile of such BLE beacons. They show up as
    // "10-1E-78-8A-B2-6F" and are useless in a list, so they are dropped.
    function cleanName(device): string {
        for (const raw of [device.deviceName, device.name]) {
            const text = String(raw ?? "").trim();
            if (text === "")
                continue;
            if (/^([0-9a-f]{2}[:-]){5}[0-9a-f]{2}$/i.test(text))
                continue;
            return text;
        }
        return "";
    }

    readonly property var devices: {
        root.revision;
        const values = root.adapter?.devices?.values;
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
        const scanning = root.discovering;
        return list
            .filter(d => d !== null && d !== undefined)
            .map(d => ({
                device: d,
                name: root.cleanName(d),
                connected: d.connected ?? false,
                paired: d.paired ?? false,
                battery: d.batteryAvailable ? Math.round((d.battery ?? 0) * 100) : -1,
                icon: String(d.icon ?? "")
            }))
            // Unnamed devices are noise; unpaired ones only matter while a
            // scan is running, otherwise the list keeps old passers-by.
            .filter(entry => entry.name !== "")
            .filter(entry => entry.paired || entry.connected || scanning)
            .sort((a, b) => (b.connected ? 1 : 0) - (a.connected ? 1 : 0)
                || a.name.localeCompare(b.name));
    }

    readonly property bool connected: root.devices.some(d => d.connected)

    function setEnabled(value: bool): void {
        if (!root.available || root.adapter.enabled === value)
            return;
        root.adapter.enabled = value;
        Osd.show("bluetooth", value ? 1 : 0, value ? "вкл" : "выкл");
    }

    function toggle(): void {
        root.setEnabled(!root.enabled);
    }

    function setDiscovering(value: bool): void {
        if (root.available)
            root.adapter.discovering = value;
    }

    function toggleDevice(entry): void {
        if (!entry || !entry.device)
            return;
        if (entry.connected)
            entry.device.disconnect();
        else if (entry.paired)
            entry.device.connect();
        else
            entry.device.pair();
    }

    Timer {
        interval: 3000
        repeat: true
        running: root.available
        onTriggered: root.revision += 1
    }

    IpcHandler {
        target: "bluetooth"

        function toggle(): void { root.toggle(); }
        function enable(): void { root.setEnabled(true); }
        function disable(): void { root.setEnabled(false); }
        function status(): string {
            if (!root.available)
                return "no adapter";
            if (!root.enabled)
                return "off";
            return root.connected ? "connected" : "on";
        }
    }
}
