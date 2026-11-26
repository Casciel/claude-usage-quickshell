// ClaudeUsage.qml — data service (singleton).
//
// Runs claude-usage.py every `interval` ms and exposes the result.
// Use it from any component:  ClaudeUsage.sessionPct, ClaudeUsage.weeklyPct ...
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // How often to poll, in ms. 5 min is plenty; right-click on the widget
    // forces a refresh.
    property int interval: 300000
    // Thresholds for `level` ("ok" | "warn" | "crit").
    property int warnAt: 70
    property int critAt: 90

    property var data: ({ session: null, weekly: null, stale: true })

    readonly property bool available: sessionPct >= 0 || weeklyPct >= 0
    readonly property bool stale: data.stale === true
    readonly property string plan: data.plan || ""
    readonly property int sessionPct: data.session ? data.session.pct : -1
    readonly property int weeklyPct: data.weekly ? data.weekly.pct : -1
    readonly property string sessionResets: data.session ? data.session.resets : ""
    readonly property string weeklyResets: data.weekly ? data.weekly.resets : ""
    readonly property int worstPct: Math.max(sessionPct, weeklyPct)
    readonly property string level: worstPct >= critAt ? "crit" : worstPct >= warnAt ? "warn" : "ok"

    // "16:10" if it resets today, "Thu 04:00" otherwise (locale-aware).
    function resetLabel(iso) {
        if (!iso) return "?";
        const d = new Date(iso);
        const sameDay = d.toDateString() === new Date().toDateString();
        return Qt.formatDateTime(d, sameDay ? "HH:mm" : "ddd HH:mm");
    }

    function refresh() {
        if (!proc.running) proc.running = true;
    }

    Process {
        id: proc
        command: ["python3", Qt.resolvedUrl("claude-usage.py").toString().replace(/^file:\/\//, "")]
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.data = JSON.parse(text); } catch (e) {}
            }
        }
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
