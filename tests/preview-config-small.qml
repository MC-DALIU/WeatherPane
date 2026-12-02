// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui/config" as Config

// Renders the settings page inside a short window (forcing a scrollbar) and
// grabs it twice: at the top and scrolled down. grabToImage is asynchronous, so
// the grabs are chained through callbacks.
Window {
    id: win
    property string outPrefix: "/tmp/preview-config-small"
    width: 660
    height: 620
    visible: true
    color: "#eff0f1"

    Config.ConfigGeneral {
        id: page
        anchors.fill: parent
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        Kirigami.Theme.backgroundColor: "#ffffff"
        Kirigami.Theme.textColor: "#232629"
        cfg_apiHost: "http://127.0.0.1:8899"
        cfg_apiKey: "mock-key-1234567890"
        cfg_locationName: "赣州"
    }

    Component.onCompleted: {
        var args = Qt.application.arguments;
        for (var i = 0; i < args.length; ++i) {
            if (args[i] === "--out" && i + 1 < args.length) {
                outPrefix = args[i + 1];
            }
        }
        page.searchFor("四川");
    }

    Timer {
        interval: 1800
        running: true
        onTriggered: {
            var flick = page.children[0];
            flick.contentY = 0;
            win.contentItem.grabToImage(function (r) {
                r.saveToFile(win.outPrefix + "-top.png");
                flick.contentY = flick.contentHeight;
                console.log("contentH=" + flick.contentHeight + " viewH=" + flick.height
                            + " results=" + page.results.length + " status=" + page.searchStatus);
                Qt.callLater(function () {
                    win.contentItem.grabToImage(function (r2) {
                        r2.saveToFile(win.outPrefix + "-bottom.png");
                        console.log("saved both");
                        Qt.quit();
                    });
                });
            });
        }
    }
}
