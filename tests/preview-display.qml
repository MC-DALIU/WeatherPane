// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui/config" as Config

// Renders the "display" settings page.
Window {
    id: win
    property string outPath: "/tmp/preview-display.png"
    width: 660
    height: 460
    visible: true
    color: "#eff0f1"

    Config.ConfigDisplay {
        anchors.fill: parent
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        Kirigami.Theme.backgroundColor: "#ffffff"
        Kirigami.Theme.textColor: "#232629"
    }

    Component.onCompleted: {
        var args = Qt.application.arguments;
        for (var i = 0; i < args.length; ++i) {
            if (args[i] === "--out" && i + 1 < args.length) {
                outPath = args[i + 1];
            }
        }
    }

    Timer {
        interval: 700
        running: true
        onTriggered: {
            win.contentItem.grabToImage(function (r) {
                r.saveToFile(win.outPath);
                console.log("saved", win.outPath);
                Qt.quit();
            });
        }
    }
}
