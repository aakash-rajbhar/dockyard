import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "../components"
import "../components/accent"

// Volume slider tile (demo video 0:15, "Brightness"/"Speakers" style): icon and
// label with the percent on the right, a dark pill slider with a white knob below.
// Reads and sets the default PipeWire sink through wpctl.
Tile {
    id: tile

    property bool active: true
    property real percent: 0
    property bool muted: false
    property string device: ""

    readonly property real inner: crossSize - padding * 2
    readonly property string sink: "@DEFAULT_AUDIO_SINK@"

    implicitWidth: vertical ? 0 : Math.round(height * 3.6)
    implicitHeight: vertical ? Math.round(width * 2.8) : 0

    ShellRunner {
        id: shell
        onFinished: (cmd, out) => {
            if (cmd.indexOf("inspect") >= 0) {
                const n = out.match(/"([^"]+)"/);
                tile.device = n ? n[1] : "";
                return;
            }
            if (cmd.indexOf("get-volume") < 0)
                return;
            const m = out.match(/Volume:\s*([0-9.]+)/);
            if (m === null)
                return;
            tile.muted = out.indexOf("[MUTED]") >= 0;
            if (!slider.pressed && !vSlider.pressed)
                tile.percent = Math.round(parseFloat(m[1]) * 100);
        }
    }

    Timer {
        interval: 3000
        repeat: true
        triggeredOnStart: true
        running: tile.active && tile.visible
        onTriggered: {
            shell.run("wpctl get-volume " + tile.sink);
            shell.run("wpctl inspect " + tile.sink + " 2>/dev/null | grep -m1 node.nick");
        }
    }

    // Send at most one wpctl call per 80 ms while dragging.
    Timer {
        id: apply
        interval: 80
        onTriggered: shell.run("wpctl set-volume " + tile.sink + " " + Math.round((tile.vertical ? vSlider.value : slider.value)) + "%")
    }

    ColumnLayout {
        visible: !tile.vertical
        anchors.fill: parent
        anchors.margins: tile.padding
        anchors.leftMargin: tile.padding * 1.3
        anchors.rightMargin: tile.padding * 1.3
        spacing: tile.inner * 0.08

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                Layout.preferredWidth: tile.inner * 0.3
                Layout.preferredHeight: tile.inner * 0.3
                source: tile.muted || tile.percent === 0 ? "audio-volume-muted-symbolic"
                      : tile.percent < 50 ? "audio-volume-low-symbolic" : "audio-volume-high-symbolic"
                isMask: true
                color: Kirigami.Theme.textColor
            }
            PlasmaComponents.Label {
                text: tile.device !== "" ? tile.device : i18n("Speakers")
                font.pixelSize: Math.max(8, tile.inner * 0.28)
                font.weight: Font.DemiBold
            }
            Item {
                Layout.fillWidth: true
            }
            PlasmaComponents.Label {
                text: tile.muted ? i18n("Muted") : Math.round(slider.value) + "%"
                font.pixelSize: Math.max(7, tile.inner * 0.22)
                font.features: { "tnum": 1 }
                opacity: 0.78
            }
        }

        QQC2.Slider {
            id: slider
            Layout.fillWidth: true
            Layout.preferredHeight: tile.inner * 0.34
            from: 0
            to: 100
            stepSize: 1
            value: tile.percent
            onMoved: {
                tile.percent = value;
                tile.muted = false;
                apply.restart();
            }

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: slider.availableHeight
                radius: height / 2
                color: Qt.alpha(Kirigami.Theme.textColor, 0.15)

                // Clipped at the knob's centre, so the fill's rounded end never shows past the knob.
                Item {
                    width: slider.handle.x - slider.leftPadding + slider.handle.width / 2
                    height: parent.height
                    clip: true
                    Rectangle {
                        width: parent.width + parent.height
                        height: parent.height
                        radius: height / 2
                        color: DockAccent.color
                        opacity: tile.muted ? 0.4 : 1
                    }
                }
            }
            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableHeight + 2
                height: width
                radius: width / 2
                color: "white"
                border.width: 1
                border.color: Qt.alpha("black", 0.15)
            }
        }
    }

    ColumnLayout {
        visible: tile.vertical
        anchors.fill: parent
        anchors.margins: tile.padding
        spacing: Math.max(4, tile.inner * 0.12)

        Kirigami.Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: tile.inner * 0.42
            Layout.preferredHeight: Layout.preferredWidth
            source: tile.muted || tile.percent === 0 ? "audio-volume-muted-symbolic"
                  : tile.percent < 50 ? "audio-volume-low-symbolic" : "audio-volume-high-symbolic"
            isMask: true
            color: Kirigami.Theme.textColor
        }

        QQC2.Slider {
            id: vSlider
            Layout.alignment: Qt.AlignHCenter
            Layout.fillHeight: true
            Layout.preferredWidth: tile.inner * 0.36
            orientation: Qt.Vertical
            from: 0
            to: 100
            stepSize: 1
            value: tile.percent
            onMoved: {
                tile.percent = value;
                tile.muted = false;
                apply.restart();
            }

            background: Rectangle {
                x: vSlider.leftPadding + vSlider.availableWidth / 2 - width / 2
                y: vSlider.topPadding
                width: vSlider.availableWidth
                height: vSlider.availableHeight
                radius: width / 2
                color: Qt.alpha(Kirigami.Theme.textColor, 0.15)

                Item {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: parent.height - (vSlider.handle.y - vSlider.topPadding + vSlider.handle.height / 2)
                    clip: true
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: parent.height + parent.width
                        radius: width / 2
                        color: DockAccent.color
                        opacity: tile.muted ? 0.4 : 1
                    }
                }
            }
            handle: Rectangle {
                x: vSlider.leftPadding + vSlider.availableWidth / 2 - width / 2
                y: vSlider.topPadding + vSlider.visualPosition * (vSlider.availableHeight - height)
                width: vSlider.availableWidth + 2
                height: width
                radius: width / 2
                color: "white"
                border.width: 1
                border.color: Qt.alpha("black", 0.15)
            }
        }

        PlasmaComponents.Label {
            Layout.alignment: Qt.AlignHCenter
            text: tile.muted ? i18n("Off") : Math.round(vSlider.value) + "%"
            font.pixelSize: Math.max(7, tile.inner * 0.24)
            font.features: { "tnum": 1 }
            opacity: 0.78
        }
    }
}
