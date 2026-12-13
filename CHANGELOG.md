# Changelog / 更新日志

<!-- 1.0.1–1.0.5 是仓库内的迭代版本，只打了 tag，没有单独发布 GitHub Release；
     1.0.6 是自 1.0.0 之后第一个对外发布版本，下面按"修复 / 变更 / 文档"汇总。 -->
<!-- 1.0.1–1.0.5 were internal iterations (tagged but never released on GitHub).
     1.0.6 is the first published release since 1.0.0 and rolls all of them up. -->

## 1.0.7

First release published since 1.0.0 — rolls up every fix from 1.0.1–1.0.6.
1.0.0 之后第一个对外发布的版本，汇总了 1.0.1–1.0.6 的全部修复。

### Fixed / 修复

- **The error banner came back after every successful refresh.** `retranslate()` derives the banner from the
  stored error key, and that key was never cleared when a dataset recovered — so one transient failure
  stayed on screen forever, paired with a fresh "just now" timestamp. A recovering dataset now clears its
  error (other datasets that are still broken keep reporting).
  网络横幅在刷新成功后"复活"：`retranslate()` 会用保存的错误键重新生成文案，而这个键在数据恢复后从未被清除。
- **The failure log path threw**: it called an undefined helper, so a real network error could break the
  retry/backoff code. Logging now prints dataset, kind, status and detail.
  失败日志调用了一个不存在的函数，真实出错时会打断退避逻辑。
- **Error banner printed a literal `%1`** instead of the reason: the error argument was written to the
  wrong object, so it stayed empty. A missing translation argument can no longer leak `%1`/`%2`.
  错误横幅把 `%1` 原样显示：错误参数写到了错误的对象上；翻译参数缺失时也不会再残留占位符。
- **"Updated X ago" stayed stale after a refresh**: the relative time is derived and was only recomputed on
  the 30 s heartbeat, so a refresh that had visibly changed the numbers still said "updated 20 min ago".
  刷新后「更新于」不更新：派生文本只在 30 秒心跳时重算，现在成功落地后立即重算。
- **Failure banner now names the dataset** that failed (current / hourly / daily / air quality / alerts) and
  quotes the age of the data it falls back to, so "just now" next to "network unavailable" is no longer
  confusing.
  失败横幅会说明是哪一项数据没更新，并带上当前数据的获取时间。
- **24-hour strip skipped an hour**: the first hourly row (the next full hour) was relabelled "now", so at
  10:27 the strip went from "now" straight to 12:00 and 11:00 disappeared. "Now" is now its own cell built
  from the current observation and every hourly cell keeps its real clock label; past hours are skipped.
  24 小时条少一格：第一个整点被改写成「现在」，10:27 时看起来直接跳到 12:00；现在「现在」用实时观测成格。
- **"Today" range contradicted the 24-hour strip**: the daily high/low cover the whole calendar day
  (a cold front can leave a 25° morning and a 16° afternoon), so today's row now shows the range still
  ahead, with the whole-day range in the tooltip. The header's today high/low uses the same numbers.
  「今天」区间与 24 小时条矛盾：改为显示剩余时段，全天区间放进悬停提示。
- **System icon theme mapping** made light rain look like a downpour (every intensity mapped to
  `weather-showers`). Light rain now uses the sparse `weather-showers-scattered`, and freezing rain, sleet,
  hail and snow showers map to their own theme icons.
  系统图标主题映射：小雨不再用暴雨样式；冻雨/雨夹雪/冰雹/阵雪改用对应图标。
- **English alerts showed the issuer as an identifier** (`Ganzhou_Meteorological_Observatory`); underscores
  are now shown as spaces.
  英文预警的发布单位标识符把下划线显示为空格。

### Changed / 变更

- Failed requests write one journal line with dataset, failure kind and status, so bug reports are
  actionable: `journalctl --user -b | grep weatherpane`.
  请求失败会向 journal 写一行日志（数据集、失败类型、状态码），便于反馈问题。
- Range-bar tooltip distinguishes "rest of today" / "whole day" / "this week".
  区间条悬停文案区分「剩余时段 / 今天全天 / 本周」。

