// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui" as UI

// Renders the panel representation at panel-like sizes and saves a PNG:
//
//   QT_ASSUME_STDERR_HAS_CONSOLE=1 qml6 tests/preview-compact.qml -- \
//       --out /tmp/preview-compact.png
//
// The preview draws both a horizontal panel slice and a vertical one.

Window {
    id: win

    property string outPath: "/tmp/preview-compact.png"
    property string iconSource: "font"
    property string customIconDir: ""

    width: 360
    height: 150
    visible: true
    color: "#31363b"
    title: "QWeather compact preview"

    Component.onCompleted: {
        var args = Qt.application.arguments;
        for (var i = 0; i < args.length; ++i) {
            if (args[i] === "--out" && i + 1 < args.length) {
                outPath = args[i + 1];
            } else if (args[i] === "--icons" && i + 1 < args.length) {
                iconSource = args[i + 1];
            } else if (args[i] === "--icondir" && i + 1 < args.length) {
                customIconDir = args[i + 1];
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 18

        Row {
            spacing: 18

            Rectangle {
                width: 140
                height: 44
                radius: 6
                color: "#eff0f1"

                UI.CompactRepresentation {
                    anchors.centerIn: parent
                    provider: mock
                    cityName: "北京"
                    iconSource: win.iconSource
                    customIconDir: win.customIconDir
                }
            }

            Rectangle {
                width: 190
                height: 44
                radius: 6
                color: "#eff0f1"

                UI.CompactRepresentation {
                    anchors.centerIn: parent
                    provider: mock
                    cityName: "北京"
                    showCityName: true
                }
            }
        }

        Row {
            spacing: 18

            // Vertical panel slice (formFactor is Horizontal here; this only
            // checks that the sizes do not explode).
            Rectangle {
                width: 44
                height: 110
                radius: 6
                color: "#eff0f1"

                UI.CompactRepresentation {
                    anchors.centerIn: parent
                    provider: mock
                    cityName: "北京"
                    iconSource: win.iconSource
                    customIconDir: win.customIconDir
                }
            }

            Rectangle {
                width: 120
                height: 44
                radius: 6
                color: "#eff0f1"

                UI.CompactRepresentation {
                    anchors.centerIn: parent
                    provider: {"currentTempText": "—", "current": null, "alertRows": []}
                }
            }
        }
    }

    MockProvider {
        id: mock
    }

    Timer {
        interval: 700
        running: true
        onTriggered: {
            win.contentItem.grabToImage(function (result) {
                result.saveToFile(win.outPath);
                console.log("saved", win.outPath);
                Qt.quit();
            });
        }
    }
}
