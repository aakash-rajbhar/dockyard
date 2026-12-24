import QtQuick
import org.kde.kirigami as Kirigami
import "../components"

// Start tile, far left. A click opens the Lumen launcher in the dock popup; main.qml
// connects the clicked() signal.
Tile {
    id: start

    readonly property real inner: crossSize - padding * 2

    implicitWidth: vertical ? 0 : height
    implicitHeight: vertical ? width : 0

    Kirigami.Icon {
        anchors.centerIn: parent
        width: start.inner * 0.72
        height: width
        source: Qt.resolvedUrl("../../icons/start.svg")
        fallback: "start-here-kde-plasma"
        isMask: true
        color: Kirigami.Theme.textColor
    }
}
