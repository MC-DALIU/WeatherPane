# WeatherPane 1.0.7

First release published since 1.0.0. It rolls up every fix made in 1.0.1–1.0.6, which were tagged in the
repository but never published separately.

## Fixed

- **The error banner came back after every successful refresh** — the banner is derived from a stored error
  key that was never cleared when a dataset recovered, so one transient network hiccup stayed on screen
  forever, paired with a fresh "just now" timestamp. A recovering dataset now clears its error, while other
  datasets that are still failing keep reporting.
- **The failure logging path threw an exception** (it called an undefined helper), which could break the
  backoff code on a real network error. It now logs dataset, kind, status and detail.
- **Error banner printed a literal `%1`** instead of the reason — the error argument was written to the
  wrong object, so it stayed empty. A missing translation argument can no longer leak `%1` / `%2` either.
- **"Updated X ago" stayed stale after a refresh** — the relative time is derived and used to be recomputed
  only on the 30-second heartbeat, so a refresh that had visibly changed the numbers still said
  "updated 20 min ago".
- **The failure banner now names the dataset** that failed (current conditions, hourly, daily, air quality,
  alerts) and quotes the age of the data it falls back to, so "just now" next to "network unavailable" is
  no longer confusing: the banner describes the failed round, the timestamp the last good one.
- **The 24-hour strip skipped an hour** — the first hourly row (the next full hour) was relabelled "now",
  so at 10:27 the strip went from "now" straight to 12:00 and the 11:00 reading disappeared. "Now" is now
  its own cell fed by the current observation, every hourly cell keeps its real clock label, and hours
  already in the past are skipped.
- **Today's range contradicted the 24-hour strip** — QWeather's daily high/low cover the whole calendar
  day, so a cold front can leave a 25° morning next to a 16° afternoon. Today's row now shows the range
  still ahead, with the whole-day range in the tooltip; the header's today high/low uses the same numbers.
- **System icon theme: light rain looked like a downpour** — every rain intensity used to map to
  `weather-showers`. Light rain now uses the sparse `weather-showers-scattered`; freezing rain, sleet, hail
  and snow showers map to their own theme icons.
- **English alerts showed the issuer as an identifier** (`Ganzhou_Meteorological_Observatory`) — underscores
  are now shown as spaces.

## Changed

- Failed requests write one line to the journal with dataset, failure kind and status, which makes bug
  reports actionable: `journalctl --user -b | grep weatherpane`.
- The range-bar tooltip distinguishes "rest of today", "whole day" and "this week".
- Desktop themes have no rain-intensity icons and QWeather only translates some alert bodies; both are now
  documented instead of looking like bugs.

## Under the hood

- Unit tests grew from 19 to 26 cases, including translation placeholders, dataset labels, theme-icon
  mapping, hourly cell labelling, remaining-day range and alert sender formatting.
- Two new static guards fail the build when a component is instantiated without a required property, or
  when a file reads `root.*` without owning it — both were real bugs found in this cycle.

---

# 天气窗 WeatherPane 1.0.7

1.0.0 之后第一个对外发布的版本，汇总了 1.0.1–1.0.5 的全部修复（这些版本只打了 tag，没有单独发布）。

## 修复

- **网络横幅在刷新成功后"复活"**：横幅由保存的错误键派生，而数据恢复后这个键从未被清除，
  于是一次偶发网络抖动会永久留在界面上，还配上新的「刚刚」时间。现在数据集恢复即清除自己的错误，
  其他仍在失败的数据集继续报告。
- **失败日志会抛异常**（调用了不存在的函数），真实网络错误时可能打断退避逻辑；现在会完整打印
  数据集、类型、状态码与详情。
- **错误横幅把 `%1` 原样显示**：错误参数写到了错误的对象上，取到空值；翻译参数缺失时也不会再残留占位符。
- **刷新后「更新于」不更新**：相对时间是派生文本，原来只在 30 秒心跳时重算，所以数字明明变了还写着
  「20 分钟前」。
- **失败横幅会说清是哪一项数据没更新**（实时天气 / 未来 24 小时 / 未来 7 天 / 空气质量 / 天气预警），
  并带上当前数据的获取时间——「刚刚」与「网络不可用」不再看起来矛盾：横幅说的是这一轮失败，
  时间戳说的是上一次成功。
- **24 小时条少一格**：第一个整点（如 11:00）被改写成「现在」，10:27 看过去就像直接跳到 12:00。
  现在「现在」由实时观测单独成格，其余每小时保留真实整点，已过去的整点会被跳过。
- **「今天」区间与 24 小时条矛盾**：接口的全天最高/最低包含已经过去的时段（冷空气过境时早上 25°、
  下午 16°）。现在「今天」显示剩余时段的区间，全天区间放进悬停提示，头部数值同步。
- **系统图标主题把小雨画成暴雨**：原先所有雨量强度都映射到 `weather-showers`。现在小雨用稀疏雨点的
  `weather-showers-scattered`，冻雨 / 雨夹雪 / 冰雹 / 阵雪也各自对应到主题里的图标。
- **英文预警的发布单位是标识符**（`Ganzhou_Meteorological_Observatory`），下划线现在显示为空格。

## 变更

- 请求失败会向 journal 写一行日志（数据集、失败类型、状态码），方便排查：
  `journalctl --user -b | grep weatherpane`
- 区间条悬停文案区分「剩余时段 / 今天全天 / 本周」
- 文档补充说明：桌面主题没有雨量强度图标；预警正文由接口按语言返回，和风只翻译其中一部分

## 工程

- 单元测试从 19 项增至 26 项，覆盖翻译占位符、数据集名称、主题图标映射、逐小时格子标注、
  剩余时段区间、预警发布单位格式化等
- 新增两类静态检查：组件实例化时漏传必需属性、文件误用别处的 `root.*`——这两类问题本轮都真实踩过
