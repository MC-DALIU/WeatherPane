# Release notes and store copy

Text to paste when publishing. English first, Chinese after. This file is not part of the `.plasmoid`
package.

---

## 1. GitHub repository

```bash
git branch -M main
git remote add origin git@github.com:MC-DALIU/WeatherPane.git
git push -u origin main
git push origin v1.0.6
```

Suggested repository settings:

- **Description**: `[AI-Generated Project] A KDE Plasma taskbar weather widget which sources data from the QWeather API.`
- **Topics**: `kde` `plasma` `plasma6` `plasmoid` `weather` `qweather` `qt6` `qml`
- **License**: detected automatically from `LICENSE` (GPL-3.0)

> 1.0.1–1.0.5 are tagged in the repository but were never published as releases; 1.0.6 is the first
> release since 1.0.0 and its notes roll all of them up. / 1.0.1–1.0.5 只打了 tag，未单独发布；
> 1.0.6 的正文汇总了它们的全部修复。

Release:

```bash
bash scripts/build.sh
```

Then *Drafts a new release* → tag `v1.0.6` → title `WeatherPane 1.0.6` → paste the body from
[docs/release-notes-1.0.6.md](release-notes-1.0.6.md) → attach
`dist/org.mcdaliu.plasma.weatherpane-<version>.tar.gz`.

---

## 2. KDE Store

1. **Add Product** → category **Plasma 6 → Applets**
2. Upload `dist/org.mcdaliu.plasma.weatherpane-<version>.tar.gz`
3. Paste the title, summary and description below

**Title**

```
WeatherPane (天气窗)
```

Put the one-paragraph summary in the store's *Summary* field and the long text in *Description* —
pasting both into the description is what makes the page look like a wall of text.

**Summary (English)**

```
A Plasma 6 panel weather widget: current conditions in the panel, click for details and a 7-day forecast. Data from QWeather, bring your own free API key. Ships with English and Simplified Chinese.
```

**Summary (中文)**

```
Plasma 6 面板天气组件：面板显示实时天气，点击展开详情与未来 7 天预报。数据来自和风天气，需自备免费 API Key。内置中英双语。
```

**Description (English)** — paste the plain-text file
[docs/store-listing-en.txt](store-listing-en.txt)

**Description (中文)** — paste the plain-text file
[docs/store-listing-zh.txt](store-listing-zh.txt)

> The store's description box does **not** render Markdown: `##`, `**bold**`, backticks and
> `<https://…>` autolinks are shown literally (and HTML entities such as `&rarr;` leak through as
> text). Keep the listing in plain text, with quoted labels instead of asterisks, ASCII arrows, and
> bare URLs. That is what the two `.txt` files above contain.

### Changelog tab (Markdown)

The store's *Changelog* field **does** render Markdown (it has an editor toolbar), unlike the Description
field. Paste the body of [docs/store-changelog-1.0.6.md](store-changelog-1.0.6.md) into *Changelog Text*
and set *Changelog Title* to `1.0.6`. Keep it compact: one entry per release, English first then Chinese.

**Screenshot order**: `docs/screenshots/popup.png` → `panel.png` → `settings.png` → `settings-display.png`

---

## 3. Pre-release checklist

```bash
# 1) secrets (only sample values should match)
grep -rn "qweatherapi.com" package/ | grep -v "abcxyz\|api.qweather.com" || true

# 2) build and inspect the archive
bash scripts/build.sh          # fails if tests/, docs/ or scripts/ end up inside
tar -tzf dist/*.tar.gz | sort

# 3) tests
node --test tests/ && tests/run-tests.sh

# 4) install smoke test
kpackagetool6 --type Plasma/Applet --upgrade dist/*.tar.gz
journalctl --user -b --since "1 min ago" | grep -i weatherpane || echo "no errors"
```
