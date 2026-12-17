import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_heading: heading.text
    property alias cfg_animate: anim.checked

    Kirigami.FormLayout {
        QQC2.TextField { id: heading; Kirigami.FormData.label: "Nameplate:" }
        QQC2.CheckBox { id: anim; text: "Animate the brain" }
    }
}
