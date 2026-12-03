## English

Patch release fixing the error banner.

- The network error banner printed a literal `%1` instead of the reason (the error argument was written
  to the wrong object)
- A missing translation argument no longer leaves a `%1` placeholder in the text
- The banner now names the dataset that failed and states that the previous values are still shown
- Failed requests write one line to the journal with dataset, failure kind and status
- Added regression tests for translation placeholders, dataset labels and the wiring guard

## 中文

修复错误提示的补丁版本。

- 修复网络错误横幅把 `%1` 原样显示出来（错误参数写到了错误的对象上）
- 翻译参数缺失时不再残留 `%1` 占位符
- 横幅会说明是哪一项数据没更新，并提示下方仍是上一次成功获取的结果
- 请求失败会往 journal 写一行日志（数据集、失败类型、状态码）
- 新增相关回归测试
