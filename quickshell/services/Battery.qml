pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Services.UPower
import QtQuick

// Battery/line-power state for the bar fish.
Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool present: !!root.device && root.device.isPresent
        && root.device.type === UPowerDeviceType.Battery
    readonly property real percent: root.device?.percentage ?? 0
    readonly property bool charging: root.device?.state === UPowerDeviceState.Charging
        || root.device?.state === UPowerDeviceState.PendingCharge
    readonly property bool full: root.device?.state === UPowerDeviceState.FullyCharged
    // Mains present. Time to empty only exists on battery: UPower reports 0
    // while charging and on a full battery sitting on the adapter.
    readonly property bool plugged: !UPower.onBattery

    // UPower reports seconds; 0 means "still estimating" (or the wrong
    // direction: timeToEmpty is 0 while charging). When UPower has no answer
    // yet, estimate from the current rate so the bar is not blank for the
    // first minute after unplugging.
    readonly property real seconds: {
        const dev = root.device;
        if (!root.present || !dev)
            return 0;
        const rate = dev.changeRate ?? 0;
        const energy = dev.energy ?? 0;
        if (root.charging) {
            const full = dev.timeToFull ?? 0;
            if (full > 0)
                return full;
            const cap = dev.energyCapacity ?? 0;
            if (rate > 0.05 && cap > energy && energy > 0)
                return (cap - energy) / rate * 3600;
            return 0;
        }
        if (root.full)
            return 0;
        const empty = dev.timeToEmpty ?? 0;
        if (empty > 0)
            return empty;
        if (rate < -0.05 && energy > 0)
            return energy / -rate * 3600;
        return 0;
    }

    function format(seconds: real, short: bool): string {
        if (!root.present || root.full || !Number.isFinite(seconds) || seconds <= 0)
            return "";
        const total = Math.max(1, Math.round(seconds / 60));
        const h = Math.floor(total / 60);
        const m = total % 60;
        if (short)
            return h > 0 ? h + ":" + (m < 10 ? "0" : "") + m : m + " мин";
        return h > 0 ? h + " ч " + m + " мин" : m + " мин";
    }

    readonly property string timeShort: root.format(root.seconds, true)
    readonly property string timeText: root.format(root.seconds, false)

    // Compact status for the bar and the quick settings footer: just the
    // countdown while there is one, and only the full-battery word otherwise.
    readonly property string statusShort: {
        if (!root.present)
            return "";
        return root.timeShort;
    }

    // One line for the power page: what the battery is doing about time.
    readonly property string timeState: {
        if (!root.present)
            return "";
        if (root.charging)
            return root.timeText !== "" ? "до полной " + root.timeText : "—";
        if (root.full)
            return "—";
        return root.timeText !== "" ? "осталось " + root.timeText : "—";
    }
}
