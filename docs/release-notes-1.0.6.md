## English

Patch release for the "updated X ago" header and the failure banner.

- The header now recomputes the relative time immediately after a successful refresh; before it waited for
  the next 30 s heartbeat, so a refresh that had updated the numbers still showed the old age
- The failure banner quotes the age of the data it falls back to, so "just now" plus "network unavailable"
  is no longer confusing: the banner describes the failed round, the timestamp the last good one

## 中文

修正「更新于」与失败提示的补丁版本。

- 刷新成功后立即重算相对时间（此前要等 30 秒心跳，刚刷新完还显示旧时间）
- 失败横幅带上当前数据的获取时间，避免「刚刚 + 网络不可用」看起来矛盾
