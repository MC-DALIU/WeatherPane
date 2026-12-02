.pragma library
// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Tiny dictionary store shared by QML and the pure-JS helpers (format.js,
// qweather.js). Translation.qml installs the active dictionaries here; every
// lookup falls back to the international (English) table and finally to the key
// itself, so a partially translated language file never shows blanks.

var active = {};
var fallback = {};

function install(fallbackDict, activeDict) {
    fallback = fallbackDict || {};
    active = activeDict || {};
}

function t(key, arg1, arg2) {
    var s = active[key];
    if (s === undefined || s === null || s === "") {
        s = fallback[key];
    }
    if (s === undefined || s === null) {
        return key;
    }
    s = String(s);
    if (arg1 !== undefined && arg1 !== null) {
        s = s.replace("%1", arg1);
    }
    if (arg2 !== undefined && arg2 !== null) {
        s = s.replace("%2", arg2);
    }
    return s;
}

function has(key) {
    return active[key] !== undefined || fallback[key] !== undefined;
}
