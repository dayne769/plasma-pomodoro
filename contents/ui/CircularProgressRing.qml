import QtQuick

Canvas {
    id: ringCanvas

    property real progress: 1.0
    property color accentColor: "#e05246"
    property color trackColor: Qt.rgba(1, 1, 1, 0.16)
    property real lineWidth: 8
    property real startAngleDeg: -90
    property bool clockwise: true

    readonly property real clampedProgress: Math.max(0.0, Math.min(1.0, progress))

    onClampedProgressChanged: requestPaint()
    onAccentColorChanged: requestPaint()
    onTrackColorChanged: requestPaint()
    onLineWidthChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        const w = width;
        const h = height;
        ctx.reset();
        if (w <= 0 || h <= 0) {
            return;
        }

        const cx = w / 2.0;
        const cy = h / 2.0;
        const strokeW = Math.max(1.5, Math.min(lineWidth, Math.min(w, h) / 4.0));
        const radius = Math.max(1.0, Math.min(w, h) / 2.0 - strokeW / 2.0 - 0.5);

        ctx.lineWidth = strokeW;
        ctx.lineCap = "round";

        // Background track
        ctx.beginPath();
        ctx.arc(cx, cy, radius, 0, Math.PI * 2, false);
        ctx.strokeStyle = trackColor;
        ctx.stroke();

        // Active progress arc
        if (clampedProgress > 0.001) {
            const startRad = (startAngleDeg * Math.PI) / 180.0;
            const sweepRad = clampedProgress * Math.PI * 2.0 * (clockwise ? 1 : -1);
            ctx.beginPath();
            ctx.arc(cx, cy, radius, startRad, startRad + sweepRad, !clockwise);
            ctx.strokeStyle = accentColor;
            ctx.stroke();
        }
    }
}
