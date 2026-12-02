#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 mcdaliu
# SPDX-License-Identifier: GPL-3.0-or-later
"""Minimal stand-in for the QWeather API, for offline development.

Serves the five endpoints the applet uses, with QWeather-shaped payloads:

    /weather/v1/current/{lat}/{lon}
    /weather/v1/hourly/{lat}/{lon}
    /weather/v1/daily/{lat}/{lon}
    /airquality/v1/current/{lat}/{lon}
    /weatheralert/v1/current/{lat}/{lon}
    /geo/v2/city/lookup?location=...

Usage:
    python3 scripts/mock-api.py --port 8899
    python3 scripts/mock-api.py --port 8899 --fail 401        # auth failure
    python3 scripts/mock-api.py --port 8899 --fail invalid-host

Then point the applet at API Host "http://127.0.0.1:8899" (the client keeps the
http:// scheme so local mock traffic never needs TLS) with any non-empty key.
"""

import argparse
import datetime as dt
import json
import re
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs

CONDITIONS = [
    ("100", "晴"), ("101", "多云"), ("104", "阴"), ("300", "阵雨"),
    ("305", "小雨"), ("306", "中雨"), ("400", "小雪"), ("501", "雾"),
]

AQI_INDEXES = [
    {
        "code": "us-epa", "name": "US EPA", "aqi": 34, "aqiDisplay": "34",
        "level": "1", "category": "Good",
        "color": {"red": 0.0, "green": 0.9, "blue": 0.3, "alpha": 1.0},
    },
    {
        "code": "cn-mee", "name": "AQI (CN)", "aqi": 62, "aqiDisplay": "62",
        "level": "2", "category": "良",
        "color": {"red": 1.0, "green": 0.83, "blue": 0.14, "alpha": 1.0},
        "primaryPollutant": {"code": "pm2p5", "name": "PM2.5", "fullName": "细颗粒物"},
        "health": {
            "effect": "空气质量可接受，但某些污染物可能对极少数异常敏感人群健康有较弱影响。",
            "advice": {
                "generalPopulation": "各类人群可正常活动。",
                "sensitivePopulation": "极少数异常敏感人群应减少户外活动。",
            },
        },
    },
]

POLLUTANTS = [
    {"code": "pm2p5", "concentration": {"value": 14, "unit": "μg/m³"}},
    {"code": "pm10", "concentration": {"value": 28, "unit": "μg/m³"}},
    {"code": "o3", "concentration": {"value": 71, "unit": "μg/m³"}},
    {"code": "no2", "concentration": {"value": 12, "unit": "μg/m³"}},
    {"code": "so2", "concentration": {"value": 3, "unit": "μg/m³"}},
    {"code": "co", "concentration": {"value": 0.4, "unit": "mg/m³"}},
]

