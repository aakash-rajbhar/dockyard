import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../components"

// Weather tile: current temperature and today's high/low from Open-Meteo
// (no API key). Data comes from the shared WeatherSource in main.qml.
// Any failure shows "--°" and waits for the next tick; nothing throws.
Tile {
    id: weather

    // WeatherSource from main.qml (null when not wired).
    property var weatherSource: null
    // default, details, forecast, status, hourly or sun (see WeatherFaces).
    property string style: "default"

    readonly property bool hasLocation: weatherSource ? weatherSource.hasLocation : false
    readonly property var current: weatherSource ? weatherSource.current : null
    readonly property real inner: crossSize - padding * 2

    implicitWidth: vertical ? 0 : (style !== "default" ? faces.implicitWidth
        : Math.min(Kirigami.Units.gridUnit * 9,
                   hasLocation ? content.implicitWidth : setLabel.implicitWidth) + padding * 2)
    implicitHeight: vertical ? (style !== "default" ? faces.implicitHeight
        : (hasLocation ? content.implicitHeight : setLabel.implicitHeight) + padding * 2) : 0

    function iconFor(code) {
        return weatherSource ? weatherSource.iconFor(code) : "";
    }

    GridLayout {
        id: content
        anchors.fill: parent
        anchors.margins: weather.padding
        columns: weather.vertical ? 1 : 2
        rows: weather.vertical ? 2 : 1
        columnSpacing: weather.vertical ? 0 : weather.padding
        rowSpacing: weather.vertical ? Math.max(2, weather.padding * 0.4) : 0
        visible: weather.hasLocation && weather.style === "default"

        Kirigami.Icon {
            Layout.preferredWidth: weather.inner * (weather.vertical ? 0.85 : 1)
            Layout.preferredHeight: Layout.preferredWidth
            Layout.alignment: weather.vertical ? Qt.AlignHCenter : Qt.AlignVCenter
            visible: weather.current !== null
            source: weather.current !== null ? weather.iconFor(weather.current.code) : ""
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: weather.vertical ? Text.AlignHCenter : Text.AlignLeft
                text: weather.current !== null ? weather.current.temp + "°" : "--°"
                font.pixelSize: Math.max(Kirigami.Theme.smallFont.pixelSize, weather.inner * (weather.vertical ? 0.36 : 0.5))
                font.weight: Font.Bold
                font.features: { "tnum": 1 }
                elide: Text.ElideRight
            }
            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: weather.vertical ? Text.AlignHCenter : Text.AlignLeft
                visible: weather.current !== null && weather.inner >= Kirigami.Units.gridUnit * 1.5
                text: weather.current !== null
                      ? (weather.vertical
                          ? weather.current.max + "°/" + weather.current.min + "°"
                          : "H " + weather.current.max + "° L " + weather.current.min + "°")
                      : ""
                font.pixelSize: Math.max(Kirigami.Theme.smallFont.pixelSize * 0.85, weather.inner * 0.2)
                font.features: { "tnum": 1 }
                opacity: 0.78
                elide: Text.ElideRight
            }
        }
    }

    PlasmaComponents.Label {
        id: setLabel
        anchors.fill: parent
        anchors.margins: weather.padding
        visible: !weather.hasLocation && weather.style === "default"
        text: weather.vertical ? i18n("Set") : "Set location"
        horizontalAlignment: weather.vertical ? Text.AlignHCenter : Text.AlignLeft
        font.pixelSize: Math.max(Kirigami.Theme.smallFont.pixelSize, weather.inner * 0.2)
        opacity: 0.78
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    WeatherFaces {
        id: faces
        anchors.fill: parent
        visible: weather.style !== "default"
        vertical: weather.vertical
        variant: weather.style
        weatherSource: weather.weatherSource
        padding: weather.padding
    }
}
