// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later
// Pure-logic tests for package/contents/code/{qweather,format}.js
// Run with:  node --test tests/
//
// The two modules are QML library scripts (.pragma library). We strip that line
// and evaluate the file as a plain script so Node can exercise the very same
// source the applet ships — no duplicated implementations.

import fs from "node:fs";
import path from "node:path";
import test from "node:test";
import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const CODE = path.join(ROOT, "package", "contents", "code");

function loadModule(file) {
    const src = fs.readFileSync(path.join(CODE, file), "utf8")
        .replace(/^\.pragma library\s*$/m, "");
    const names = [...src.matchAll(/^function\s+([A-Za-z_$][\w$]*)/gm)].map(m => m[1]);
    // eslint-disable-next-line no-new-func
    return new Function(`${src}\nreturn { ${names.join(", ")} };`)();
}

const api = loadModule("qweather.js");
const fmt = loadModule("format.js");

// ------------------------------------------------------------------ fixtures

const currentJson = {
    metadata: { tag: "x", attributions: ["https://developer.qweather.com/attribution.html"] },
    validTime: "2024-05-31T03:15Z",
    condition: { text: "少云", code: "102" },
    temperature: { value: 31.71, unit: "°C" },
    feelsLike: { value: 33.64, unit: "°C" },
    humidity: 0.69,
    wind: { direction: { degree: 226, compass: "sw" }, speed: { value: 4.74, unit: "m/s" }, scale: 3 },
    windGust: { value: 7.07, unit: "m/s" },
    precipitation: { amount: { value: 0, unit: "mm" }, intensity: { value: 0, unit: "mm/h" }, type: "none" },
    pressure: { value: 1001.5, unit: "hPa" },
    visibility: { value: 29020, unit: "m" },
    dewPoint: { value: 25.36, unit: "°C" },
    cloudCover: 0.05,
    uvIndex: 3
};

const dailyJson = {
    metadata: { tag: "x" },
    days: [{
        forecastStartTime: "2024-08-10T22:00Z",
        forecastEndTime: "2024-08-11T22:00Z",
        astro: {
            sunrise: "2024-08-11T04:22Z", sunset: "2024-08-11T19:34Z",
            moonrise: "2024-08-11T20:00Z", moonset: "2024-08-11T04:57Z",
            moonPhase: "waning-gibbous"
        },
        temperatureMax: { value: 29.94, unit: "°C" },
        temperatureMin: { value: 20.93, unit: "°C" },
        temperatureAvg: { value: 25.57, unit: "°C" },
        uvIndexMax: 6,
        daytime: {
            condition: { text: "小雨", code: "305" },
            temperatureMax: { value: 29.94, unit: "°C" },
            temperatureMin: { value: 20.93, unit: "°C" },
            humidity: 0.52,
            wind: { direction: { degree: 270, compass: "w" }, speed: { value: 1.87, unit: "m/s" }, scale: 2 },
            windGustMax: { value: 6.64, unit: "m/s" },
            precipitation: { amount: { value: 0.75, unit: "mm" }, probability: 0.64, type: "rain" },
            cloudCover: 0.32
        },
        nighttime: {
            condition: { text: "晴间多云", code: "103" },
            temperatureMax: { value: 29.8, unit: "°C" },
            temperatureMin: { value: 19.95, unit: "°C" },
            humidity: 0.56
        }
    }]
};

const airJson = {
    metadata: { tag: "x" },
    indexes: [
        { code: "us-epa", name: "US EPA", aqi: 41, aqiDisplay: "41", level: "1", category: "Good", color: { red: 0.0, green: 0.9, blue: 0.3, alpha: 1.0 } },
        { code: "cn-mee", name: "AQI (CN)", aqi: 62, aqiDisplay: "62", level: "2", category: "良", color: { red: 1.0, green: 0.83, blue: 0.14, alpha: 1.0 },
          primaryPollutant: { code: "pm2p5", name: "PM2.5", fullName: "细颗粒物" },
          health: { effect: "空气质量可接受", advice: { generalPopulation: "正常活动", sensitivePopulation: "减少户外活动" } } }
    ],
    pollutants: [{ code: "pm2p5", concentration: { value: 14, unit: "μg/m³" } }]
};

