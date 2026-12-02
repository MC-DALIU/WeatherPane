// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../package/contents/ui" as UI
import "../package/contents/ui/lib" as Lib

// Renders the popup with mock data and writes a PNG, so the layout can be
// checked without a running plasmashell or an API key:
//
//   QT_ASSUME_STDERR_HAS_CONSOLE=1 qml6 tests/preview-full.qml -- \
//       --mode normal --out /tmp/preview-full.png
//
// Extra args after "--" are read from Qt.application.arguments.

Window {
    id: win

    property string mode: "normal"
    property string outPath: "/tmp/preview-full.png"
    property string iconSource: "font"
    property string customIconDir: ""
    property string uiLang: "zh_CN"
    // 回归开关：不传 i18n，验证组件自带的回退实例（不能渲染成空白）
    property bool noI18n: false

    width: 470
    height: 760
    visible: true
    color: Kirigami.Theme.backgroundColor
    title: "QWeather popup preview"

    Component.onCompleted: {
        var args = Qt.application.arguments;
        for (var i = 0; i < args.length; ++i) {
            if (args[i] === "--mode" && i + 1 < args.length) {
                mode = args[i + 1];
            } else if (args[i] === "--out" && i + 1 < args.length) {
                outPath = args[i + 1];
            } else if (args[i] === "--width" && i + 1 < args.length) {
                width = parseInt(args[i + 1]);
            } else if (args[i] === "--icons" && i + 1 < args.length) {
                iconSource = args[i + 1];
            } else if (args[i] === "--icondir" && i + 1 < args.length) {
                customIconDir = args[i + 1];
            } else if (args[i] === "--lang" && i + 1 < args.length) {
                uiLang = args[i + 1];
            } else if (args[i] === "--no-i18n") {
                noI18n = true;
            }
        }
        mock.mode = mode;
    }

    Rectangle {
        id: card

        anchors.centerIn: parent
        width: win.width - 24
        // Fixed, like a real popup: the representation must not size itself from
        // the window, otherwise the preview creates a binding loop.
        height: win.height - 24
        radius: 6
        color: Kirigami.Theme.alternateBackgroundColor

        UI.FullRepresentation {
            i18n: win.noI18n ? undefined : previewI18n
            openSettings: function () { console.log("preview: openSettings()") }
            id: content

            anchors.fill: parent
            provider: mock
            cityName: "北京"
            iconSource: win.iconSource
            customIconDir: win.customIconDir
        }
    }

    Lib.Translation {
        id: previewI18n
        language: win.uiLang
    }

    MockProvider {
        id: mock
        i18n: previewI18n
    }

    Timer {
        interval: 700
        running: true
        onTriggered: {
            win.contentItem.grabToImage(function (result) {
                result.saveToFile(win.outPath);
                console.log("saved", win.outPath, result.width + "x" + result.height);
                Qt.quit();
            });
        }
    }
}
