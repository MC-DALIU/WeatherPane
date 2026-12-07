// SPDX-FileCopyrightText: 2026 mcdaliu
// SPDX-License-Identifier: GPL-3.0-or-later
//
// Guards the language files:
//   1. zh_CN and en must expose exactly the same keys (no half-translated UI);
//   2. every t("key") used in the QML must exist in both dictionaries;
//   3. placeholders (%1/%2) must match between languages, otherwise a value
//      silently disappears at runtime.
//
// Run with: node --test tests/

import fs from "node:fs";
import path from "node:path";
import test from "node:test";
import assert from "node:assert/strict";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const PKG = path.join(ROOT, "package", "contents");

function loadDictionary(name) {
    const src = fs.readFileSync(path.join(PKG, "translations", `${name}.js`), "utf8")
        .replace(/^\.pragma library\s*$/m, "");
    // eslint-disable-next-line no-new-func
    return new Function(`${src}\nreturn strings;`)();
}

const zh = loadDictionary("zh_CN");
const en = loadDictionary("en");

function walk(dir, out = []) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
        const full = path.join(dir, entry.name);
        if (entry.isDirectory()) {
            walk(full, out);
        } else if (/\.(qml|js)$/.test(entry.name)) {
            out.push(full);
        }
    }
    return out;
}

function placeholders(text) {
    return [...String(text).matchAll(/%(\d)/g)].map(m => m[1]).sort().join(",");
}

test("zh_CN and en define the same keys", () => {
    const zhKeys = Object.keys(zh).sort();
    const enKeys = Object.keys(en).sort();
    assert.deepEqual(zhKeys.filter(k => !enKeys.includes(k)), [], "keys missing from en.js");
    assert.deepEqual(enKeys.filter(k => !zhKeys.includes(k)), [], "keys missing from zh_CN.js");
    assert.ok(zhKeys.length > 100, "dictionary looks suspiciously small");
});

test("no empty strings and matching placeholders", () => {
    for (const key of Object.keys(zh)) {
        assert.equal(typeof zh[key], "string", `zh ${key} is not a string`);
        assert.ok(zh[key].trim().length > 0, `zh ${key} is empty`);
        assert.equal(placeholders(zh[key]), placeholders(en[key]),
            `placeholder mismatch for ${key}: "${zh[key]}" vs "${en[key]}"`);
    }
});

test("every t(\"key\") used in the applet exists in both dictionaries", () => {
    const used = new Set();
    for (const file of walk(path.join(PKG, "ui"))) {
        const src = fs.readFileSync(file, "utf8");
        for (const m of src.matchAll(/\bt\(\s*"([a-zA-Z0-9_.]+)"/g)) {
            used.add(m[1]);
        }
    }
    // Keys assembled at runtime (e.g. "weekday." + n) are checked below instead.
    const dynamicPrefixes = ["wind.8.", "wind.16.", "wind.16std.", "weekday.",
                             "moon.", "uv.", "precip.", "severity.", "age.", "dataset."];
    const missing = [];
    for (const key of used) {
        if (dynamicPrefixes.some(p => key.startsWith(p)) && !zh[key]) {
            continue; // covered by the prefix test
        }
        if (!zh[key] || !en[key]) {
            missing.push(key);
        }
    }
    assert.deepEqual(missing, [], `unknown translation keys: ${missing.join(", ")}`);
});

test("dynamically built key families are complete", () => {
    const points8 = ["n", "ne", "e", "se", "s", "sw", "w", "nw"];
    const points16 = ["n", "nne", "ne", "ene", "e", "ese", "se", "sse",
                      "s", "ssw", "sw", "wsw", "w", "wnw", "nw", "nnw"];
    for (const p of points8) {
        assert.ok(zh[`wind.8.${p}`], `missing wind.8.${p}`);
    }
    for (const p of points16) {
        assert.ok(zh[`wind.16.${p}`] && en[`wind.16.${p}`], `missing wind.16.${p}`);
        assert.ok(zh[`wind.16std.${p}`] && en[`wind.16std.${p}`], `missing wind.16std.${p}`);
    }
    for (let day = 0; day < 7; ++day) {
        assert.ok(zh[`weekday.${day}`] && en[`weekday.${day}`], `missing weekday.${day}`);
    }
    for (const key of ["wind.still", "wind.variable", "wind.scale"]) {
        assert.ok(zh[key] && en[key], `missing ${key}`);
    }
});

test("components that declare wiring-critical properties actually receive them", () => {
    // Guards the bug where FullRepresentation was instantiated without i18n and
    // every label rendered as an empty string. Same class of mistake applies to
    // the provider / appletItem handles, so all of them are checked statically:
    // QML keeps the default value and stays silent, so nothing shows up in logs.
    const REQUIRED = ["i18n", "provider", "appletItem"];
    const files = walk(path.join(PKG, "ui"));

    // Which component declares which of those properties?
    const declares = new Map(); // componentName -> Set(props)
    for (const file of files) {
        const src = fs.readFileSync(file, "utf8");
        const props = new Set();
        for (const prop of REQUIRED) {
            if (new RegExp(`property var ${prop}\\b`).test(src)) {
                props.add(prop);
            }
        }
        if (props.size > 0) {
            declares.set(path.basename(file, ".qml"), props);
        }
    }
    assert.ok(declares.size >= 3, `expected several components with wiring props, got ${[...declares.keys()]}`);

    const missing = [];
    for (const file of files) {
        const src = fs.readFileSync(file, "utf8");
        for (const [name, props] of declares) {
            const re = new RegExp(`\\b${name}\\s*\\{`, "g");
            for (const hit of src.matchAll(re)) {
                const head = src.slice(hit.index, hit.index + 800).split(/\n\s*\}/)[0];
                for (const prop of props) {
                    if (!new RegExp(`\\b${prop}\\s*:`).test(head)) {
                        missing.push(`${path.relative(ROOT, file)} -> ${name} 缺少 ${prop}:`);
                    }
                }
            }
        }
    }
    assert.deepEqual(missing, [], `instantiated without required properties: ${missing.join(", ")}`);
});

