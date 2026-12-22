import QtQuick
import ".."

// Concave inverted fillet corner for the Hollow frame and sliding drawers.
// corner: "tl", "tr", "bl", "br" (position of the solid outer corner)
Canvas {
    id: root

    property string corner: "tl"
    property color fillColor: Theme.bgDim
    property int radius: Theme.radiusLg

    width: radius
    height: radius

    onFillColorChanged: requestPaint()
    onCornerChanged: requestPaint()
    onRadiusChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.fillStyle = fillColor;
        ctx.beginPath();

        const r = radius;
        if (corner === "tl") {
            ctx.moveTo(0, 0);
            ctx.lineTo(r, 0);
            ctx.arc(r, r, r, -Math.PI / 2, Math.PI, true);
            ctx.closePath();
        } else if (corner === "tr") {
            ctx.moveTo(r, 0);
            ctx.lineTo(r, r);
            ctx.arc(0, r, r, 0, -Math.PI / 2, true);
            ctx.closePath();
        } else if (corner === "bl") {
            ctx.moveTo(0, r);
            ctx.lineTo(0, 0);
            ctx.arc(r, 0, r, Math.PI, Math.PI / 2, true);
            ctx.closePath();
        } else if (corner === "br") {
            ctx.moveTo(r, r);
            ctx.lineTo(0, r);
            ctx.arc(0, 0, r, Math.PI / 2, 0, true);
            ctx.closePath();
        }
        ctx.fill();
    }
}
