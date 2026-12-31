// Four lines and square notes, as in a chant book. The notes already sung are in full ink; the present one is in the second ink. A click goes to that place.
// The melody is Ut queant laxis, the hymn that gave the notes their names. Steps are counted from the lowest line; each inner list is one syllable.
import QtQuick
Canvas {
    id: staff
    property var inks
    property color glow: "transparent"
    property bool clear: false
    property real done: 0            // 0 to 1
    property bool live: false        // there is something to follow
    signal sought(real to)
    readonly property var hymn: [[[-1], [0], [2], [0, 1], [0]], [[0], [0], [-1], [0], [1], [1]], [[1, 2, 3], [1], [0], [1, -1], [0]], [[2], [3], [4], [3, 2], [0], [0]], [[3, 4, 3], [1], [2], [3], [0]], [[4], [3], [4], [2], [3, 4], [4]], [[3, 2], [1, 0], [-1], [1], [0]]]
    readonly property real gap: height / 5          // between two lines
    readonly property var notes: {                  // [x, step] with x from 0 to 1, and null-step marks for the bars; as many phrases as there is room for
        const room = (width - gap * 2.2) / (gap * .98); let x = 0, out = [], n = 0;
        for (const phrase of hymn) {
            let y = x; const add = [];
            for (const s of phrase) { for (const step of s) { add.push([y, step]); y += 1; } y += .5; }
            if (n && y + .2 > room) break;
            out = out.concat(add); out.push([y - .1, null]); x = y + .9; n++;
        }
        const w = x - 1; return out.map(q => [q[0] / w, q[1]]);
    }
    readonly property var sung: notes.filter(q => q[1] !== null)
    readonly property int at: { if (!live) return -1; let i = 0; while (i + 1 < sung.length && sung[i + 1][0] <= done) i++; return i; }
    onAtChanged: requestPaint(); onNotesChanged: requestPaint(); onClearChanged: requestPaint()
    Connections { target: staff.inks; function onPChanged() { staff.requestPaint(); } }
    readonly property real x0: gap * 1.7
    function px(v) { return x0 + v * (width - x0 - gap * .9); }
    onPaint: {
        const c = getContext("2d"), g = gap, y = step => height * .8 - step * g / 2, d = g * .8; c.reset();
        if (clear) { c.fillStyle = glow; for (let i = 0; i < 4; i++) c.fillRect(0, y(i * 2) - 1.5, width, 3); }
        c.fillStyle = inks.rub; for (let i = 0; i < 4; i++) c.fillRect(0, Math.round(y(i * 2)), width, 1);
        c.fillStyle = inks.ink; const top = y(6);      // the C clef on the upper line
        c.fillRect(g * .3, top - g * .62, g * .24, g * 1.24); c.fillRect(g * .3, top - g * .78, g * .62, g * .5); c.fillRect(g * .3, top + g * .28, g * .62, g * .5);
        let i = -1;
        for (const [v, step] of notes) {
            const x = px(v);
            if (step === null) { c.fillStyle = inks.ink; c.fillRect(x + d * .3, y(6) - g * .3, 1, g * 1.2); continue; }
            i++; c.fillStyle = i === at ? inks.rub : i < at || !live ? inks.ink : Qt.alpha(inks.ink, .36);
            c.save(); c.translate(x + d / 2, y(step)); if (i === at) { c.rotate(Math.PI / 4); c.fillRect(-d * .46, -d * .46, d * .92, d * .92); }
            else { c.beginPath(); c.moveTo(-d / 2, -d * .46); c.lineTo(d / 2, -d * .38); c.lineTo(d / 2, d * .46); c.lineTo(-d / 2, d * .38); c.closePath(); c.fill(); } c.restore();
        }
    }
    Accessible.role: Accessible.ProgressBar; Accessible.name: "Position in the song"
    MouseArea { anchors.fill: parent; enabled: staff.live; cursorShape: Qt.PointingHandCursor; onClicked: m => staff.sought(Math.max(0, Math.min(1, (m.x - staff.x0) / (staff.width - staff.x0 - staff.gap * .9)))) }
}
