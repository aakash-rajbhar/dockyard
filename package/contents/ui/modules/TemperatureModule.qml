import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../components"
import "../components/accent"

// Temperature tile (website "Temperature"): CPU temperature as a ring gauge, with
// CPU and memory load as thin bars beside it. The ring goes green, amber, red.
Tile {
    id: root

    property real temp // degrees C
    property real cpu  // percent
    property real mem  // percent

    readonly property real inner: crossSize - padding * 2
    readonly property color heat: temp >= 85 ? "#FF453A" : temp >= 70 ? "#FF9F0A" : "#30D158"

    implicitWidth: vertical ? 0 : Math.round(height * 2.7)
    implicitHeight: vertical ? (vContent.implicitHeight + padding * 2) : 0
    clip: true

    RowLayout {
        visible: !root.vertical
        anchors.fill: parent
        anchors.margins: root.padding
        anchors.rightMargin: root.padding * 1.4
        spacing: root.inner * 0.2

        RingGauge {
            Layout.preferredWidth: root.inner
            Layout.preferredHeight: root.inner
            Layout.alignment: Qt.AlignVCenter
            value: Math.min(100, root.temp)
            suffix: "°"
            label: "CPU"
            accent: root.heat
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            spacing: root.inner * 0.14

            Repeater {
                model: [
                    { name: "CPU", value: root.cpu },
                    { name: "RAM", value: root.mem }
                ]

                RowLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: root.inner * 0.1

                    PlasmaComponents.Label {
                        text: modelData.name
                        opacity: 0.78
                        font.pixelSize: Math.max(7, root.inner * 0.2)
                        font.weight: Font.DemiBold
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.max(3, root.inner * 0.07)
                        radius: height / 2
                        color: Qt.alpha(Kirigami.Theme.textColor, 0.15)

                        Rectangle {
                            width: parent.width * Math.min(100, modelData.value) / 100
                            height: parent.height
                            radius: height / 2
                            color: DockAccent.color
                        }
                    }
                    PlasmaComponents.Label {
                        text: Math.round(modelData.value) + "%"
                        font.pixelSize: Math.max(7, root.inner * 0.2)
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                }
            }
        }
    }

    ColumnLayout {
        id: vContent
        visible: root.vertical
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        spacing: Math.max(4, root.inner * 0.16)

        RingGauge {
            Layout.preferredWidth: Math.max(0, root.inner)
            Layout.preferredHeight: Math.max(0, root.inner)
            Layout.alignment: Qt.AlignHCenter
            value: Math.min(100, root.temp)
            suffix: "°"
            label: "CPU"
            accent: root.heat
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Math.max(2, root.inner * 0.08)

            Repeater {
                model: [
                    { name: "CPU", value: root.cpu },
                    { name: "RAM", value: root.mem }
                ]

                ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    spacing: 2

                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: Math.max(5, Math.round(root.inner * 0.18))
                        Layout.preferredHeight: Math.max(18, Math.round(root.inner * 0.78))
                        radius: width / 2
                        color: Qt.alpha(Kirigami.Theme.textColor, 0.15)

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: parent.height * Math.min(100, Math.max(0, modelData.value)) / 100
                            radius: width / 2
                            color: DockAccent.color
                        }
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData.name
                        opacity: 0.78
                        font.pixelSize: Math.max(6, Math.round(root.inner * 0.18))
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    PlasmaComponents.Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: Math.round(modelData.value) + "%"
                        font.pixelSize: Math.max(6, Math.round(root.inner * 0.18))
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                }
            }
        }
    }
}
