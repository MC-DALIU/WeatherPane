.pragma library
// QWeather condition code -> freedesktop icon name.
//
// Only used when the user picks the "system icon theme" source.
//
// What a desktop theme can and cannot express: Breeze (and Adwaita/Papirus) ship
// clear / few-clouds / clouds / overcast / showers / scattered showers / storm /
// hail / freezing rain / snow / snow-rain / scattered snow / fog / mist. There is
// NO light-vs-heavy rain icon, so intensity has to be approximated:
//   * light rain          -> weather-showers-scattered (few, sparse drops)
//   * moderate..torrential-> weather-showers
// The condition text next to the icon always carries the exact intensity, and the
// monochrome font source (Settings -> Display -> Icon source) has distinct glyphs
// for 小雨 / 中雨 / 大雨 / 暴雨 if that distinction matters.
//
// Codes without a mapping fall back to the bundled mono font, so nothing is blank.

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
    "104": "weather-clouds",
    "105": "weather-overcast",
    "106": "weather-overcast",
    "107": "weather-overcast",
    "108": "weather-overcast",
    "154": "weather-clouds-night",
    "155": "weather-overcast",
    "156": "weather-overcast",
    "157": "weather-overcast",
    "158": "weather-overcast",

    // rain: light gets the sparse "scattered" look so it does not read as a downpour
    "300": "weather-showers-scattered",
    "301": "weather-showers",
    "303": "weather-storm",
    "305": "weather-showers-scattered",
    "306": "weather-showers",
    "307": "weather-showers",
    "308": "weather-showers",
    "309": "weather-showers-scattered",
    "310": "weather-showers",
    "311": "weather-showers",
    "312": "weather-showers",
    "313": "weather-freezing-rain",
    "314": "weather-showers-scattered",
    "315": "weather-showers",
    "316": "weather-showers",
    "317": "weather-showers",
    "318": "weather-showers",
    "350": "weather-showers-scattered",
    "351": "weather-showers",
    "399": "weather-showers",

    // thunderstorms / hail
    "302": "weather-storm",
    "304": "weather-hail",

    // snow
    "400": "weather-snow",
    "401": "weather-snow",
    "402": "weather-snow",
    "403": "weather-snow",
    "404": "weather-snow-rain",
    "405": "weather-snow-rain",
    "406": "weather-snow-rain",
    "407": "weather-snow-scattered",
    "408": "weather-snow",
    "409": "weather-snow",
    "410": "weather-snow",
    "456": "weather-snow-rain",
    "457": "weather-snow-scattered",
    "499": "weather-snow",

    // fog / haze / dust: the theme has no dust icon, mist is the closest
    "500": "weather-mist",
    "501": "weather-fog",
    "502": "weather-mist",
    "503": "weather-mist",
    "504": "weather-mist",
    "507": "weather-mist",
    "508": "weather-mist",
    "509": "weather-fog",
    "510": "weather-fog",
    "511": "weather-mist",
    "512": "weather-mist",
    "513": "weather-mist",
    "514": "weather-fog",
    "515": "weather-mist"
};

function nameFor(code) {
    var key = String(code === undefined || code === null ? "" : code);
    return MAP[key] || "";
}