### Docs & tests / 文档与测试

- Documented that desktop themes have no rain-intensity icons, and that alert bodies come from the API in
  the requested language (QWeather only translates some alerts, so an English UI can mix languages).
  文档说明主题图标没有雨量强度、预警正文由接口按 `lang` 返回且只有部分有英文版。
- Test suite grew from 19 to 26 cases: translation placeholders, dataset labels, theme-icon mapping,
  hourly cell labelling, remaining-day range, alert sender formatting, and static guards that fail when a
  component is instantiated without a required property or a file reads `root.*` without owning it.
  测试从 19 项增至 26 项，并新增两类静态检查（漏传组件参数、跨文件误用 `root.*`）。

## 1.0.1 – 1.0.6

Internal iterations, tagged but not released separately. / 仓库内迭代版本（只打了 tag）。

| 版本 | 内容 / Contents |
| --- | --- |
| 1.0.1 | `%1` in the error banner, failing dataset named, journal line, translation placeholder guards |
| 1.0.2 | system icon theme mapping: light rain vs. downpour, freezing rain / sleet / hail / snow showers |
| 1.0.3 | "today" shows the range still ahead instead of the whole calendar day |
| 1.0.4 | 24-hour strip: "now" is the current observation, hourly cells keep their real clock label |
| 1.0.5 | alert issuer identifiers humanised, docs on mixed-language alert bodies |
| 1.0.6 | "updated X ago" recomputed right after a refresh; failure banner quotes the data's age |

## 1.0.0

First public release. / 首个公开发布版本。

### English

- Panel widget: current weather icon and temperature, red dot while an alert is active, middle click to
  refresh, tooltip with city, feels-like, wind, humidity and update time
- Details popup: current conditions, weather alerts, air quality (AQI), humidity / wind / pressure /
  visibility / UV index / precipitation, the next 24 hours, a 7-day forecast with a temperature range bar,
  sunrise, sunset and moon phase
- Settings: API Host and API KEY (masked with a reveal toggle), connection test, GeoAPI city search,
  refresh interval, interface language, per-section switches, icon source
- Four wind direction conventions: 16-point “west by south”, 16-point “west-south-west”, 8-point, degrees
- Three icon sources with automatic fallback: monochrome font, system icon theme, custom folder
- Translations: Simplified Chinese and English built in, user language files via JSON
- Settings button in the popup and in the first-run block (a desktop widget cannot rely on a context menu)
- Engineering: QWeather v1 API with a per-account host; layered refresh with exponential backoff
  (current/alerts 10 min, hourly ≥30 min, AQI ≥60 min, daily ≥180 min); debounced city switch with a
  request-generation guard; pure-JS networking and parsing layer with unit tests, a local fake API,
  QML render previews and a city-switch regression test

### 中文

- 面板小组件：实时天气图标 + 温度，预警时图标角标红点；中键单击立即刷新；
  悬停提示城市、体感、风向、湿度与更新时间
- 详情弹窗：实时天气、生效中的天气预警、空气质量（AQI）、湿度/风/气压/能见度/紫外线/降水六项指标、
  未来 24 小时、未来 7 天预报（含温度区间条）、日出日落与月相
- 设置页：API Host / API KEY（密码框，可临时显示）、连接测试、基于 GeoAPI 的城市搜索、
  自动刷新间隔、界面语言、各区块开关、图标来源
- 风向四种显示口径：16 方位「西偏南风」/ 16 方位「西西南风」/ 8 方位 / 原始角度
- 图标来源三档：单色字体（默认）/ 系统图标主题 / 自定义图标目录，缺失自动回退
- 多语言：内置简体中文与英文，支持导入自定义语言文件（JSON）
- 弹窗内与首启界面都提供设置按钮（桌面组件不能依赖右键菜单）
- 工程：全部走和风天气 v1 接口（每账号独立 API Host）；分层刷新 + 指数退避
  （实时/预警 10 分钟、逐小时 ≥30 分钟、AQI ≥60 分钟、7 天 ≥180 分钟）；
  城市切换防抖 + 请求代次校验；纯 JS 网络/解析层 + 本地假 API + QML 渲染预览 + 城市切换回归测试
