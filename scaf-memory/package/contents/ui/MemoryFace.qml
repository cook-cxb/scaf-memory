import QtQuick

Item {
    id: face

    property string heading: ""
    property bool animate: true
    property real used: 0
    property real total: 0
    property var history: []

    readonly property real fraction: total > 0 ? Math.min(used / total, 1) : 0
    readonly property string level: fraction >= 0.9 ? "red" : fraction >= 0.75 ? "amber" : "cyan"
    readonly property color glow: level === "red" ? "#ff7a70" : level === "amber" ? "#ffc25c" : "#86eefa"

    function gib(bytes) { return (bytes / 1073741824).toFixed(1) }

    component Label: Text {
        color: face.glow
        font.family: "sans-serif"
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
    }

    Item {
        id: stage
        width: 1172
        height: 622
        anchors.centerIn: parent
        scale: Math.min(face.width / width, face.height / height)

        Image { anchors.fill: parent; source: "../images/frame.png"; mipmap: true }

        // positions below use the original artwork coordinates
        Item {
        x: -85; y: -66

        // nameplate
        Label { x: 712; y: 122; width: 246; height: 25; verticalAlignment: Text.AlignVCenter; text: face.heading; color: "#1d252a"; font.pixelSize: 18; fontSizeMode: Text.HorizontalFit }

        // brain window
        Image {
            id: brain
            x: 356 - width / 2; y: 390 - height / 2
            width: 232
            height: width * implicitHeight / Math.max(implicitWidth, 1)
            source: "../images/brain-" + face.level + ".png"
            mipmap: true

            // pulses faster as memory fills
            property real phase: 0
            opacity: face.animate ? 0.82 + 0.18 * Math.sin(phase) : 1
            scale: face.animate ? 1 + 0.025 * Math.sin(phase) : 1
            Timer {
                interval: 50; repeat: true
                running: face.animate && face.visible
                onTriggered: brain.phase = (brain.phase + 0.07 + 0.25 * face.fraction * face.fraction) % (2 * Math.PI)
            }
        }

        // top screen
        Row {
            x: 690; y: 168
            spacing: 10
            Label { id: big; text: face.gib(face.used); font.pixelSize: 98 }
            Label { anchors.baseline: big.baseline; text: "GiB"; font.pixelSize: 40 }
        }
        Label { x: 692; y: 280; text: "USED / " + face.gib(face.total) + " GiB"; font.pixelSize: 26 }
        Canvas {
            id: graph
            x: 692; y: 318; width: 210; height: 28
            onPaint: {
                const g = getContext("2d")
                g.reset()
                if (face.history.length < 2) return
                g.strokeStyle = face.glow
                g.lineWidth = 2.5
                g.beginPath()
                const step = width / 59, start = width - (face.history.length - 1) * step
                face.history.forEach((v, i) => {
                    const y = height - 2 - v * (height - 4)
                    i ? g.lineTo(start + i * step, y) : g.moveTo(start, y)
                })
                g.stroke()
            }
            Connections {
                target: face
                function onHistoryChanged() { graph.requestPaint() }
                function onGlowChanged() { graph.requestPaint() }
            }
        }

        // round gauge: centred in the window, inside the clamps
        Canvas {
            id: ring
            x: 1057 - width / 2; y: 509 - height / 2; width: 230; height: 230
            onPaint: {
                const g = getContext("2d")
                g.reset()
                const c = width / 2
                const n = 30, span = Math.PI * 1.5, first = Math.PI * 0.75
                const lit = Math.round(face.fraction * n)
                g.strokeStyle = face.glow
                g.lineWidth = 11
                for (let i = 0; i < n; i++) {
                    g.globalAlpha = i < lit ? 1 : 0.16
                    g.beginPath()
                    g.arc(c, c, 82, first + i * span / n, first + (i + 0.72) * span / n)
                    g.stroke()
                }
                // fine scale marks in the gaps between the four clamps
                g.lineWidth = 2
                g.globalAlpha = 0.55
                for (const mid of [0, 90, 180, 270])
                    for (let d = -20; d <= 20; d += 5) {
                        const t = (mid + d) * Math.PI / 180, r = d % 20 === 0 ? 106 : 102
                        g.beginPath()
                        g.moveTo(c + 97 * Math.cos(t), c + 97 * Math.sin(t))
                        g.lineTo(c + r * Math.cos(t), c + r * Math.sin(t))
                        g.stroke()
                    }
            }
            Connections {
                target: face
                function onFractionChanged() { ring.requestPaint() }
                function onGlowChanged() { ring.requestPaint() }
            }
        }
        Label { x: 997; y: 446; width: 120; text: "RAM"; font.pixelSize: 17; opacity: 0.7 }
        Row {
            x: 1057 - width / 2; y: 462
            Label { id: percent; text: Math.round(face.fraction * 100); font.pixelSize: 70 }
            Label { anchors.baseline: percent.baseline; text: "%"; font.pixelSize: 30 }
        }
        Label { x: 997; y: 541; width: 120; text: "MEMORY"; font.pixelSize: 17 }
        Label { x: 997; y: 571; width: 120; text: "FREE " + face.gib(Math.max(face.total - face.used, 0)); font.pixelSize: 15; opacity: 0.75 }
        }
    }
}