LOCATIONS = [
    {"name": "北京", "id": "101010100", "lat": "39.90499", "lon": "116.40529",
     "adm2": "北京", "adm1": "北京市", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "10"},
    {"name": "杭州", "id": "101210101", "lat": "30.28746", "lon": "120.15357",
     "adm2": "杭州", "adm1": "浙江省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "10"},
    {"name": "上海", "id": "101020100", "lat": "31.23171", "lon": "121.47264",
     "adm2": "上海", "adm1": "上海市", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "10"},
    {"name": "成都", "id": "101270101", "lat": "30.66755", "lon": "104.06614",
     "adm2": "成都", "adm1": "四川省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "10"},
    {"name": "龙泉驿", "id": "101270102", "lat": "30.56143", "lon": "104.27463",
     "adm2": "成都", "adm1": "四川省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "20"},
    {"name": "新都", "id": "101270103", "lat": "30.82350", "lon": "104.15870",
     "adm2": "成都", "adm1": "四川省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "30"},
    {"name": "温江", "id": "101270104", "lat": "30.68209", "lon": "103.85519",
     "adm2": "成都", "adm1": "四川省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "30"},
    {"name": "金堂", "id": "101270105", "lat": "30.86201", "lon": "104.41195",
     "adm2": "成都", "adm1": "四川省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "30"},
    {"name": "双流", "id": "101270106", "lat": "30.57447", "lon": "103.92378",
     "adm2": "成都", "adm1": "四川省", "country": "中国", "tz": "Asia/Shanghai",
     "utcOffset": "+08:00", "isDst": "0", "type": "city", "rank": "30"},
    {"name": "London", "id": "1000001", "lat": "51.50735", "lon": "-0.12776",
     "adm2": "London", "adm1": "England", "country": "United Kingdom",
     "tz": "Europe/London", "utcOffset": "+00:00", "isDst": "0", "type": "city",
     "rank": "10"},
]

ERRLABEL = {
    "400": (400, "invalid-parameters", "Invalid Parameters", "Invalid parameters, please check your request."),
    "401": (401, "unauthorized", "Unauthorized", "Authentication failed."),
    "403": (403, "invalid-host", "Invalid host", "The API host does not match the credential."),
    "404": (404, "not-found", "Not Found", "The requested path does not exist."),
    "429": (429, "too-many-requests", "Too Many Requests", "QPM limit exceeded."),
}


def iso(moment: dt.datetime) -> str:
    return moment.strftime("%Y-%m-%dT%H:%MZ")


def build_current(now: dt.datetime) -> dict:
    return {
        "metadata": {"tag": "mock", "attributions": ["https://developer.qweather.com/attribution.html"]},
        "validTime": iso(now),
        "condition": {"text": "多云", "code": "101"},
        "temperature": {"value": 21.4, "unit": "°C"},
        "feelsLike": {"value": 20.9, "unit": "°C"},
        "humidity": 0.58,
        "wind": {"direction": {"degree": 135, "compass": "se"},
                 "speed": {"value": 3.2, "unit": "m/s"}, "scale": 2},
        "windGust": {"value": 5.8, "unit": "m/s"},
        "precipitation": {"amount": {"value": 0, "unit": "mm"},
                          "intensity": {"value": 0, "unit": "mm/h"}, "type": "none"},
        "pressure": {"value": 1012.4, "unit": "hPa"},
        "visibility": {"value": 24000, "unit": "m"},
        "dewPoint": {"value": 11.2, "unit": "°C"},
        "cloudCover": 0.42,
        "uvIndex": 4,
    }


def build_hourly(now: dt.datetime, hours: int) -> dict:
    rows = []
    base = now.replace(minute=0, second=0, microsecond=0)
    for i in range(hours):
        code, text = CONDITIONS[i % len(CONDITIONS)]
        rows.append({
            "forecastTime": iso(base + dt.timedelta(hours=i)),
            "condition": {"text": text, "code": code},
            "temperature": {"value": 18 + 4 * (i % 6) / 2, "unit": "°C"},
            "feelsLike": {"value": 17 + 4 * (i % 6) / 2, "unit": "°C"},
            "humidity": 0.4 + 0.02 * (i % 10),
            "wind": {"direction": {"degree": 180, "compass": "s"},
                     "speed": {"value": 2.4, "unit": "m/s"}, "scale": 2},
            "precipitation": {"amount": {"value": 0, "unit": "mm"},
                              "probability": round((i % 7) / 10, 2), "type": "none"},
            "pressure": {"value": 1010, "unit": "hPa"},
            "visibility": {"value": 20000, "unit": "m"},
            "dewPoint": {"value": 9.5, "unit": "°C"},
            "cloudCover": 0.3,
            "uvIndex": max(0, 6 - abs(12 - (base + dt.timedelta(hours=i)).hour)),
        })
    return {"metadata": {"tag": "mock"}, "hours": rows}


def build_daily(now: dt.datetime, days: int) -> dict:
    rows = []
    # The real API anchors a forecast day at the location's local midnight; the
    # mock city is Asia/Shanghai (UTC+8), so shift 8h back for the UTC instant.
    local_now = now + dt.timedelta(hours=8)
    midnight = local_now.replace(hour=0, minute=0, second=0, microsecond=0) - dt.timedelta(hours=8)
    for i in range(days):
        code, text = CONDITIONS[(i * 3) % len(CONDITIONS)]
        night_code, night_text = CONDITIONS[(i * 3 + 5) % len(CONDITIONS)]
        start = midnight + dt.timedelta(days=i)
        rows.append({
            "forecastStartTime": iso(start),
            "forecastEndTime": iso(start + dt.timedelta(days=1)),
            "astro": {
                "sunrise": iso(start + dt.timedelta(hours=6, minutes=42)),
                "sunset": iso(start + dt.timedelta(hours=10, minutes=18)),
                "moonrise": iso(start + dt.timedelta(hours=13, minutes=5)),
                "moonset": iso(start + dt.timedelta(hours=2, minutes=30)),
                "moonPhase": ["new-moon", "waxing-crescent", "first-quarter",
                              "waxing-gibbous", "full-moon", "waning-gibbous",
                              "last-quarter", "waning-crescent"][i % 8],
            },
            "temperatureMax": {"value": 24.5 + i, "unit": "°C"},
            "temperatureMin": {"value": 13.2 + i * 0.5, "unit": "°C"},
            "temperatureAvg": {"value": 18.4 + i * 0.7, "unit": "°C"},
            "uvIndexMax": 5,
            "daytime": {
                "forecastStartTime": iso(start + dt.timedelta(hours=7)),
                "forecastEndTime": iso(start + dt.timedelta(hours=19)),
                "condition": {"text": text, "code": code},
                "temperatureMax": {"value": 24.5 + i, "unit": "°C"},
                "temperatureMin": {"value": 15.1 + i, "unit": "°C"},
                "humidity": 0.5,
                "wind": {"direction": {"degree": 90, "compass": "e"},
                         "speed": {"value": 3.1, "unit": "m/s"}, "scale": 2},
                "windGustMax": {"value": 6.2, "unit": "m/s"},
                "precipitation": {"amount": {"value": 0.4 * i, "unit": "mm"},
                                  "probability": round(0.1 * i, 2), "type": "rain"},
                "cloudCover": 0.4,
            },
            "nighttime": {
                "forecastStartTime": iso(start + dt.timedelta(hours=19)),
                "forecastEndTime": iso(start + dt.timedelta(hours=31)),
                "condition": {"text": night_text, "code": night_code},
                "temperatureMax": {"value": 20.0 + i, "unit": "°C"},
                "temperatureMin": {"value": 13.2 + i * 0.5, "unit": "°C"},
                "humidity": 0.62,
                "wind": {"direction": {"degree": 200, "compass": "ssw"},
                         "speed": {"value": 2.0, "unit": "m/s"}, "scale": 1},
                "precipitation": {"amount": {"value": 0, "unit": "mm"},
                                  "probability": 0.05, "type": "none"},
                "cloudCover": 0.3,
            },
        })
    return {"metadata": {"tag": "mock"}, "days": rows}


def build_alerts(now: dt.datetime) -> dict:
    return {
        "metadata": {"tag": "mock"},
        "alerts": [{
            "id": "mock-alert-1",
            "senderName": "北京市气象台",
            "issuedTime": iso(now - dt.timedelta(hours=1)),
            "messageType": {"code": "alert"},
            "eventType": {"name": "大风", "code": "1006"},
            "urgency": "expected",
            "severity": "moderate",
            "certainty": "likely",
            "icon": "1006",
            "color": {"code": "blue", "red": 0.2, "green": 0.45, "blue": 0.85, "alpha": 1.0},
            "effectiveTime": iso(now - dt.timedelta(hours=1)),
            "onsetTime": iso(now),
            "expireTime": iso(now + dt.timedelta(hours=8)),
            "headline": "北京市气象台发布大风蓝色预警",
            "description": "预计未来 8 小时内阵风可达 7 级，请注意防范。",
            "instruction": "关好门窗，加固围板、棚架等易被风吹动的搭建物。",
        }],
    }


class Handler(BaseHTTPRequestHandler):
    server_version = "MockQWeather/1.0"

    # Request log, so tests can assert which URLs the applet actually asked for.
    requests_seen: list = []

    def log_message(self, fmt, *args):  # quieter tests
        sys.stderr.write("[mock] %s\n" % (fmt % args))

    def _json(self, status: int, payload: dict):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _problem(self, label: str):
        status, slug, title, detail = ERRLABEL[label]
        body = json.dumps({
            "error": {
                "status": status,
                "type": f"https://dev.qweather.com/docs/resource/error-code/#{slug}",
                "title": title,
                "detail": detail,
            }
        }).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/problem+json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path
        query = parse_qs(parsed.query)
        now = dt.datetime.now(dt.timezone.utc).replace(tzinfo=None)

        if path == "/__requests":
            self._json(200, {"requests": list(Handler.requests_seen)})
            return
        if path == "/__reset":
            Handler.requests_seen.clear()
            self._json(200, {"ok": True})
            return

        Handler.requests_seen.append(self.path)

        if self.server.force_fail:
            self._problem(self.server.force_fail)
            return

        key = self.headers.get("X-QW-Api-Key") or query.get("key", [""])[0]
        if not key:
            self._problem("401")
            return

        if path == "/geo/v2/city/lookup":
            needle = query.get("location", [""])[0].strip()
            hits = [loc for loc in LOCATIONS if needle and (needle in loc["name"] or needle in loc["adm1"])]
            if not needle:
                self._problem("400")
                return
            self._json(200, {"code": "200", "location": hits or LOCATIONS[:1]})
            return

        m = re.match(r"^/(weather|airquality)/v1/(current|hourly|daily)/([-\d.]+)/([-\d.]+)$", path)
        m2 = re.match(r"^/weatheralert/v1/current/([-\d.]+)/([-\d.]+)$", path)
        if m:
            service, kind, lat, lon = m.groups()
            if service == "airquality":
                self._json(200, {"metadata": {"tag": "mock"},
                                 "indexes": AQI_INDEXES,
                                 "pollutants": POLLUTANTS})
                return
            if kind == "current":
                self._json(200, build_current(now))
            elif kind == "hourly":
                hours = int(query.get("hours", ["24"])[0])
                self._json(200, build_hourly(now, max(1, min(240, hours))))
            else:
                days = int(query.get("days", ["7"])[0])
                self._json(200, build_daily(now, max(1, min(10, days))))
            return
        if m2:
            self._json(200, build_alerts(now))
            return
        self._problem("404")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8899)
    parser.add_argument("--bind", default="127.0.0.1")
    parser.add_argument("--fail", default="", choices=["", *ERRLABEL.keys()],
                        help="force every request to fail with this status")
    args = parser.parse_args()

    server = ThreadingHTTPServer((args.bind, args.port), Handler)
    server.force_fail = args.fail
    print(f"mock QWeather API on http://{args.bind}:{args.port}"
          f"{' (failing with ' + args.fail + ')' if args.fail else ''}", file=sys.stderr)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
