## English

Patch release fixing the temperature range shown for today.

- The first row of the 7-day list now shows the range still ahead today, so it no longer contradicts the
  24-hour strip. QWeather's daily high/low cover the whole calendar day, which can include hours that are
  already gone (a cold front leaves a 25° morning next to a 16° afternoon).
- Hovering the range bar still shows the whole-day range.
- The header's today high/low uses the same numbers, and the calculation is a unit-tested pure function.

## 中文

修正「今天」温度区间的补丁版本。

- 7 天列表第一行改为显示今天剩余时段的区间，不再与 24 小时条矛盾
- 悬停区间条仍可看到今天全天的区间
- 头部「今日最高/最低」同步使用同一组数值，计算已抽成带单测的纯函数
