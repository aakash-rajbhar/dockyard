import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../components"

// Date tiles (demo video 0:09). "long": weekday over the bold month and day.
// "number": red three-letter weekday over a big day number.
Tile {
    id: tile

    property date now
    property string kind: "long" // long | number

    readonly property bool isNumber: kind === "number"
    readonly property real inner: crossSize - padding * 2

    implicitWidth: vertical ? 0 : (isNumber ? height : Math.max(weekday.implicitWidth, day.implicitWidth) + padding * 3)
    implicitHeight: vertical ? (isNumber ? width : Math.max(width, content.implicitHeight + padding * 2)) : 0

    ColumnLayout {
        id: content
        anchors.centerIn: parent
        width: tile.vertical ? Math.max(0, tile.width - tile.padding * 2) : undefined
        spacing: 0

        PlasmaComponents.Label {
            id: weekday
            Layout.alignment: (tile.isNumber || tile.vertical) ? Qt.AlignHCenter : Qt.AlignLeft
            Layout.fillWidth: tile.vertical
            horizontalAlignment: (tile.isNumber || tile.vertical) ? Text.AlignHCenter : Text.AlignLeft
            elide: Text.ElideRight
            text: tile.isNumber
                ? Qt.locale().dayName(tile.now.getDay(), Locale.ShortFormat).toUpperCase()
                : (tile.vertical
                    ? Qt.locale().dayName(tile.now.getDay(), Locale.ShortFormat)
                    : Qt.locale().dayName(tile.now.getDay(), Locale.LongFormat))
            color: tile.isNumber ? "#FF3B30" : Kirigami.Theme.textColor
            opacity: tile.isNumber ? 1 : 0.78
            font.pixelSize: Math.max(8, tile.inner * (tile.isNumber ? 0.26 : 0.27))
            font.weight: tile.isNumber ? Font.DemiBold : Font.Normal
        }
        PlasmaComponents.Label {
            id: day
            Layout.alignment: (tile.isNumber || tile.vertical) ? Qt.AlignHCenter : Qt.AlignLeft
            Layout.fillWidth: tile.vertical
            horizontalAlignment: (tile.isNumber || tile.vertical) ? Text.AlignHCenter : Text.AlignLeft
            elide: Text.ElideRight
            text: tile.isNumber ? tile.now.getDate()
                : (tile.vertical ? Qt.formatDate(tile.now, "MMM d") : Qt.formatDate(tile.now, "MMMM d"))
            font.pixelSize: Math.max(10, tile.inner * (tile.isNumber ? 0.55 : (tile.vertical ? 0.34 : 0.4)))
            font.weight: Font.Bold
            font.features: { "tnum": 1 }
        }
    }
}
