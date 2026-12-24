import QtQuick
import "../components"

// System stats tile. Concentric: CPU, RAM and disk as nested rings.
// Classic (statsConcentric off): CPU and RAM rings side by side.
Tile {
    id: stats

    property real cpu
    property real mem
    property real disk
    property bool concentric: true

    implicitWidth: vertical ? 0 : ((concentric ? rings.implicitWidth : row.implicitWidth) + padding * 2)
    implicitHeight: vertical ? ((concentric ? width : row.implicitHeight + padding * 2)) : 0

    ConcentricRing {
        id: rings
        visible: stats.concentric
        anchors.centerIn: parent
        height: stats.crossSize - stats.padding * 2
        width: height
        cpu: stats.cpu
        mem: stats.mem
        disk: stats.disk
    }

    Grid {
        id: row
        visible: !stats.concentric
        anchors.centerIn: parent
        columns: stats.vertical ? 1 : 2
        spacing: stats.padding

        RingGauge {
            height: stats.crossSize - stats.padding * 2
            width: height
            value: stats.cpu
            label: i18n("CPU")
        }
        RingGauge {
            height: stats.crossSize - stats.padding * 2
            width: height
            value: stats.mem
            label: i18n("RAM")
        }
    }
}
