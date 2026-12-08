.pragma library
// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Pure-JS formatting helpers for the WeatherPane applet.
//
// No Qt or QML globals are used here on purpose so the file can also be loaded
// by the Node test-runner. User-visible wording lives in the language files
// (contents/translations/*.js); this module only turns numbers and QWeather
// codes into translation KEYS such as "wind.8.sw" or "day.today".
//
// Time-zone policy: every timestamp is displayed in the SELECTED CITY's local
// time, never the machine's local time. QWeather timestamps come in two shapes:
//   * absolute  -> "2024-05-31T03:15Z" or "2024-05-31T11:15+08:00"
//   * naive     -> "2024-05-31T11:15"  (when localTime=true strips the offset)
// Absolute values are shifted by the city's UTC offset, naive values are taken
// verbatim. Both end up as the same wall-clock fields.

var COMPASS8_KEYS = ["n", "ne", "e", "se", "s", "sw", "w", "nw"];

var COMPASS16_KEYS = ["n", "nne", "ne", "ene", "e", "ese", "se", "sse",
                      "s", "ssw", "sw", "wsw", "w", "wnw", "nw", "nnw"];

var SIXTEEN_DEGREES = [0, 22.5, 45, 67.5, 90, 112.5, 135, 157.5,
                       180, 202.5, 225, 247.5, 270, 292.5, 315, 337.5];

// Eight points keep the dominant half of a 16-point code ("west-southwest" is
// still west, "south-southwest" is still south), which is symmetric and matches
// how Chinese/English weather apps phrase it.
var EIGHT_BY_SIXTEEN = {
    n: "n", nne: "n", ne: "ne", ene: "e",
    e: "e", ese: "e", se: "se", sse: "s",
    s: "s", ssw: "s", sw: "sw", wsw: "w",
    w: "w", wnw: "w", nw: "nw", nnw: "n"
};

var MOON_KEYS = {
    "new-moon": "new-moon",
    "waxing-crescent": "waxing-crescent",
    "first-quarter": "first-quarter",
    "waxing-gibbous": "waxing-gibbous",
    "full-moon": "full-moon",
    "waning-gibbous": "waning-gibbous",
    "last-quarter": "last-quarter",
    "waning-crescent": "waning-crescent"
};

var PRECIP_KEYS = {
    "rain": "rain", "snow": "snow", "ice": "ice",
    "mixed": "mixed", "none": "none", "unknown": "unknown"
};

var SEVERITY_KEYS = {
    "extreme": "extreme", "severe": "severe",
    "moderate": "moderate", "minor": "minor", "unknown": "unknown"
};

function pad2(n) {
    n = Math.floor(Math.abs(Number(n) || 0));
    return n < 10 ? "0" + n : String(n);
}

function num(v, fallback) {
    var n = Number(v);
    return (v === null || v === undefined || v === "" || isNaN(n)) ? fallback : n;
}

// ---------------------------------------------------------------- time zones

function hasExplicitOffset(iso) {
    return /(?:Z|[+-]\d{2}:?\d{2})$/.test(String(iso || "").trim());
}

function naiveParts(iso) {
    var m = /^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2})(?::(\d{2}))?)?/.exec(String(iso || "").trim());
    if (!m) {
        return null;
    }
    return {
        year: Number(m[1]),
        month: Number(m[2]),
        day: Number(m[3]),
        hour: Number(m[4] || 0),
        minute: Number(m[5] || 0),
        second: Number(m[6] || 0)
    };
}

// Wall-clock fields of `iso` as observed in a zone `offsetMinutes` ahead of UTC.
function cityParts(iso, offsetMinutes) {
    if (!iso) {
        return null;
    }
    var off = num(offsetMinutes, 0);
    var base;
    if (hasExplicitOffset(iso)) {
        var ms = Date.parse(String(iso).trim());
        if (isNaN(ms)) {
            return null;
        }
        base = new Date(ms + off * 60000);
        return {
            year: base.getUTCFullYear(),
            month: base.getUTCMonth() + 1,
            day: base.getUTCDate(),
            hour: base.getUTCHours(),
            minute: base.getUTCMinutes(),
            second: base.getUTCSeconds(),
            weekday: base.getUTCDay()
        };
    }
    base = naiveParts(iso);
    if (!base) {
        return null;
    }
    base.weekday = new Date(Date.UTC(base.year, base.month - 1, base.day)).getUTCDay();
    return base;
}

