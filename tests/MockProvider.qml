// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import "../package/contents/code/format.js" as Fmt


// Stand-in for ui/WeatherProvider.qml with hand-written data, so the views can
// be rendered and screenshotted without a network or an API key.
// Keep the property names in sync with WeatherProvider.qml.
Item {
    visible: false
    width: 0
    height: 0

    // 用预览传入的 Translation 实例，这样文案会跟随语言变化（直接调 I18n.t 会在
    // 字典尚未安装时把键名渲染出来）。
    property var i18n: null

    function tr(key, a, b) {
        if (!i18n || i18n.revision < 0) {
            return "";
        }
        return i18n.t(key, a, b);
    }

    property string mode: "normal" // "normal" | "error" | "loading" | "setup"
    property string errorVariant: "host"

    // "setup" mimics a freshly added widget: nothing configured yet.
    readonly property bool configured: mode !== "setup"
    property bool busy: false

    property var current: ({
        code: "305",
        text: "小雨",
        temp: 21.4,
        feels: 20.9,
        humidity: 0.58,
        windCompass: "wsw",
        windDegree: 254,
        windScale: 2,
        windSpeed: 3.2,
        windSpeedUnit: "m/s",
        pressure: 1012.4,
        pressureUnit: "hPa",
        visibility: 24000,
        visibilityUnit: "m",
        uvIndex: 4,
        precipAmount: 0.4,
        precipType: "rain",
        cloudCover: 0.42
    })

    property var hourly: []
    property var daily: []
    property var air: ({})
    property var alerts: []

    property real updatedAt: Date.now() - 3 * 60000
    readonly property string updatedText: tr("age.minutes", 3)
    readonly property bool hasData: current !== null
    readonly property var todayRow: daily.length > 0 ? daily[0] : null

    property var hourlyRows: []
    property var dailyRows: []
    property string currentTempText: "21°"
    property string currentFeelsText: tr("popup.feelsLike", "21°")
    property string currentRangeText: "24° / 13°"
    property string aqiText: ""
    property string aqiCategory: ""
    property color aqiColor: "transparent"
    property string aqiDetail: ""
    property var alertRows: []
    property string astroSunrise: ""
    property string astroSunset: ""
    property string astroMoon: ""
    property string weekRangeText: "12° – 29°"

    property string errorText: ""
    property string errorHint: ""
    property bool fatal: false

    signal refreshed()

    function refreshAll() {
    }

    function refresh() {
    }

    Component.onCompleted: {
        // 走和真实 provider 相同的取整点逻辑：第一格「现在」来自实时观测，
        // 其余按真实整点标注（否则「现在」会顶掉下一个整点）。
        var raw = [];
        var codes = ["100", "101", "104", "300", "305", "306", "400"];
        var texts = ["晴", "多云", "阴", "阵雨", "小雨", "中雨", "小雪"];
        var base = new Date();
        base.setMinutes(0, 0, 0);
        base.setHours(base.getHours() + 1);            // hourly 从下一个整点开始
        for (var i = 0; i < 24; ++i) {
            raw.push({
                time: new Date(base.getTime() + i * 3600000).toISOString(),
                code: codes[i % codes.length],
                temp: 18 + 5 * Math.sin(i / 3),
                pop: i % 3 === 0 ? (10 + (i * 7) % 60) / 100 : NaN
            });
        }
        hourlyRows = Fmt.hourlyCells(raw, 21, "100", 480, Date.now(), tr("popup.now"));

        var days = [];
        var mins = [13, 14, 15, 12, 11, 16, 17];
        var maxs = [24, 25, 26, 22, 20, 27, 28];
        for (var d = 0; d < 7; ++d) {
            days.push({
                label: d === 0 ? tr("day.today")
                     : d === 1 ? tr("day.tomorrow")
                     : d === 2 ? tr("day.afterTomorrow")
                     : tr("weekday." + ((4 + d) % 7)),
                date: "12/" + (1 + d),
                code: codes[d % codes.length],
                text: texts[d % texts.length],
                nightText: texts[(d + 2) % texts.length],
                min: mins[d] + "°",
                max: maxs[d] + "°",
                pop: d < 4 ? (d * 15 + 10) + "%" : "",
                minRatio: (mins[d] - 11) / (28 - 11),
                maxRatio: (maxs[d] - 11) / (28 - 11),
                wind: "2 级"
            });
        }
        dailyRows = days;

        if (mode === "error") {
            currentTempText = "—";
            currentFeelsText = "";
            currentRangeText = "";
            errorText = errorVariant === "host"
                ? "API Host 不正确（403），请从控制台「设置」里复制你自己的 Host"
                : "API KEY 无效（401），请检查设置中的凭据";
            fatal = true;
            current = null;
            daily = [];
            dailyRows = [];
            hourlyRows = [];
            return;
        }

        aqiText = "62";
        aqiCategory = "良";
        aqiColor = "#ffd424";
        aqiDetail = "首要污染物 细颗粒物 · 各类人群可正常活动。";

        alertRows = [{
            headline: "北京市气象台发布大风蓝色预警",
            event: "大风",
            severity: "moderate",
            color: "#3373d9",
            description: "预计未来 8 小时内阵风可达 7 级，请注意防范高空坠物。",
            instruction: "关好门窗，加固围板、棚架等易被风吹动的搭建物。",
            sender: "北京市气象台",
            issued: "09:40",
            expire: "17:40"
        }];

        astroSunrise = "07:12";
        astroSunset = "16:51";
        astroMoon = "亏凸月";
    }
}