const alertsJson = {
    metadata: { tag: "x" },
    alerts: [
        { id: "1", senderName: "市气象台", messageType: { code: "alert" }, eventType: { name: "大风", code: "1006" },
          severity: "moderate", urgency: "expected", color: { red: 0.9, green: 0.7, blue: 0.2, alpha: 1 },
          headline: "大风蓝色预警", description: "预计今天有 5 级风", expireTime: "2030-01-01T00:00Z" },
        { id: "2", senderName: "市气象台", messageType: { code: "alert" }, eventType: { name: "暴雨", code: "1003" },
          severity: "severe", color: { red: 1, green: 0.3, blue: 0.2, alpha: 1 }, headline: "暴雨橙色预警" },
        { id: "3", senderName: "市气象台", messageType: { code: "cancel" }, eventType: { name: "雷电", code: "1005" },
          severity: "minor", headline: "雷电预警（已取消）" }
    ]
};

const geoJson = {
    code: "200",
    location: [{
        name: "东城", id: "101011600", lat: "39.91755", lon: "116.41876",
        adm2: "北京", adm1: "北京市", country: "中国", tz: "Asia/Shanghai", utcOffset: "+08:00", type: "city"
    }, {
        name: "New York", id: "1000000", lat: "40.71", lon: "-74.01",
        adm2: "New York", adm1: "New York", country: "United States", tz: "America/New_York", utcOffset: "-05:00", type: "city"
    }]
};

// ------------------------------------------------------------------ URL tests

test("baseUrl normalizes user input", () => {
    assert.equal(api.baseUrl("abc123.qweatherapi.com"), "https://abc123.qweatherapi.com");
    assert.equal(api.baseUrl("  https://abc123.qweatherapi.com/  "), "https://abc123.qweatherapi.com");
    assert.equal(api.baseUrl("https://abc123.qweatherapi.com/settings"), "https://abc123.qweatherapi.com");
    assert.equal(api.baseUrl("http://127.0.0.1:8899"), "http://127.0.0.1:8899");
    assert.equal(api.baseUrl(""), "");
    assert.equal(api.baseUrl("   "), "");
});

test("coord keeps two decimals and never yields -0.00", () => {
    assert.equal(api.coord(39.91755), "39.92");
    assert.equal(api.coord(116.4), "116.40");
    assert.equal(api.coord(-0.0), "0.00");
    assert.equal(api.coord("-74.01"), "-74.01");
    assert.equal(api.coord(NaN), "0.00");
});

test("buildUrl encodes params and skips empty ones", () => {
    const url = api.buildUrl("h.example.com", "/geo/v2/city/lookup", {
        location: "浙江省 杭州市", number: 10, lang: "zh", unused: ""
    });
    assert.equal(url, "https://h.example.com/geo/v2/city/lookup?location=%E6%B5%99%E6%B1%9F%E7%9C%81%20%E6%9D%AD%E5%B7%9E%E5%B8%82&number=10&lang=zh");
});

test("endpoint builders hit the v1 paths", () => {
    const host = "h.example.com";
    assert.match(api.currentUrl(host, 39.92, 116.41), /^https:\/\/h\.example\.com\/weather\/v1\/current\/39\.92\/116\.41\?localTime=true&lang=zh$/);
    assert.match(api.hourlyUrl(host, 39.92, 116.41, 24), /\/weather\/v1\/hourly\/39\.92\/116\.41\?hours=24&localTime=true&lang=zh$/);
    assert.match(api.dailyUrl(host, 39.92, 116.41, 7), /\/weather\/v1\/daily\/39\.92\/116\.41\?days=7&localTime=true&lang=zh$/);
    assert.match(api.airUrl(host, 39.92, 116.41), /\/airquality\/v1\/current\/39\.92\/116\.41\?lang=zh$/);
    assert.match(api.alertsUrl(host, 39.92, 116.41), /\/weatheralert\/v1\/current\/39\.92\/116\.41\?localTime=true&lang=zh$/);
});

