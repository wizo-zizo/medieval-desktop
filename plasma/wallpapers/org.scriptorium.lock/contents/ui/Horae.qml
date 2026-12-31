// Runs a command of the theme and hands back its JSON. Nothing stays resident between calls.
import QtQuick
import org.kde.plasma.plasma5support as P5
P5.DataSource {
    engine: "executable"
    property string tool: "horae"
    property var waiting: ({})
    function ask(args, done) {
        const cmd = 'PATH="$HOME/.local/bin:$PATH" ' + tool + " json " + args;
        waiting[cmd] = done; connectSource(cmd);
    }
    onNewData: (cmd, data) => {
        disconnectSource(cmd);
        const done = waiting[cmd]; delete waiting[cmd];
        if (!done) return;
        try { done(JSON.parse(data.stdout), ""); } catch (e) { done(null, (data.stderr || tool + " is not installed").trim().split("\n").pop()); }
    }
}
