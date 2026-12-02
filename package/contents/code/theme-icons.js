.pragma library
// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later
// QWeather condition code -> freedesktop icon name.
//
// Only used when the user picks the "system icon theme" source. The mapping
// deliberately sticks to the small set of names that Breeze, Adwaita and
// Papirus all ship (weather-clear, -few-clouds, -overcast, -showers,
// -showers-scattered, -snow, -fog, -storm plus the -night variants), so the
// widget looks right on any desktop instead of relying on Breeze-only names.
//
// Codes without a mapping fall back to the bundled mono font, so nothing is
// ever blank.

var MAP = {
    // clear
    "100": "weather-clear",
    "150": "weather-clear-night",
    "900": "weather-clear",
    "901": "weather-clear",

    // few clouds / partly cloudy
    "101": "weather-few-clouds",
    "102": "weather-few-clouds",
    "103": "weather-few-clouds",
    "151": "weather-few-clouds-night",
    "152": "weather-few-clouds-night",
    "153": "weather-few-clouds-night",

    // overcast
    "104": "weather-overcast",
    "105": "weather-overcast",
    "106": "weather-overcast",
    "107": "weather-overcast",
    "108": "weather-overcast",
    "154": "weather-overcast",
    "155": "weather-overcast",
    "156": "weather-overcast",
    "157": "weather-overcast",
    "158": "weather-overcast",

    // showers / rain
    "300": "weather-showers-scattered",
    "301": "weather-showers",
    "305": "weather-showers",
    "306": "weather-showers",
    "307": "weather-showers",
    "308": "weather-showers",
    "309": "weather-showers",
    "310": "weather-showers",
    "311": "weather-showers",
    "312": "weather-showers",
    "313": "weather-showers",
    "314": "weather-showers",
    "315": "weather-showers",
    "316": "weather-showers",
    "317": "weather-showers",
    "318": "weather-showers",
    "350": "weather-showers-scattered",
    "351": "weather-showers",
    "399": "weather-showers",

    // thunderstorms / hail
    "302": "weather-storm",
    "303": "weather-storm",
    "304": "weather-storm",

    // snow
    "400": "weather-snow",
    "401": "weather-snow",
    "402": "weather-snow",
    "403": "weather-snow",
    "404": "weather-snow",
    "405": "weather-snow",
    "406": "weather-snow",
    "407": "weather-snow",
    "408": "weather-snow",
    "409": "weather-snow",
    "410": "weather-snow",
    "456": "weather-snow",
    "457": "weather-snow",
    "499": "weather-snow",

    // fog / haze / dust
    "500": "weather-fog",
    "501": "weather-fog",
    "502": "weather-fog",
    "503": "weather-fog",
    "504": "weather-fog",
    "507": "weather-fog",
    "508": "weather-fog",
    "509": "weather-fog",
    "510": "weather-fog",
    "511": "weather-fog",
    "512": "weather-fog",
    "513": "weather-fog",
    "514": "weather-fog",
    "515": "weather-fog"
};

function nameFor(code) {
    var key = String(code === undefined || code === null ? "" : code);
    return MAP[key] || "";
}
