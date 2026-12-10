# Changelog / 更新日志

## 1.0.6

Patch release for the "updated X ago" header and the failure banner. / 修正「更新于」与失败提示。

### English

- After a successful refresh the header recomputes the relative time immediately; before, it kept the old
  value until the next 30 s heartbeat, so a refresh that had visibly changed the numbers still showed
  "updated 20 min ago"
- `updatedAt` changes now always retranslate the header
- The failure banner quotes the age of the data it is falling back to
  ("… the values below are from just now"), so "just now" and "network unavailable" no longer look
  contradictory — the banner describes the failed round, the timestamp describes the last good one

### 中文

- 刷新成功后立刻重算「更新于 N 分钟前」；此前要等 30 秒心跳才更新，
  于是刚刷新完、数字明明变了，头部还写着「20 分钟前」
- `updatedAt` 变化时一律重算头部文案
- 失败横幅会带上"当前显示的数据是什么时候拿到的"（例如「下面仍是 刚刚 获取的数据」），
  避免「刚刚 + 网络不可用」看起来自相矛盾——横幅说的是这一轮失败，时间戳说的是上一次成功

## 1.0.5

Minor fix for weather alert display. / 预警显示的细节修正。

### English

- English alert feeds report the issuer as an identifier such as
  `Ganzhou_Meteorological_Observatory`; the underscores are now turned into spaces
- Documented that alert bodies are returned by the API in the requested language and that QWeather only has
  English versions for some alerts, so an English UI can show a mix of English and Chinese

### 中文

- 英文预警把发布单位写成 `Ganzhou_Meteorological_Observatory` 这类标识符，现在会把下划线还原为空格
- 文档说明预警正文由接口按其 `lang` 返回，和风只对部分预警提供英文版，
  因此英文界面下可能出现中英混排

## 1.0.4

Patch release for the 24-hour strip. / 修正 24 小时条的时间标注。

### English

- "Now" is its own cell built from the current observation; every hourly cell keeps its real clock label.
  Before, the first hourly row (the next full hour) was relabelled "now", so at 10:27 the strip jumped from
  "now" straight to 12:00 and the 11:00 reading disappeared
- Hourly rows that are already in the past are skipped
- The cell building is a pure function in `format.js` with a unit test

### 中文

- 「现在」改用实时观测单独成一格，后续每小时保留真实整点标注；
  之前第一个整点（11:00）被改写成「现在」，于是 10:27 看过去就像直接跳到了 12:00
- 已过去的整点会被跳过
- 这段逻辑抽成 `format.js` 的纯函数并补了单测

## 1.0.3

Patch release for the "today" temperature range. / 修正「今天」的温度区间。

### English

- The first row of the 7-day list now shows the range **still ahead today** instead of the whole calendar
  day, so it no longer contradicts the 24-hour strip (a cold front can leave a 25° morning next to a 16°
  afternoon; the strip only contains future hours)
- Hovering the range bar still shows the whole-day range
- The header's "today high / low" uses the same numbers
- The calculation lives in `format.js` as a pure function and is unit-tested

### 中文

- 7 天列表的「今天」改为显示**剩余时段**的区间，不再和 24 小时条自相矛盾
  （冷空气过境时，早上 25°、下午 16°，而 24 小时条只包含未来时段）
- 悬停区间条仍可看到「今天全天」的区间
- 头部的「今日最高/最低」同步使用同一组数值
- 计算抽到 `format.js` 成为纯函数并补充了单测

## 1.0.2

Patch release for the system-icon-theme mapping. / 修正系统图标主题的映射。

### English

- Light rain (小雨) now uses `weather-showers-scattered` instead of the steady-rain icon, so it no longer
  reads as a downpour; moderate rain and above keep `weather-showers`
- Freezing rain, sleet, hail and snow showers now map to their own theme icons
  (`weather-freezing-rain`, `weather-snow-rain`, `weather-hail`, `weather-snow-scattered`)
- Documented the limitation that desktop themes have no rain-intensity icons: in theme mode the icon shows
  the weather type and the intensity is carried by the text next to it
- New test asserting light and moderate rain stay distinguishable in the mapping

### 中文

- 小雨改用 `weather-showers-scattered`（稀疏雨点样式），不再看起来像暴雨；中雨及以上仍用 `weather-showers`
- 冻雨、雨夹雪、冰雹、阵雪改用主题里各自对应的图标
- 文档说明桌面主题没有雨量强度图标：选主题图标时，图标表达类型，强度看旁边的文字
- 新增测试，确保小雨与中雨在映射上可区分

## 1.0.1

Patch release. / 补丁版本。

### English

- Fixed the network error banner printing a literal `%1` instead of the reason: the error argument was
  written to the wrong object, so it stayed empty
- A missing translation argument no longer leaves a `%1` placeholder in the text
- The banner now names the dataset that failed (current conditions, hourly, daily, air quality, alerts)
  and states that the previous values are still shown
- Failed requests log one line to the journal with the dataset, failure kind and status, to make issue
  reports actionable
- New regression tests: translation placeholders, dataset labels, and a guard that a file reading `root.*`
  must declare its own `id: root`

### 中文

- 修复网络错误横幅把 `%1` 原样显示出来的问题：错误参数写到了错误的对象上，导致取到空值
- 翻译参数缺失时不再残留 `%1` 占位符
- 横幅现在会说明是哪一项数据没更新（实时天气 / 未来 24 小时 / 未来 7 天 / 空气质量 / 天气预警），
  并提示下方仍是上一次成功获取的结果
- 请求失败会往 journal 写一行日志（数据集、失败类型、状态码），便于反馈问题
- 新增回归测试：翻译占位符、数据集键完整性、以及"读了 `root.*` 的文件必须自己声明 `id: root`"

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
  request-generation guard; pure-JS networking and parsing layer with 19 unit tests, a local fake API,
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
  城市切换防抖 + 请求代次校验；纯 JS 网络/解析层，19 项单元测试 + 本地假 API + QML 渲染预览 +
  城市切换回归测试
