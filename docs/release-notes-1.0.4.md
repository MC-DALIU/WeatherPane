## English

Patch release fixing the 24-hour strip.

- "Now" is a separate cell fed by the current observation, and every hourly cell keeps its real clock label.
  Previously the first hourly row (the next full hour) was relabelled "now", so at 10:27 the strip went
  from "now" straight to 12:00 and the 11:00 reading was lost.
- Hours that already passed are skipped.
- The logic is a unit-tested pure function in format.js.

## 中文

修正 24 小时条的补丁版本。

- 「现在」由实时观测单独成格，后续每小时保留真实整点标注。
  之前第一个整点被改写成「现在」，10:27 时看上去就像直接跳到 12:00，11:00 那一格丢了。
- 已经过去的整点会被跳过。
- 逻辑抽成 format.js 的纯函数并带单测。
