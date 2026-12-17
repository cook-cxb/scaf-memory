import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property var history: []

    Sensors.Sensor { id: usedSensor; sensorId: "memory/physical/used"; updateRateLimit: 1000 }
    Sensors.Sensor { id: totalSensor; sensorId: "memory/physical/total" }

    Timer {
        interval: 2000; running: true; repeat: true
        onTriggered: {
            const t = Number(totalSensor.value) || 0
            if (t > 0)
                root.history = root.history.concat((Number(usedSensor.value) || 0) / t).slice(-60)
        }
    }

    fullRepresentation: MemoryFace {
        Layout.minimumWidth: 400
        Layout.minimumHeight: 225
        Layout.preferredWidth: 600
        Layout.preferredHeight: 338

        heading: Plasmoid.configuration.heading
        animate: Plasmoid.configuration.animate
        used: Number(usedSensor.value) || 0
        total: Number(totalSensor.value) || 0
        history: root.history
    }
}