test("dataset labels exist for every dataset the provider can fetch", () => {
    for (const name of ["current", "hourly", "daily", "air", "alerts"]) {
        assert.ok(zh[`dataset.${name}`] && en[`dataset.${name}`], `missing dataset.${name}`);
    }
    assert.ok(zh["popup.failedDataset"].includes("%1"), "popup.failedDataset should name the dataset");
});

test("a missing argument never leaves a %1 in the text", () => {
    const src = fs.readFileSync(path.join(PKG, "code", "i18n.js"), "utf8")
        .replace(/^\.pragma library\s*$/m, "");
    const names = [...src.matchAll(/^function\s+([A-Za-z_$][\w$]*)/gm)].map(m => m[1]);
    // eslint-disable-next-line no-new-func
    const i18n = new Function(`${src}\nreturn { ${names.join(", ")} };`)();
    i18n.install(zh, zh);
    assert.equal(i18n.t("error.network", null), "网络不可用，无法连接和风天气（）");
    assert.ok(!i18n.t("error.network").includes("%1"), "placeholder must not leak when the argument is missing");
    assert.equal(i18n.t("age.minutes", 5), "5 分钟前");
});

test("a file that reads `root.` must declare its own `id: root`", () => {
    // Guards the class of bug where WeatherProvider's error handler wrote to the
    // outer applet's property (root._errorArg) instead of its own, so the value
    // silently stayed null.
    const offenders = [];
    for (const file of walk(path.join(PKG, "ui"))) {
        const src = fs.readFileSync(file, "utf8");
        if (/\broot\./.test(src) && !/^\s*id:\s*root\b/m.test(src)) {
            offenders.push(path.relative(ROOT, file));
        }
    }
    assert.deepEqual(offenders, [], `reads root.* without owning it: ${offenders.join(", ")}`);
});

test("theme icon mapping keeps light and moderate rain distinguishable", () => {
    const src = fs.readFileSync(path.join(PKG, "code", "theme-icons.js"), "utf8")
        .replace(/^\.pragma library\s*$/m, "");
    const nameFor = new Function(`${src}\nreturn nameFor;`)();
    assert.equal(nameFor("305"), "weather-showers-scattered", "light rain must not look like a downpour");
    assert.equal(nameFor("306"), "weather-showers");
    assert.notEqual(nameFor("305"), nameFor("306"));
    assert.equal(nameFor("313"), "weather-freezing-rain");
    assert.equal(nameFor("404"), "weather-snow-rain");
    assert.equal(nameFor("304"), "weather-hail");
    assert.equal(nameFor("999"), "", "unmapped codes must fall back to the font");
    for (const code of ["100", "104", "305", "302", "400", "501"]) {
        assert.match(nameFor(code), /^weather-[a-z-]+$/);
    }
});
