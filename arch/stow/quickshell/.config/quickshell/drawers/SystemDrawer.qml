import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."
import "../components"

// Hollow System Monitor drawer (Board 11):
// Live CPU %, Memory (used/total GB), CPU Temperature, and Top 5 processes.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "system"
    alignment: "right"
    drawerWidth: 380
    drawerHeight: sysCol.implicitHeight + Theme.space4 * 2

    property int cpuPercent: 0
    property string memSummary: "0 / 0 GB"
    property real memRatio: 0.0
    property string tempText: "-- °C"
    property var topProcesses: []

    onOpenChanged: {
        if (open) statsProc.running = true;
    }

    Timer {
        interval: 2000
        running: root.open
        repeat: true
        onTriggered: statsProc.running = true
    }

    Process {
        id: statsProc
        command: [
            "python3", "-c",
            "import json, pathlib, subprocess, time\n" +
            "def cpu_sample():\n" +
            "  p = pathlib.Path('/proc/stat').read_text().splitlines()[0].split()[1:]\n" +
            "  v = [int(x) for x in p]\n" +
            "  return v[3] + v[4], sum(v)\n" +
            "i1, t1 = cpu_sample(); time.sleep(0.15); i2, t2 = cpu_sample()\n" +
            "cpu = round(100 * (1 - (i2 - i1) / max(1, t2 - t1)))\n" +
            "mi = {}\n" +
            "for line in pathlib.Path('/proc/meminfo').read_text().splitlines():\n" +
            "  k, v = line.split(':', 1); mi[k] = int(v.strip().split()[0])\n" +
            "tot = mi.get('MemTotal', 1) / 1048576\n" +
            "used = (mi.get('MemTotal', 0) - mi.get('MemAvailable', 0)) / 1048576\n" +
            "temp = '-- °C'\n" +
            "for f in sorted(pathlib.Path('/sys/class/thermal').glob('thermal_zone*/temp')):\n" +
            "  try:\n" +
            "    val = int(f.read_text().strip()) / 1000\n" +
            "    if 15 < val < 120: temp = f'{round(val)} °C'; break\n" +
            "  except Exception: pass\n" +
            "ps = subprocess.check_output(['ps', '-eo', 'comm=,%cpu=,rss=', '--sort=-%cpu'], text=True).splitlines()[:5]\n" +
            "procs = []\n" +
            "for line in ps:\n" +
            "  parts = line.rsplit(None, 2)\n" +
            "  if len(parts) == 3:\n" +
            "    mb = int(parts[2]) / 1024\n" +
            "    mem_s = f'{mb/1024:.1f} GB' if mb >= 1024 else f'{round(mb)} MB'\n" +
            "    procs.append({'name': parts[0], 'cpu': parts[1] + '%', 'mem': mem_s})\n" +
            "print(json.dumps({'cpu': cpu, 'memText': f'{used:.1f} / {tot:.0f} GB', 'memRatio': used / max(0.1, tot), 'temp': temp, 'procs': procs}))\n"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const d = JSON.parse(text.trim());
                    root.cpuPercent = d.cpu || 0;
                    root.memSummary = d.memText || "--";
                    root.memRatio = d.memRatio || 0;
                    root.tempText = d.temp || "-- °C";
                    root.topProcesses = d.procs || [];
                } catch (e) {}
            }
        }
    }

    ColumnLayout {
        id: sysCol
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.space3

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "System"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            Text {
                text: root.tempText
                font.family: Theme.fontMono
                font.pixelSize: 12
                color: Theme.accentAlt
            }
        }

        // CPU + RAM summary cards
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.space2

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 62
                radius: Theme.radiusMd
                color: Theme.bgAlt
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Processor"; font.family: Theme.fontSans; font.pixelSize: 11; color: Theme.fgMuted; Layout.fillWidth: true }
                        Text { text: root.cpuPercent + "%"; font.family: Theme.fontMono; font.pixelSize: 13; font.weight: Font.DemiBold; color: Theme.fg }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 4
                        radius: 2
                        color: Theme.surfaceHigh
                        Rectangle {
                            height: parent.height
                            width: parent.width * Math.min(1, root.cpuPercent / 100)
                            radius: 2
                            color: root.cpuPercent > 80 ? Theme.red : Theme.accent
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 62
                radius: Theme.radiusMd
                color: Theme.bgAlt
                border.width: 1
                border.color: Theme.border

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        Text { text: "Memory"; font.family: Theme.fontSans; font.pixelSize: 11; color: Theme.fgMuted; Layout.fillWidth: true }
                        Text { text: root.memSummary; font.family: Theme.fontMono; font.pixelSize: 12; font.weight: Font.DemiBold; color: Theme.fg }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 4
                        radius: 2
                        color: Theme.surfaceHigh
                        Rectangle {
                            height: parent.height
                            width: parent.width * Math.min(1, root.memRatio)
                            radius: 2
                            color: root.memRatio > 0.85 ? Theme.red : Theme.accentAlt
                        }
                    }
                }
            }
        }

        // Top processes header
        RowLayout {
            Layout.fillWidth: true
            Text { text: "Process"; font.family: Theme.fontSans; font.pixelSize: 11; color: Theme.fgSubtle; Layout.fillWidth: true }
            Text { text: "CPU"; Layout.preferredWidth: 50; horizontalAlignment: Text.AlignRight; font.family: Theme.fontMono; font.pixelSize: 11; color: Theme.fgSubtle }
            Text { text: "RAM"; Layout.preferredWidth: 64; horizontalAlignment: Text.AlignRight; font.family: Theme.fontMono; font.pixelSize: 11; color: Theme.fgSubtle }
        }

        Repeater {
            model: root.topProcesses
            delegate: RowLayout {
                required property var modelData
                Layout.fillWidth: true
                Text {
                    text: modelData.name
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    color: Theme.fg
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: modelData.cpu
                    Layout.preferredWidth: 50
                    horizontalAlignment: Text.AlignRight
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    color: Theme.accent
                }
                Text {
                    text: modelData.mem
                    Layout.preferredWidth: 64
                    horizontalAlignment: Text.AlignRight
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    color: Theme.fgMuted
                }
            }
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 32
            radius: Theme.radiusMd
            color: btopMouse.containsMouse ? Theme.surface : Theme.bgAlt
            border.width: 1
            border.color: Theme.border

            Text {
                anchors.centerIn: parent
                text: "Open btop…"
                font.family: Theme.fontSans
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Theme.fg
            }

            MouseArea {
                id: btopMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    ShellState.closeAll();
                    ShellState.runDetached("uwsm app -- ghostty -e btop >/dev/null 2>&1 &");
                }
            }
        }
    }
}