// ------------------------------------------------------------------ errors

test("problem+json errors map to actionable Chinese messages", () => {
    const invalidHost = api.parseProblem(403, {
        error: {
            status: 403,
            type: "https://dev.qweather.com/docs/resource/error-code/#invalid-host",
            title: "Invalid host",
            detail: "wrong host"
        }
    });
    assert.equal(api.problemSlug(invalidHost), "invalid-host");
    assert.equal(api.errorInfo(invalidHost).key, "error.invalidHost");
    assert.equal(api.isFatalError(invalidHost), true);

    const unauthorized = api.parseProblem(401, { error: { status: 401, type: "#unauthorized" } });
    assert.equal(api.errorInfo(unauthorized).key, "error.unauthorized");
    assert.equal(api.isFatalError(unauthorized), true);

    const tooMany = api.parseProblem(429, null);
    assert.equal(api.errorInfo(tooMany).key, "error.tooMany");
    assert.equal(api.isFatalError(tooMany), false, "429 should be retried with backoff, not disabled");

    const notFound = api.parseProblem(404, null);
    assert.equal(api.errorInfo(notFound).key, "error.notFound");

    assert.equal(api.errorInfo({ kind: "network", detail: "offline" }).key, "error.network");
    assert.equal(api.errorInfo({ kind: "timeout" }).key, "error.timeout");
    assert.equal(api.errorInfo({ kind: "parse" }).key, "error.parse");
    assert.equal(api.errorInfo({ kind: "config", code: "missing-key" }).key, "error.missingKey");
    assert.equal(api.isFatalError({ kind: "config" }), true);
    assert.equal(api.isFatalError({ kind: "network" }), false);
});

// ------------------------------------------------------------------ parsers

test("normalizeCurrent flattens the v1 payload", () => {
    const c = api.normalizeCurrent(currentJson);
    assert.equal(c.text, "少云");
    assert.equal(c.code, "102");
    assert.equal(c.temp, 31.71);
    assert.equal(c.feels, 33.64);
    assert.equal(c.humidity, 0.69);
    assert.equal(c.windCompass, "sw");
    assert.equal(c.windScale, 3);
    assert.equal(c.pressure, 1001.5);
    assert.equal(c.visibility, 29020);
    assert.equal(c.uvIndex, 3);
    assert.equal(fmt.humidityText(c.humidity), "69%");
    // 8-point names take the dominant half of the 16-point code.
    assert.equal(fmt.windDirectionKey("8", c.windDegree, c.windCompass), "wind.8.sw");
    assert.equal(fmt.windDirectionKey("8", 247.5, "wsw"), "wind.8.w");
    assert.equal(fmt.windDirectionKey("8", 292.5, "wnw"), "wind.8.w");
    assert.equal(fmt.windDirectionKey("8", 337.5, "nnw"), "wind.8.n");
    assert.equal(fmt.windDirectionKey("8", 22.5, "nne"), "wind.8.n");
    assert.equal(fmt.windDirectionKey("8", 0, "n"), "wind.8.n");
    assert.equal(fmt.windDirectionKey("8", NaN, "none"), "wind.still");
    assert.equal(fmt.windDirectionKey("8", NaN, "vrb"), "wind.variable");

    // 254° sits between W and SW; each convention must be honest about it.
    assert.equal(fmt.windDirectionKey("16", 254, "wsw"), "wind.16.wsw");
    assert.equal(fmt.windDirectionKey("16std", 254, "wsw"), "wind.16std.wsw");
    assert.equal(fmt.windDirectionKey("8", 254, "wsw"), "wind.8.w");
    assert.equal(fmt.windDirectionKey("16", 225, "sw"), "wind.16.sw");
    assert.equal(fmt.windDirectionKey("16", 0, "n"), "wind.16.n");
    assert.equal(fmt.windDirectionKey("16std", 22.5, "nne"), "wind.16std.nne");
    assert.equal(fmt.windDirectionKey("16std", 337.5, "nnw"), "wind.16std.nnw");
    assert.equal(fmt.windDirectionKey("16std", NaN, "none"), "wind.still");
    assert.equal(fmt.windDirectionKey("degree", NaN, "vrb"), "wind.variable");
    // "degree" mode renders the bearing instead of a name.
    assert.equal(fmt.windDirectionKey("degree", 254, "wsw"), "");
    assert.equal(fmt.windDegrees(254, "wsw"), 254);

    assert.equal(fmt.roundTemp(c.temp), "32");
    assert.equal(fmt.uvKey(c.uvIndex), "uv.weak");
    assert.equal(fmt.ageValue(Date.now() - 5 * 60000, Date.now()).key, "age.minutes");
});

