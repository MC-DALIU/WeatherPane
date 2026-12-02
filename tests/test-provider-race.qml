// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Window
import "../package/contents/ui" as UI

// Regression test for "switching city does not refresh":
// the settings dialog writes KConfig keys one by one, so latitude and longitude
// change in two separate steps. The provider must debounce that burst and issue
// a single round of requests with a consistent coordinate pair.
//
// Run with the mock API on :8899 (tests/run-tests.sh does it):
//   QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen \
//     qml6 tests/test-provider-race.qml
Window {
    id: win
    width: 10
    height: 10
    visible: true

    property var seenAfterChange: []

    UI.WeatherProvider {
        id: provider
        apiHost: "http://127.0.0.1:8899"
        apiKey: "test-key"
        latitude: 39.92
        longitude: 116.41
        utcOffsetMinutes: 480
        refreshMinutes: 1
    }

    function httpGet(url, cb) {
        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = function () {
            if (xhr.readyState === 4) {
                var data = null;
                try {
                    data = JSON.parse(xhr.responseText);
                } catch (e) {
                    data = null;
                }
                cb(xhr.status, data);
            }
        };
        xhr.send();
    }

    function fail(message) {
        console.log("FAIL: " + message);
        Qt.exit(1);
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: win.httpGet("http://127.0.0.1:8899/__reset", function () {
            console.log("log cleared; simulating a dialog writing lat then lon");
            // Exactly what the config dialog does: two separate property writes.
            provider.latitude = 31.23171;
            provider.longitude = 121.47264;
        })
    }

    Timer {
        interval: 3500
        running: true
        onTriggered: win.httpGet("http://127.0.0.1:8899/__requests", function (status, data) {
            if (status !== 200 || !data) {
                win.fail("could not read the request log");
                return;
            }
            var urls = data.requests;
            console.log("requests after the change: " + urls.length);
            urls.forEach(function (u) {
                console.log("  " + u);
            });
            if (urls.length === 0) {
                win.fail("no request was issued after the city changed");
                return;
            }
            var bad = urls.filter(function (u) {
                return u.indexOf("/31.23/121.47") < 0
                    && u.indexOf("/geo/") < 0;
            });
            if (bad.length > 0) {
                win.fail("requested a mixed/stale coordinate pair: " + bad.join(", "));
                return;
            }
            if (urls.length !== 5) {
                win.fail("expected exactly one round of 5 requests, got " + urls.length);
                return;
            }
            console.log("PASS: single round, consistent coordinates");
            Qt.exit(0);
        })
    }
}
