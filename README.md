# WeatherPane · a weather widget for KDE Plasma 6

A panel widget that shows the **current weather** and expands into **details and a 7-day forecast** on click.
Weather data comes from the [QWeather developer API](https://dev.qweather.com/docs/start/) and is authenticated with an **API KEY**.

**English** | [简体中文](README-zh_cn.md)

> **AI-generated project**
>
> Requirements, design trade-offs and acceptance testing were done by a human. The code, documentation and
> UI copy were written by an AI coding agent (DeepSeek Harness) and revised over many iterations.
> The logic layer is unit-tested and the UI was verified on a real Plasma 6 panel, but treat it as
> AI-written software: review before use, and please open an issue if something is off.
>
> 需求、产品取舍与验收由人类负责；代码、文档与界面文案由 AI 编程助手编写并反复修改。

> **Unofficial widget.** This is a third-party open-source component with no affiliation, sponsorship or
> endorsement from QWeather. “QWeather” and “和风天气” are trademarks of their owner; this project only
> mentions them descriptively and calls their public API.

| Panel | Popup |
| --- | --- |
| ![Panel](docs/screenshots/panel.png) | ![Popup](docs/screenshots/popup.png) |

| Settings · Connection & city | Settings · Display |
| --- | --- |
| ![Settings](docs/screenshots/settings.png) | ![Display settings](docs/screenshots/settings-display.png) |

- Applet ID: `org.mcdaliu.plasma.weatherpane`
- Environment: Plasma 6 / KF6 / Qt 6.6+ (developed and verified on Plasma 6.8.2, Qt 6.12)
- Install location: user-level `~/.local/share/plasma/plasmoids/`, **no root required**

---

## Install

```bash
scripts/install.sh
```

Or manually:

```bash
kpackagetool6 --type Plasma/Applet --install package     # first time
kpackagetool6 --type Plasma/Applet --upgrade package     # update
```

Then right-click the panel → *Add or Manage Widgets* → search for “天气窗 / WeatherPane” → drag it onto the panel.
After updating the code of an already-added widget, restart the shell once so the new QML gets loaded:

```bash
systemctl --user restart plasma-plasmashell.service
```

Uninstall:

```bash
scripts/uninstall.sh
```

## Configure

1. Sign in at <https://console.qweather.com> and create a project.
2. Console → *Settings* → copy **your own API Host** (looks like `h2a9cf3mhs.xy.qweatherapi.com`).
   ⚠️ It is **not** `api.qweather.com` — every account gets its own host.
3. Console → *Project management* → select the project → *Create credential* → authentication method **API KEY** → copy the key.
4. Right-click the widget → *Configure WeatherPane*:
   - Enter the API Host and API KEY, press **Test connection**; it should answer “Connected: Partly cloudy 21°C”;
   - Search for your city under *City* and click it (e.g. “Hangzhou”);
   - Pick the refresh interval and language, disable the sections you do not need;
   - Press *Apply*.

Billing: the **first 50 000 requests per month are free**. The default configuration uses roughly
**11 000 requests/month**, see the table below.

## Features

**Panel (compact view)**
- Weather icon + current temperature (vertical panels switch to a stacked layout automatically)
- **Translations**: Simplified Chinese and English built in, switchable in the settings; you can add
  another language by dropping a JSON file into a folder you choose
- Three icon sources (Settings → Display): **monochrome font** (default — follows the text colour,
  stays sharp at any size and distinguishes light / moderate / heavy / torrential rain),
  **system icon theme** (Breeze/Adwaita/Papirus coloured `weather-*` icons), **custom icon folder**
  (put `<code>.png` / `<code>.svg` there, missing codes fall back automatically).
  Note that desktop themes only provide scattered / steady / storm rain, so in theme mode the icon shows
  the weather *type* while the intensity is carried by the text next to it
- All three sources fall back through `<code>.png` → `<code>.svg` → monochrome font, so an icon is never blank
- A red dot appears on the icon while a weather alert is active
- Hover tooltip: city, feels-like, wind, humidity, update time
- Left click → popup with details; middle click → refresh now

**Popup (details)**
- Header: city, update time (“3 min ago”), settings button, manual refresh button (spinner while fetching)
- While unconfigured the popup offers an **Open settings** button, so a desktop widget does not depend on
  the context menu
- Desktop widget: right-clicking it opens no menu (Qt Quick Controls' `Page` swallows the right button).
  Right-click the **desktop**, enter *Edit Mode*, then use the widget's settings button — or simply use
  *Open settings* in the popup
- Current conditions: icon, temperature, condition text, feels-like, today's high/low
- Weather alerts: severity colouring, title, description, issuer, validity (several can be shown).
  The alert text itself comes straight from the API in the language the widget requested; QWeather only
  has English versions for some alerts, so an English UI can show a mix of English and Chinese alerts
- Air quality: AQI badge (coloured by level), category, main pollutant, health advice
- Six metrics: humidity, wind (direction/scale/speed), pressure, visibility, UV index, precipitation
- Next 24 hours: horizontal strip with page buttons, including precipitation probability
- Next 7 days: weekday, icon, condition, precipitation probability, low/high plus a temperature range bar
  (for *today* the bar shows what is still ahead, matching the 24-hour strip; hover for the whole day)
  (grey track spans this week's low…high, the coloured part is that day's range; the week span is printed
  next to the heading and hovering shows the exact numbers; can be disabled in the settings)
- Sunrise, sunset, moon phase
- Data source and icon attribution at the bottom (required by the API terms)

**Settings**
- The API KEY is masked; the eye icon in the field reveals it temporarily
- Content is centred with a maximum width, labels on the left and fields on the right
- The page scrolls by itself, so long city result lists are never clipped by the dialog
- *Test connection* validates the Host/Key pair directly
- Four wind direction conventions: **16-point “west by south”**, **16-point “west-south-west”**
  (meteorological spelling), 8-point (“west”), or the raw bearing (254°)

**Refresh strategy**

| Data | Endpoint | Interval | Requests/day |
| --- | --- | --- | --- |
| Current weather, alerts | `/weather/v1/current/*`, `/weatheralert/v1/current/*` | user setting (default 10 min) | 288 |
| Next 24 hours | `/weather/v1/hourly/*` | ≥30 min | 48 |
| Air quality | `/airquality/v1/current/*` | ≥60 min | 24 |
| Next 7 days | `/weather/v1/daily/*` | ≥180 min | 8 |

- Opening the popup only refetches data that has expired; the refresh button or a middle click forces a full refresh.
- Failures back off exponentially (up to 30 minutes). 401/403/404 stop the auto refresh and show a hint —
  QWeather explicitly warns that replaying failing requests can get an account suspended.

## Translations

Simplified Chinese and English are built in; switch in Settings → Connection & city → *Interface language*.
To add a language, drop a `<code>.json` file into the folder configured there (missing keys fall back
automatically). The file format is documented in [docs/TRANSLATIONS.md](docs/TRANSLATIONS.md).

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| Popup says “Wrong API Host (403)” | The host was set to `api.qweather.com` or the prefix is missing; copy it again from the console's *Settings* page |
| “Invalid API KEY (401)” | Wrong key, a stray space, or the key belongs to a different account than the host |
| “Endpoint not found (404)” | The host contains a path or scheme; only the hostname is needed (`https://` is tolerated) |
| “Network unavailable” | If you need a proxy, configure one for plasmashell, or check the firewall |
| “Too many requests (429)” | Increase the refresh interval and wait for the backoff to expire |
| Wind at 254° reads “west”/“south-west” and differs from another app | Both are correct: rounding to 45° sectors gives “west” (16° from west, 29° from south-west), while the 16-point code `wsw` is spelled “south-west”. Settings → Display → *Wind direction* switches between 16-point (two spellings) / 8-point / degrees |
| Air quality stays empty | The location is outside the AQI coverage (the API answers 400 `data-not-available`, which is treated as “no data” rather than an error) |
| Panel shows “not configured” | No credentials yet — right-click → *Configure* |
| QML changes have no effect | `systemctl --user restart plasma-plasmashell.service` |
| City changed but data is stale | It normally refreshes immediately; if it still happens, open an issue with the request log from the journal |
| The panel icon looks oddly sized | Vertical panels switch to a stacked layout; the icon size follows `Kirigami.Units.gridUnit` |

## Development

No real credentials are needed to work on the widget:

```bash
# Pure logic tests (URL building, error mapping, response normalisation, time zones,
# translation completeness, theme-icon mapping, hourly labelling), 26 tests
node --test tests/

# Everything: logic tests + fake API + city-switch regression test + rendered screenshots
tests/run-tests.sh

# Start the fake API alone (set the API Host to http://127.0.0.1:8899)
python3 scripts/mock-api.py --port 8899
python3 scripts/mock-api.py --port 8899 --fail 401     # simulate an authentication failure
```

Rendering the UI (does not need plasmashell, grabs the window directly):

```bash
QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen \
  qml6 tests/preview-full.qml -- --mode normal --out /tmp/popup.png
```

> `QT_ASSUME_STDERR_HAS_CONSOLE=1` is required for `qml6` to print `console.log` with this Qt version.

Packaging for KDE Store:

```bash
scripts/build.sh    # -> dist/org.mcdaliu.plasma.weatherpane-<version>.tar.gz
```

The icon files are generated — do not edit them by hand:

```bash
python3 scripts/gen-icon-map.py   # font CSS -> code/icons.js (monochrome glyph codepoints)
```

## Repository layout

```
package/                       # installable with kpackagetool6 --install
├── metadata.json
└── contents/
    ├── config/{main.xml,config.qml}     # KConfigXT model + settings categories
    ├── code/
    │   ├── qweather.js                  # networking, error mapping, response normalisation
    │   ├── format.js                    # time zones / wind / relative time (emits translation keys)
    │   ├── icons.js                     # glyph codepoint table (generated)
    │   ├── theme-icons.js               # weather code -> system icon name
    │   └── i18n.js                      # dictionary store and helpers
    ├── translations/{zh_CN,en}.js       # bundled language files
    ├── fonts/qweather-icons.ttf         # monochrome icon font (CC BY 4.0)
    └── ui/
        ├── main.qml                     # PlasmoidItem root
        ├── CompactRepresentation.qml    # panel
        ├── FullRepresentation.qml       # popup
        ├── WeatherProvider.qml          # layered refresh / backoff / derived data
        ├── lib/Translation.qml          # language loading and switching
        ├── config/ConfigGeneral.qml     # credentials + city search + interface language
        ├── config/ConfigDisplay.qml     # icon source + section switches
        └── components/                  # icon, AQI, alerts, 24 h strip, 7-day rows…
scripts/                       # install / uninstall / packaging / glyph map / fake API
tests/                         # Node logic tests + QML render previews
docs/                          # icon licence, translations, release notes
DESIGN.md                      # API contracts and design decisions (including pitfalls)
```

See [DESIGN.md](DESIGN.md) for the API contracts and the reasoning behind the structure.

## Known limitations

- The API KEY is stored in plain text in `~/.config/plasma-org.kde.plasma.desktop-appletsrc`; that is how
  Plasma widgets work in general and is acceptable on a personal machine.
- Plasma 6 only (Plasma 5 has different APIs such as `plasmoid.expanded`).
- No persistent local cache: after plasmashell restarts the first round refetches all five endpoints.
- Alerts are shown as a red dot plus the popup; no system notifications.
- Metric units only (the QWeather v1 API returns metric by default).

## Trademark and disclaimer

- This widget is called “WeatherPane / 天气窗” and is not affiliated with any weather service.
- “QWeather” and “和风天气”, including their logo, are trademarks of their owner. This project does **not**
  use the name as its product name and does **not** use the logo; the name is only mentioned descriptively
  (nominative use) in the context of the public API, and the data source is credited in the UI as their
  [attribution policy](https://dev.qweather.com/docs/terms/attribution/) requires.
- If a rights holder disagrees with anything here, please open an issue and it will be adjusted promptly.

## Licence and credits

- Code: **GPL-3.0-or-later** (see [LICENSE](LICENSE))
- Weather data: © [QWeather](https://www.qweather.com), credited at the bottom of the popup as required by their [attribution policy](https://dev.qweather.com/docs/terms/attribution/)
- Bundled icons: QWeather Icons v1.8.0 monochrome font (icons CC BY 4.0 / font MIT), unmodified
- Coloured icons are **not** bundled: either use the system icon theme (referenced by name only) or your own folder
- Icon details: [docs/ICON-LICENSE.md](docs/ICON-LICENSE.md)
- Translations and custom language files: [docs/TRANSLATIONS.md](docs/TRANSLATIONS.md)
