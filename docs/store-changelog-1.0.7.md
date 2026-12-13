## 1.0.7

First release published since 1.0.0 — rolls up every fix made in 1.0.1–1.0.6.

**Fixed**

- The network banner came back after every successful refresh (a stale error was never cleared)
- The failure logging path threw an exception on real network errors
- Error banner printed a literal `%1` instead of the reason
- "Updated X ago" stayed stale right after a refresh
- The failure banner now names the dataset that failed and quotes the age of the data it falls back to
- The 24-hour strip skipped an hour: "now" had replaced the next full hour (10:27 jumped straight to 12:00)
- "Today" contradicted the strip — it now shows the range still ahead, with the whole day in the tooltip
- System icon theme: light rain no longer looks like a downpour; freezing rain, sleet, hail and snow showers
  use their own icons
- English alerts showed the issuer as `Ganzhou_Meteorological_Observatory`; underscores are now spaces

**Changed**

- Failed requests write one line to the journal: `journalctl --user -b | grep weatherpane`
- Range-bar tooltip distinguishes rest-of-today / whole-day / this-week
- Documented that desktop themes have no rain-intensity icons and that the API only translates some alerts

**中文**

自 1.0.0 之后首个发布，汇总 1.0.1–1.0.6 的全部修复。

- 网络横幅在刷新成功后"复活"：过期的错误从未被清除
- 失败日志在真实网络错误时会抛异常
- 错误横幅把 `%1` 原样显示，现在显示具体原因
- 刷新后「更新于」不更新，现在立即重算
- 失败横幅说明是哪一项数据没更新，并带上当前数据的获取时间
- 24 小时条少一格：之前 11:00 被「现在」顶掉，10:27 直接跳到 12:00
- 「今天」区间与 24 小时条矛盾：改为显示剩余时段，全天区间放进悬停提示
- 系统图标主题下小雨不再画成暴雨；冻雨 / 雨夹雪 / 冰雹 / 阵雪使用各自图标
- 英文预警的发布单位不再显示成 `Ganzhou_Meteorological_Observatory` 这类标识符

- 请求失败会写一行 journal 日志：`journalctl --user -b | grep weatherpane`
- 区间条悬停文案区分「剩余时段 / 今天全天 / 本周」
- 文档说明：桌面主题没有雨量强度图标；预警正文由接口按语言返回，只翻译其中一部分
