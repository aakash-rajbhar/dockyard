import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../components"
import "../components/accent"

// Notes tile (demo video 0:12): a small yellow-topped note, the first line as
// the title, the rest as a two-line preview, and an edit icon on the right.
// The note itself is edited in the popup.
Tile {
    id: tile

    property string text
    // How many notes there are; the badge shows when there is more than one.
    property int count: 1

    readonly property real inner: crossSize - padding * 2
    readonly property var lines: text.split("\n").filter(l => l.trim() !== "")
    readonly property string title: lines.length > 0 ? lines[0] : i18n("Notes")
    readonly property string preview: lines.length > 1 ? lines.slice(1).join(" ") : i18n("Click to write")

    implicitWidth: vertical ? 0 : Math.round(height * 3.4)
    implicitHeight: vertical ? Math.round(width * 1.35) : 0

    GridLayout {
        anchors.fill: parent
        anchors.margins: tile.padding
        columns: tile.vertical ? 1 : 4
        columnSpacing: tile.vertical ? 0 : Kirigami.Units.smallSpacing * 1.5
        rowSpacing: tile.vertical ? Math.max(2, tile.padding * 0.5) : 0

        // Paper with a yellow header strip.
        Rectangle {
            Layout.preferredWidth: tile.inner * (tile.vertical ? 0.72 : 0.9)
            Layout.preferredHeight: Layout.preferredWidth
            Layout.alignment: tile.vertical ? Qt.AlignHCenter : Qt.AlignVCenter
            radius: width * 0.14
            color: Qt.alpha(Kirigami.Theme.textColor, 0.06)
            border.width: 1
            border.color: Qt.alpha(Kirigami.Theme.textColor, 0.1)
            clip: true

            Rectangle {
                width: parent.width
                height: parent.height * 0.26
                color: "#FFCC00"
            }

            Rectangle {
                visible: tile.vertical && tile.count > 1
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 2
                width: Math.max(height, vBadge.implicitWidth + 4)
                height: Math.max(10, parent.height * 0.36)
                radius: height / 2
                color: DockAccent.color

                PlasmaComponents.Label {
                    id: vBadge
                    anchors.centerIn: parent
                    text: tile.count
                    color: "white"
                    font.pixelSize: Math.max(6, parent.height * 0.65)
                    font.weight: Font.DemiBold
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: 0

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: tile.vertical ? Text.AlignHCenter : Text.AlignLeft
                text: tile.title
                elide: Text.ElideRight
                font.pixelSize: Math.max(7, tile.inner * (tile.vertical ? 0.22 : 0.3))
                font.weight: Font.DemiBold
            }
            PlasmaComponents.Label {
                visible: !tile.vertical
                Layout.fillWidth: true
                text: tile.preview
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                opacity: 0.78
                font.pixelSize: Math.max(7, tile.inner * 0.2)
            }
        }

        Rectangle {
            visible: !tile.vertical && tile.count > 1
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: Math.max(tile.inner * 0.34, badge.implicitWidth + tile.padding)
            implicitHeight: tile.inner * 0.34
            radius: height / 2
            color: Qt.alpha(DockAccent.color, 0.25)

            PlasmaComponents.Label {
                id: badge
                anchors.centerIn: parent
                text: tile.count
                color: DockAccent.color
                font.pixelSize: Math.max(7, tile.inner * 0.2)
                font.weight: Font.DemiBold
            }
        }

        Kirigami.Icon {
            visible: !tile.vertical
            Layout.preferredWidth: tile.inner * 0.3
            Layout.preferredHeight: tile.inner * 0.3
            Layout.alignment: Qt.AlignVCenter
            source: "document-edit-symbolic"
            isMask: true
            color: Kirigami.Theme.textColor
            opacity: 0.7
        }
    }
}
