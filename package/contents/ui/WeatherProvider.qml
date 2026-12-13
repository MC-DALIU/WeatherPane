// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import "../code/qweather.js" as QW
import "../code/format.js" as Fmt
import "../code/i18n.js" as I18n

// Non-visual state holder for the applet: owns the network requests, the
// per-dataset TTL cache, the exponential backoff for failing requests and the
// pre-formatted rows the views bind to.
//
// Views only read from here (and never talk to the network themselves), so they
// can be rendered with a mock of this object in tests/preview-*.qml.
Item {
    id: provider
    visible: false
    width: 0
    height: 0

    // ------------------------------------------------------------ configuration
    property string apiHost: ""
    property string apiKey: ""
    property real latitude: 39.92
    property real longitude: 116.41
    property int utcOffsetMinutes: 480
    property string lang: "zh"
    property int refreshMinutes: 10

    // Sections the user disabled are not fetched at all, to save quota.
    property bool fetchHourly: true
    property bool fetchDaily: true
    property bool fetchAqi: true
    property bool fetchAlert: true

    // ------------------------------------------------------------------- state
    property var current: null
    property var hourly: []
    property var daily: []
    property var air: null
    property var alerts: []
    property real updatedAt: 0          // ms since epoch of the last successful fetch
    property bool busy: false
    property string errorText: ""
    // Language switch: retranslate the stored error and rebuild the row labels.
    property int i18nRevision: 0
    property string _errorKey: ""
    property var _errorArg: null
    property string _errorDataset: ""
    // Second line of the banner: which dataset stayed at its previous value.
    property string errorHint: ""

    onI18nRevisionChanged: {
        provider.retranslate();
        provider._rebuild();
    }
    property bool fatal: false          // bad key/host: auto refresh stops until fixed

    readonly property bool configured: apiHost.length > 0 && apiKey.length > 0
    readonly property bool hasData: current !== null
    readonly property var todayRow: daily.length > 0 ? daily[0] : null
    property real nowMs: Date.now()
    property string updatedText: ""

    function setError(key, arg, dataset) {
        provider._errorKey = key || "";
        provider._errorArg = arg === undefined ? null : arg;
        provider._errorDataset = dataset || "";
        provider.retranslate();
    }

    // A dataset that recovers must clear the error it produced. Without this the
    // banner is resurrected by every later retranslate() (which derives errorText
    // from _errorKey), so a single transient failure stuck around forever.
    function clearErrorFor(kind) {
        if (provider._errorKey.length === 0) {
            return;
        }
        if (provider._errorDataset.length > 0 && provider._errorDataset !== kind) {
            return; // another dataset is still broken, keep reporting it
        }
        provider._errorKey = "";
        provider._errorArg = null;
        provider._errorDataset = "";
    }

    function retranslate() {
        // updatedText first: the banner below quotes it, and both are derived
        // from updatedAt / nowMs.
        var age = updatedAt > 0 ? Fmt.ageValue(updatedAt, nowMs) : null;
        updatedText = age ? I18n.t(age.key, age.n) : "";

        errorText = _errorKey.length > 0 ? I18n.t(_errorKey, _errorArg) : "";
        var datasetName = _errorDataset.length > 0 ? I18n.t("dataset." + _errorDataset) : "";
        errorHint = "";
        if (_errorKey.length === 0 || datasetName.length === 0 || !hasData) {
            errorHint = "";
        } else if (updatedText.length > 0) {
            errorHint = I18n.t("popup.failedDatasetAged", datasetName, updatedText);
        } else {
            errorHint = I18n.t("popup.failedDataset", datasetName);
        }
    }

    onNowMsChanged: {
        if (updatedAt > 0) {
            retranslate();
        }
    }
    onUpdatedAtChanged: provider.retranslate()

    // --------------------------------------------------- pre-formatted view data
    property var hourlyRows: []
    property var dailyRows: []
    property string currentTempText: "—"
    property string currentFeelsText: ""
    property string currentRangeText: ""
    property string aqiText: ""
    property string aqiCategory: ""
    property color aqiColor: "transparent"
    property string aqiDetail: ""
    // "12° – 29°": the span the little range bars are drawn against.
    property string weekRangeText: ""
    property var alertRows: []
    property string astroSunrise: ""
    property string astroSunset: ""
    property string astroMoon: ""

    signal refreshed()

    // Keeps relative timestamps honest without any data refetch.
    Timer {
        interval: 60000
        repeat: true
        running: provider.configured
        onTriggered: provider.nowMs = Date.now()
    }

    // ------------------------------------------------------------------ internal
    property var _cache: ({})
    property var _inflight: ({})
    property real _nextAttemptAt: 0
    property int _failedRounds: 0
    property bool _started: false
    property string _configSignature: ""
    // Bumped whenever the cached payloads are thrown away. Responses that belong
    // to an older generation are dropped, so a slow in-flight request can never
    // overwrite fresh data for a different city.
    property int _generation: 0

    Component.onCompleted: {
        _started = true;
        _configSignature = _signature();
        refreshAll();
    }

    // Any of these changing means the cached payloads belong to another
    // location/credential and must be thrown away.
    onApiHostChanged: _configMaybeChanged()
    onApiKeyChanged: _configMaybeChanged()
    onLatitudeChanged: _configMaybeChanged()
    onLongitudeChanged: _configMaybeChanged()
    onUtcOffsetMinutesChanged: _configMaybeChanged()
    onLangChanged: _configMaybeChanged()
    onFetchHourlyChanged: _configMaybeChanged()
    onFetchDailyChanged: _configMaybeChanged()
    onFetchAqiChanged: _configMaybeChanged()
    onFetchAlertChanged: _configMaybeChanged()

    function _signature() {
        return [apiHost, apiKey, latitude, longitude, utcOffsetMinutes, lang,
                fetchHourly, fetchDaily, fetchAqi, fetchAlert].join("|");
    }

    function _configMaybeChanged() {
        if (!_started) {
            return;
        }
        if (_signature() === _configSignature) {
            return;
        }
        // The settings dialog writes one KConfig key at a time, so reacting to
        // every single change would fire requests with a half-updated coordinate
        // pair (new latitude + old longitude). Wait for the burst to settle.
        configDebounce.restart();
    }

    Timer {
        id: configDebounce
        interval: 250
        repeat: false
        onTriggered: {
            if (!provider._started) {
                return;
            }
            if (provider._signature() === provider._configSignature) {
                return;
            }
            provider._configSignature = provider._signature();
            provider.invalidate();
            provider.refreshAll();
        }
    }

    // ---------------------------------------------------------------- scheduling
    Timer {
        // A single heartbeat checks every dataset against its own TTL, so the
        // cheap datasets are fetched far less often than the current conditions.
        interval: 30000
        repeat: true
        running: provider.configured && !provider.fatal
        onTriggered: provider.refresh()
    }

    function ttl(kind) {
        var base = Math.max(1, refreshMinutes) * 60000;
        switch (kind) {
        case "current":
        case "alerts":
            return base;
        case "hourly":
            return Math.max(base, 30 * 60000);
        case "air":
            return Math.max(base, 60 * 60000);
        case "daily":
            return Math.max(base, 180 * 60000);
        default:
            return base;
        }
    }

    // Respects TTLs and the backoff window.
    function refresh() {
        if (!configured || fatal) {
            return;
        }
        if (Date.now() < _nextAttemptAt) {
            return;
        }
        _fetchAll(false);
    }

    // Explicit user action: ignores TTLs, backoff and a previous fatal error.
    function refreshAll() {
        _nextAttemptAt = 0;
        _failedRounds = 0;
        if (fatal) {
            fatal = false;
        }
        errorText = "";
        errorHint = "";
        if (!configured) {
            // Not an error: the applet simply has no credentials yet.
            errorText = "";
            return;
        }
        _fetchAll(true);
    }

    function invalidate() {
        _generation += 1;
        _cache = ({});
        _inflight = ({});
        current = null;
        hourly = [];
        daily = [];
        air = null;
        alerts = [];
        _rebuild();
    }

    // ------------------------------------------------------------------- fetch
    function _fetchAll(force) {
        var host = apiHost;
        if (!QW.baseUrl(host)) {
            provider.setError("error.invalidHost", null, "");
            fatal = true;
            return;
        }
        _fetch("current", QW.currentUrl(host, latitude, longitude, lang), force);
        if (fetchAlert) {
            _fetch("alerts", QW.alertsUrl(host, latitude, longitude, lang), force);
        }
        if (fetchHourly) {
            _fetch("hourly", QW.hourlyUrl(host, latitude, longitude, 24, lang), force);
        }
        if (fetchAqi) {
            _fetch("air", QW.airUrl(host, latitude, longitude, lang), force);
        }
        if (fetchDaily) {
            _fetch("daily", QW.dailyUrl(host, latitude, longitude, 7, lang), force);
        }
    }

    function _fetch(kind, url, force) {
        if (_inflight[kind]) {
            return;
        }
        var cached = _cache[kind];
        if (!force && cached && (Date.now() - cached) < ttl(kind)) {
            return;
        }
        var generation = _generation;
        _inflight[kind] = generation;
        _updateBusy();

        QW.request(apiKey, url, function (err, json) {
            if (provider._inflight[kind] === generation) {
                delete provider._inflight[kind];
            }
            provider._updateBusy();

            // A newer round (different city/credentials) superseded this one.
            if (generation !== provider._generation) {
                return;
            }
            if (err) {
                provider._onError(err, kind);
                return;
            }
            provider._onSuccess(kind, json);
        });
    }

    function _updateBusy() {
        var count = 0;
        for (var k in _inflight) {
            if (_inflight[k]) {
                ++count;
            }
        }
        busy = count > 0;
    }

    function _onSuccess(kind, json) {
        _cache[kind] = Date.now();
        _failedRounds = 0;
        _nextAttemptAt = 0;
        fatal = false;
        provider.clearErrorFor(kind);
        errorText = "";
        errorHint = "";

        switch (kind) {
        case "current":
            current = QW.normalizeCurrent(json);
            break;
        case "hourly":
            hourly = QW.normalizeHourly(json);
            break;
        case "daily":
            daily = QW.normalizeDaily(json);
            break;
        case "air":
            air = QW.normalizeAir(json);
            break;
        case "alerts":
            alerts = QW.normalizeAlerts(json);
            break;
        }

        if (kind === "current") {
            updatedAt = Date.now();
            // updatedText is derived, and nothing else recomputes it until the
            // 30 s heartbeat — that is why the header kept saying "20 min ago"
            // right after a refresh that had visibly updated the numbers.
            provider.retranslate();
        }
        _rebuild();
        refreshed();
    }

    function _onError(err, kind) {
        // A location simply not having this dataset (QWeather answers 400
        // data-not-available, e.g. air quality outside coverage) must not raise
        // a scary banner or stop the other datasets.
        if (err.kind === "http" && err.status === 400 && QW.problemSlug(err) === "data-not-available") {
            _failedRounds = 0;
            return;
        }
        const info = QW.errorInfo(err);
        provider.setError(info ? info.key : "", info ? info.arg : null, kind);
        // One line in the journal is worth a support ticket: it names the exact
        // dataset and failure kind without exposing the key.
        console.warn("weatherpane: request failed [" + (kind || "?") + "]"
                     + " kind=" + (err.kind || "?")
                     + " status=" + (err.status || 0)
                     + " detail=" + (err.detail || ""));
        if (QW.isFatalError(err)) {
            fatal = true;
            return;
        }
        // Exponential backoff; a failing endpoint must never be hammered, the
        // QWeather terms explicitly warn that this looks like an attack.
        _failedRounds = Math.min(_failedRounds + 1, 5);
        var base = Math.max(1, refreshMinutes) * 60000;
        _nextAttemptAt = Date.now() + Math.min(base * Math.pow(2, _failedRounds), 30 * 60000);
    }

    // ------------------------------------------------------------- derived rows
    function _rebuild() {
        var off = utcOffsetMinutes;
        var now = Date.now();

        // Current conditions -------------------------------------------------
        if (current) {
            currentTempText = Fmt.roundTemp(current.temp) + "°";
            currentFeelsText = isNaN(current.feels)
                ? ""
                : I18n.t("popup.feelsLike", Fmt.roundTemp(current.feels) + "°");
        } else {
            currentTempText = "—";
            currentFeelsText = "";
        }


        // Hourly -------------------------------------------------------------
        hourlyRows = Fmt.hourlyCells(hourly, current ? current.temp : NaN,
                                     current ? current.code : "",
                                     off, now, I18n.t("popup.now"));

        // Daily --------------------------------------------------------------
        // "今天" deserves care: the daily endpoint reports the extremes of the
        // whole calendar day, which may already be in the past (a cold front at
        // 09:00 turns a 25° morning into a 16° afternoon). Showing 25° right next
        // to a 24 h strip whose maximum is 16° looks like a bug, so today's row
        // shows what is still ahead and keeps the whole-day range for the tooltip.
        var remaining = Fmt.remainingTodayRange(hourly, current ? current.temp : NaN, off, now);
        var showsRemaining = remaining.count >= 3 && isFinite(remaining.max) && isFinite(remaining.min);

        var display = [];
        var days = [];
        var minAll = Infinity;
        var maxAll = -Infinity;
        for (var d = 0; d < daily.length; ++d) {
            var entry = daily[d];
            var useRemaining = d === 0 && showsRemaining;
            var shownMax = useRemaining ? remaining.max : entry.max;
            var shownMin = useRemaining ? remaining.min : entry.min;
            display.push({
                max: shownMax,
                min: shownMin,
                fullMax: entry.max,
                fullMin: entry.min,
                remaining: useRemaining
            });
            if (!isNaN(shownMin) && shownMin < minAll) {
                minAll = shownMin;
            }
            if (!isNaN(shownMax) && shownMax > maxAll) {
                maxAll = shownMax;
            }
        }
        if (!isFinite(minAll)) {
            minAll = 0;
        }
        if (!isFinite(maxAll)) {
            maxAll = 1;
        }
        var span = Math.max(1, maxAll - minAll);
        for (var j = 0; j < daily.length; ++j) {
            var day = daily[j];
            var shown = display[j];
            days.push({
                label: I18n.t(Fmt.relativeDayKey(day.start, off, now)),
                date: Fmt.shortDate(day.start, off),
                code: day.code,
                text: day.text,
                nightText: day.nightText,
                max: Fmt.roundTemp(shown.max) + "°",
                min: Fmt.roundTemp(shown.min) + "°",
                fullRange: Fmt.roundTemp(shown.fullMin) + "° – " + Fmt.roundTemp(shown.fullMax) + "°",
                remaining: shown.remaining,
                pop: isNaN(day.pop) ? "" : Math.round(day.pop * 100) + "%",
                maxRatio: isNaN(shown.max) ? 0 : (shown.max - minAll) / span,
                minRatio: isNaN(shown.min) ? 0 : (shown.min - minAll) / span,
                wind: isNaN(day.windScale)
                    ? ""
                    : I18n.t("wind.scale", Math.round(day.windScale))
            });
        }
        dailyRows = days;
        currentRangeText = days.length > 0 ? days[0].max + " / " + days[0].min : "";
        weekRangeText = daily.length > 0
            ? Fmt.roundTemp(minAll) + "° – " + Fmt.roundTemp(maxAll) + "°"
            : "";

        // Air quality --------------------------------------------------------
        if (air) {
            aqiText = air.display;
            aqiCategory = air.category;
            aqiColor = Fmt.colorToHex(air.color, "transparent");
            var bits = [];
            if (air.pollutantName) {
                bits.push(I18n.t("popup.pollutant", air.pollutantName));
            }
            if (air.adviceGeneral) {
                bits.push(air.adviceGeneral);
            }
            aqiDetail = bits.join(" · ");
        } else {
            aqiText = "";
            aqiCategory = "";
            aqiColor = "transparent";
            aqiDetail = "";
        }

        // Alerts -------------------------------------------------------------
        var alertItems = [];
        var nowMs = Date.now();
        for (var a = 0; a < alerts.length; ++a) {
            var alert = alerts[a];
            if (alert.expire && Date.parse(alert.expire) < nowMs) {
                continue;
            }
            alertItems.push({
                headline: alert.headline,
                event: alert.event,
                severity: alert.severity,
                color: Fmt.colorToHex(alert.color, "#f0a500"),
                description: alert.description,
                instruction: alert.instruction,
                sender: alert.sender,
                issued: Fmt.clock(alert.issued, off),
                expire: alert.expire ? Fmt.clock(alert.expire, off) : ""
            });
        }
        alertRows = alertItems;

        // Astronomy (already included in the daily payload) --------------------
        if (todayRow) {
            astroSunrise = todayRow.sunrise ? Fmt.clock(todayRow.sunrise, off) : "";
            astroSunset = todayRow.sunset ? Fmt.clock(todayRow.sunset, off) : "";
            astroMoon = I18n.t(Fmt.moonKey(todayRow.moonPhase));
        } else {
            astroSunrise = "";
            astroSunset = "";
            astroMoon = "";
        }
    }
}