test("normalizeDaily exposes daytime/nighttime and astro", () => {
    const [d] = api.normalizeDaily(dailyJson);
    assert.equal(d.text, "小雨");
    assert.equal(d.nightText, "晴间多云");
    assert.equal(d.max, 29.94);
    assert.equal(d.min, 20.93);
    assert.equal(Math.round(d.pop * 100), 64);
    assert.equal(fmt.moonKey(d.moonPhase), "moon.waning-gibbous");
    assert.equal(fmt.percentText(d.pop), "64%");
});

test("normalizeAir prefers the Chinese AQI index", () => {
    const a = api.normalizeAir(airJson);
    assert.equal(a.code, "cn-mee");
    assert.equal(a.aqi, 62);
    assert.equal(a.category, "良");
    assert.equal(a.pollutantName, "细颗粒物");
    assert.equal(fmt.colorToHex(a.color), "#ffd424");
    assert.equal(a.pollutants[0].value, 14);
});

test("normalizeAlerts drops cancelled alerts and sorts by severity", () => {
    const rows = api.normalizeAlerts(alertsJson);
    assert.equal(rows.length, 2);
    assert.equal(rows[0].severity, "severe");
    assert.equal(rows[1].severity, "moderate");
    assert.equal(api.normalizeAlerts({ zeroResult: true }).length, 0);
    assert.equal(api.normalizeAlerts(null).length, 0);
});

test("normalizeLocations converts utcOffset to minutes", () => {
    const rows = api.normalizeLocations(geoJson);
    assert.equal(rows.length, 2);
    assert.equal(rows[0].offsetMinutes, 480);
    assert.equal(rows[0].detail, "北京市");
    assert.equal(rows[1].offsetMinutes, -300);
    // adm1 duplicates the city name, so only the country disambiguates.
    assert.equal(rows[1].detail, "United States");
    assert.equal(api.offsetMinutesFrom("-03:30"), -210);
    assert.ok(Number.isNaN(api.offsetMinutesFrom("bogus")));
});

// ------------------------------------------------------------------ time

test("clock renders absolute timestamps in the city time zone", () => {
    // 03:15Z with +08:00 -> 11:15 local
    assert.equal(fmt.clock("2024-05-31T03:15Z", 480), "11:15");
    // Already-offset input must not be shifted twice.
    assert.equal(fmt.clock("2024-05-31T11:15+08:00", 480), "11:15");
    // Naive input is treated as city wall time.
    assert.equal(fmt.clock("2024-05-31T11:15", 480), "11:15");
    assert.equal(fmt.clock("", 480), "--:--");
});

test("relativeDay labels today/tomorrow in the city zone", () => {
    const now = Date.parse("2026-12-01T02:00:00Z"); // 10:00 in +08:00
    assert.equal(fmt.relativeDayKey("2026-12-01T06:15Z", 480, now), "day.today");
    assert.equal(fmt.relativeDayKey("2026-12-02T00:00Z", 480, now), "day.tomorrow");
    assert.equal(fmt.relativeDayKey("2026-12-03T00:00Z", 480, now), "day.afterTomorrow");
    assert.equal(fmt.relativeDayKey("2026-12-05T00:00Z", 480, now), "weekday.6");
});