function dateKeyOf(p) {
    return p ? p.year + "-" + pad2(p.month) + "-" + pad2(p.day) : "";
}

// Local calendar date of the city at instant `msSinceEpoch`.
function dateKeyAt(msSinceEpoch, offsetMinutes) {
    var d = new Date(num(msSinceEpoch, Date.now()) + num(offsetMinutes, 0) * 60000);
    return d.getUTCFullYear() + "-" + pad2(d.getUTCMonth() + 1) + "-" + pad2(d.getUTCDate());
}

// "14:05"
function clock(iso, offsetMinutes) {
    var p = cityParts(iso, offsetMinutes);
    return p ? pad2(p.hour) + ":" + pad2(p.minute) : "--:--";
}

// "8/11"
function shortDate(iso, offsetMinutes) {
    var p = cityParts(iso, offsetMinutes);
    return p ? p.month + "/" + p.day : "";
}

// "day.today" / "day.tomorrow" / "day.afterTomorrow" / "weekday.3"
function relativeDayKey(iso, offsetMinutes, nowMs) {
    var p = cityParts(iso, offsetMinutes);
    if (!p) {
        return "";
    }
    var now = num(nowMs, Date.now());
    var today = dateKeyAt(now, offsetMinutes);
    var key = dateKeyOf(p);
    if (key === today) {
        return "day.today";
    }
    if (key === dateKeyAt(now + 86400000, offsetMinutes)) {
        return "day.tomorrow";
    }
    if (key === dateKeyAt(now + 2 * 86400000, offsetMinutes)) {
        return "day.afterTomorrow";
    }
    return "weekday." + p.weekday;
}

function weekdayKey(iso, offsetMinutes) {
    var p = cityParts(iso, offsetMinutes);
    return p ? "weekday." + p.weekday : "";
}

// ---------------------------------------------------------------- wind

function bearingOf(degree, compass) {
    var d = num(degree, NaN);
    if (!isNaN(d)) {
        return ((d % 360) + 360) % 360;
    }
    var index = COMPASS16_KEYS.indexOf(String(compass || "").toLowerCase());
    return index >= 0 ? SIXTEEN_DEGREES[index] : NaN;
}

function isCalm(compass) {
    var key = String(compass || "").toLowerCase();
    return key === "none" || key === "vrb";
}

function calmKey(compass) {
    return String(compass || "").toLowerCase() === "vrb" ? "wind.variable" : "wind.still";
}

// `format`: "16" (west-by-south style), "16std" (WSW), "8", or "degree".
// Returns a translation key, or "" when the bearing is unknown.
function windDirectionKey(format, degree, compass) {
    var mode = String(format || "16");
    var key = String(compass || "").toLowerCase();
    if (isCalm(compass)) {
        return calmKey(compass);
    }
    var bearing = bearingOf(degree, compass);
    if (isNaN(bearing)) {
        return "";
    }
    if (mode === "degree") {
        return "";
    }
    if (mode === "8") {
        var eight = EIGHT_BY_SIXTEEN[key] || COMPASS8_KEYS[Math.round(bearing / 45) % 8];
        return "wind.8." + eight;
    }
    var index = Math.round(bearing / 22.5) % 16;
    var point = COMPASS16_KEYS[(index + 16) % 16];
    return (mode === "16std" ? "wind.16std." : "wind.16.") + point;
}

// Rounded bearing for the "degree" format and for hints.
function windDegrees(degree, compass) {
    var bearing = bearingOf(degree, compass);
    return isNaN(bearing) ? NaN : Math.round(bearing);
}

// Max/min still ahead for the city's *today*, built from the hourly series and
// the current temperature. Used because QWeather's daily temperatureMax/Min cover
// the whole calendar day, including hours that are already gone — a cold front at
// 09:00 can leave a 25° morning next to a 16° afternoon.
// Returns {max, min, count}; count is how many hourly samples fall on today.
function remainingTodayRange(hourlyRows, currentTemp, offsetMinutes, nowMs) {
    var today = dateKeyAt(num(nowMs, Date.now()), offsetMinutes);
    var max = -Infinity;
    var min = Infinity;
    var count = 0;
    var cur = num(currentTemp, NaN);
    if (!isNaN(cur)) {
        max = cur;
        min = cur;
    }
    var rows = hourlyRows || [];
    for (var i = 0; i < rows.length; ++i) {
        var p = cityParts(rows[i] && rows[i].time, offsetMinutes);
        var value = num(rows[i] && rows[i].temp, NaN);
        if (!p || isNaN(value)) {
            continue;
        }
        if (dateKeyOf(p) !== today) {
            continue;
        }
        max = Math.max(max, value);
        min = Math.min(min, value);
        count += 1;
    }
    return {max: max, min: min, count: count};
}

