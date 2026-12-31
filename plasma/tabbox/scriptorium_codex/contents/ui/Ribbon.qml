// A bookmark ribbon in the colour of the day. Black on the dark sheet is drawn with a thin edge, so it can be seen.
import QtQuick
Canvas {
    id: ribbon
    property var day: null          // anything from horae that carries color, hex and hexDark
    property var inks
    visible: !!day
    width: 7; height: 150
    Accessible.role: Accessible.Graphic; Accessible.name: day?.color ?? ""
    onDayChanged: requestPaint()
    Connections { target: ribbon.inks; function onDarkChanged() { ribbon.requestPaint(); } }
    onPaint: {
        const c = getContext("2d"), w = width, h = height; c.reset(); if (!day) return;
        c.beginPath(); c.moveTo(.5, 0); c.lineTo(.5, h - .5); c.lineTo(w / 2, h - w * .8); c.lineTo(w - .5, h - .5); c.lineTo(w - .5, 0);
        c.fillStyle = inks.dark ? day.hexDark : day.hex; c.fill();
        if (inks.dark && day.color === "black") { c.strokeStyle = inks.rule; c.lineWidth = 1; c.stroke(); }
    }
}