test("dateKeyAt and relativeAge behave", () => {
    assert.equal(fmt.dateKeyAt(Date.parse("2026-12-01T16:30:00Z"), 480), "2026-12-02");
    assert.deepEqual(fmt.ageValue(Date.now() - 30000, Date.now()), { key: "age.justNow", n: 0 });
    assert.deepEqual(fmt.ageValue(Date.now() - 5 * 60000, Date.now()), { key: "age.minutes", n: 5 });
    assert.equal(fmt.ageValue(0, Date.now()), null);
});

test("small text helpers return translation keys", () => {
    assert.equal(fmt.uvKey(0), "uv.veryWeak");
    assert.equal(fmt.uvKey(6), "uv.moderate");
    assert.equal(fmt.uvKey(11), "uv.veryStrong");
    assert.equal(fmt.precipKey("rain"), "precip.rain");
    assert.equal(fmt.severityKey("moderate"), "severity.moderate");
    assert.equal(fmt.windScaleValue(3), 3);
    assert.equal(fmt.shortDate("2024-08-11T04:22Z", 480), "8/11");
    assert.equal(fmt.weekdayKey("2024-08-11T04:22Z", 480), "weekday.0");
});

test("remainingTodayRange only counts the hours still ahead today", () => {
    const off = 480;                                   // UTC+8
    const now = Date.parse("2026-12-08T02:20:00Z");    // 10:20 local, 12-08
    const hourly = [
        {time: "2026-12-08T11:00+08:00", temp: 16},
        {time: "2026-12-08T12:00+08:00", temp: 15},
        {time: "2026-12-08T13:00+08:00", temp: 17},
        {time: "2026-12-08T20:00+08:00", temp: 12},
        {time: "2026-12-09T03:00+08:00", temp: 9}      // tomorrow, must be ignored
    ];
    const r = fmt.remainingTodayRange(hourly, 16.4, off, now);
    assert.equal(r.count, 4);
    assert.equal(r.max, 17);
    assert.equal(r.min, 12);
    // Without hourly data it degrades to the current temperature.
    const only = fmt.remainingTodayRange([], 21.5, off, now);
    assert.equal(only.count, 0);
    assert.equal(only.max, 21.5);
});

test("hourlyCells gives \"now\" its own cell and keeps real clock labels", () => {
    const off = 480;
    const now = Date.parse("2026-12-08T02:27:00Z");   // 10:27 local
    const hourly = [
        {time: "2026-12-08T11:00+08:00", temp: 16.02, code: "101", pop: 0},
        {time: "2026-12-08T12:00+08:00", temp: 16.1, code: "101", pop: 0.02},
        {time: "2026-12-08T13:00+08:00", temp: 15.4, code: "305", pop: 0.18}
    ];
    const cells = fmt.hourlyCells(hourly, 14.97, "104", off, now, "现在");
    assert.equal(cells.length, 4, "now + three hourly cells");
    assert.equal(cells[0].label, "现在");
    assert.equal(cells[0].temp, "15°");
    // 11:00 must be there — that was the bug: it used to be relabelled as "现在".
    assert.equal(cells[1].label, "11:00");
    assert.equal(cells[2].label, "12:00");
    assert.equal(cells[3].pop, "18%");
    // Without an observation the strip simply starts at the first hourly row.
    assert.equal(fmt.hourlyCells(hourly, NaN, "", off, now, "现在")[0].label, "11:00");
});

test("alert sender identifiers are made readable", () => {
    const rows = api.normalizeAlerts({
        alerts: [{
            id: "x", senderName: "Ganzhou_Meteorological_Observatory",
            severity: "minor", eventType: {name: "大风"}, headline: "h",
            description: "d", issuedTime: "2026-12-08T00:35Z",
            expireTime: "2026-12-09T03:35Z"
        }]
    });
    assert.equal(rows[0].sender, "Ganzhou Meteorological Observatory");
});