// Cells for the 24-hour strip.
//
// The hourly endpoint starts at the *next* full hour, so the naive "first row is
// now" labelling lost that hour: at 10:27 the strip read "现在, 12:00, 13:00…"
// because the 11:00 row was relabelled. Here "now" gets its own cell built from
// the current observation, and every hourly row keeps its real clock label.
function hourlyCells(hourly, currentTemp, currentCode, offsetMinutes, nowMs, nowLabel) {
    var cells = [];
    var temp = num(currentTemp, NaN);
    if (!isNaN(temp)) {
        cells.push({
            label: String(nowLabel || ""),
            code: String(currentCode || ""),
            temp: roundTemp(temp) + "°",
            pop: ""
        });
    }
    var rows = hourly || [];
    var cutoff = num(nowMs, Date.now()) - 45 * 60000;
    for (var i = 0; i < rows.length; ++i) {
        var row = rows[i] || {};
        var t = num(row.temp, NaN);
        if (isNaN(t)) {
            continue;
        }
        if (hasExplicitOffset(row.time) && Date.parse(String(row.time).trim()) < cutoff) {
            continue; // already gone, do not show a past hour in a forecast strip
        }
        cells.push({
            label: clock(row.time, offsetMinutes),
            code: String(row.code || ""),
            temp: roundTemp(t) + "°",
            pop: isNaN(num(row.pop, NaN)) ? "" : Math.round(num(row.pop, 0) * 100) + "%"
        });
    }
    return cells;
}

// ---------------------------------------------------------------- misc

function uvKey(uv) {
    var v = num(uv, -1);
    if (v < 0) {
        return "";
    }
    if (v <= 2) {
        return "uv.veryWeak";
    }
    if (v <= 5) {
        return "uv.weak";
    }
    if (v <= 7) {
        return "uv.moderate";
    }
    if (v <= 10) {
        return "uv.strong";
    }
    return "uv.veryStrong";
}

function moonKey(phase) {
    var key = String(phase || "").toLowerCase();
    return MOON_KEYS[key] ? "moon." + MOON_KEYS[key] : "";
}

function precipKey(type) {
    var key = String(type || "").toLowerCase();
    return PRECIP_KEYS[key] ? "precip." + PRECIP_KEYS[key] : "";
}

function severityKey(severity) {
    var key = String(severity || "unknown").toLowerCase();
    return "severity." + (SEVERITY_KEYS[key] || "unknown");
}

function windScaleValue(scale) {
    return num(scale, NaN);
}

function humidityText(fraction) {
    var v = num(fraction, NaN);
    return isNaN(v) ? "" : Math.round(v * 100) + "%";
}

function percentText(fraction) {
    var v = num(fraction, NaN);
    return isNaN(v) ? "" : Math.round(v * 100) + "%";
}

function roundTemp(v) {
    var n = num(v, NaN);
    return isNaN(n) ? "" : String(Math.round(n));
}

// Relative age as {key, n} so the caller can translate and pluralise.
function ageValue(thenMs, nowMs) {
    var then = num(thenMs, 0);
    if (!then) {
        return null;
    }
    var diff = Math.max(0, num(nowMs, Date.now()) - then);
    var minutes = Math.floor(diff / 60000);
    if (minutes < 1) {
        return {key: "age.justNow", n: 0};
    }
    if (minutes < 60) {
        return {key: "age.minutes", n: minutes};
    }
    var hours = Math.floor(minutes / 60);
    if (hours < 24) {
        return {key: "age.hours", n: hours};
    }
    return {key: "age.days", n: Math.floor(hours / 24)};
}

// #rrggbb from QWeather's {red,green,blue,alpha} floats (0..1) or 0..255 ints.
function colorToHex(color, fallback) {
    if (!color) {
        return fallback || "";
    }
    var scale = (num(color.red, 0) <= 1 && num(color.green, 0) <= 1 && num(color.blue, 0) <= 1) ? 255 : 1;
    var r = Math.round(num(color.red, 0) * scale);
    var g = Math.round(num(color.green, 0) * scale);
    var b = Math.round(num(color.blue, 0) * scale);
    return "#" + [r, g, b].map(function (c) {
        var s = c.toString(16);
        return s.length < 2 ? "0" + s : s;
    }).join("");
}
