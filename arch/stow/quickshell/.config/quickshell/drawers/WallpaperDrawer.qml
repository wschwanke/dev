import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import ".."
import "../components"

// Hollow Wallpaper Picker (Board 09, SUPER+W).
// Includes the dynamic themed Forest Ridges wallpaper plus any images in ~/Pictures/Wallpapers.
HollowDrawer {
    id: root

    open: ShellState.activeDrawer === "wallpaper"
    alignment: "center"
    drawerWidth: 720
    drawerHeight: 460
    marginTop: 48

    readonly property string generatedWallpaper: Quickshell.env("HOME") + "/.config/theme/generated/wallpaper.png"
    readonly property string wallpapersDir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
    property var wallpaperItems: []

    onOpenChanged: {
        if (open) scanProc.running = true;
    }

    Process {
        id: scanProc
        command: [
            "python3", "-c",
            "import json, pathlib, sys\n" +
            "gen = pathlib.Path(sys.argv[1])\n" +
            "wdir = pathlib.Path(sys.argv[2])\n" +
            "items = []\n" +
            "if gen.is_file():\n" +
            "  items.append({'name': 'Theme default (Forest ridges)', 'path': '', 'preview': str(gen)})\n" +
            "exts = {'.png', '.jpg', '.jpeg', '.webp'}\n" +
            "if wdir.is_dir():\n" +
            "  for f in sorted(wdir.iterdir()):\n" +
            "    if f.is_file() and f.suffix.lower() in exts:\n" +
            "      items.append({'name': f.stem, 'path': str(f), 'preview': str(f)})\n" +
            "print(json.dumps(items[:30]))\n",
            root.generatedWallpaper,
            root.wallpapersDir
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text.trim());
                    if (Array.isArray(parsed)) root.wallpaperItems = parsed;
                } catch (e) {}
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Theme.space3

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "Wallpapers"
                font.family: Theme.fontSans
                font.pixelSize: 18
                font.weight: Font.DemiBold
                color: Theme.fg
                Layout.fillWidth: true
            }
            Text {
                text: "~/Pictures/Wallpapers (" + root.wallpaperItems.length + ")"
                font.family: Theme.fontMono
                font.pixelSize: 11
                color: Theme.fgMuted
            }
            BarButton {
                visible: root.wallpaperItems.length > 1
                onClicked: {
                    const idx = Math.floor(Math.random() * root.wallpaperItems.length);
                    Theme.setWallpaper(root.wallpaperItems[idx].path);
                }
                Text { text: "󰒟 Shuffle"; font.family: Theme.fontMono; font.pixelSize: 11; color: Theme.accent }
            }
        }

        GridView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: Math.floor(width / 3)
            cellHeight: 148
            model: root.wallpaperItems

            delegate: Item {
                required property var modelData
                width: GridView.view.cellWidth
                height: GridView.view.cellHeight

                readonly property bool selected: Theme.wallpaper === modelData.path

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 6
                    radius: Theme.radiusMd
                    color: Theme.bgAlt
                    border.width: selected ? 2 : 1
                    border.color: selected ? Theme.accent : Theme.border
                    clip: true

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 0

                        Image {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            source: "file://" + modelData.preview
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: false
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            color: selected ? Theme.accent : Theme.bgDim
                            Text {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                verticalAlignment: Text.AlignVCenter
                                text: modelData.name
                                font.family: Theme.fontSans
                                font.pixelSize: 11
                                font.weight: selected ? Font.DemiBold : Font.Normal
                                color: selected ? Theme.accentFg : Theme.fg
                                elide: Text.ElideRight
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.setWallpaper(modelData.path)
                    }
                }
            }
        }
    }
}
