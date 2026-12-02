// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui/config" as Config

// Renders the settings pages and exercises the city search + connection test
// against the mock API, then saves a PNG:
//
//   python3 scripts/mock-api.py --port 8899 &
//   QT_ASSUME_STDERR_HAS_CONSOLE=1 qml6 tests/preview-config.qml -- \
//       --out /tmp/preview-config.png
Window {
    id: win

    property string outPath: "/tmp/preview-config.png"

    width: 820
    height: 700
    visible: true
    // Mimic the light Plasma dialog the page normally lives in.
    color: "#eff0f1"

    Config.ConfigGeneral {
        id: page
        anchors.fill: parent
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        Kirigami.Theme.backgroundColor: "#ffffff"
        Kirigami.Theme.textColor: "#232629"
        cfg_apiHost: "http://127.0.0.1:8899"
        cfg_apiKey: "mock-key"
        cfg_locationName: "北京"
        cfg_locationDetail: "北京市"
    }

    Component.onCompleted: {
        var args = Qt.application.arguments;
        for (var i = 0; i < args.length; ++i) {
            if (args[i] === "--out" && i + 1 < args.length) {
                outPath = args[i + 1];
            }
        }
        page.doTest();
        page.searchFor("杭");
    }

    Timer {
        interval: 2500
        running: true
        onTriggered: {
            win.contentItem.grabToImage(function (result) {
                result.saveToFile(win.outPath);
                console.log("saved", win.outPath, "results=" + page.results.length, "test=" + page.testStatus);
                Qt.quit();
            });
        }
    }
}
