# 多语言 / Translations

界面文案全部放在语言文件里，改字、加语言都不需要动 QML。

## 1. 内置语言

| 语言 | 文件 | 说明 |
| --- | --- | --- |
| 简体中文 | `package/contents/translations/zh_CN.js` | 主语言（键的权威来源） |
| English | `package/contents/translations/en.js` | 英文 |

格式是 QML 的 `.pragma library` 脚本：

```js
.pragma library
var strings = {
    "popup.humidity": "湿度",
    "popup.feelsLike": "体感 %1"
};
```

- 一行一个 `"键": "文本"`，**键名不要改**（改键会让其它语言对不上）；
- `%1` / `%2` 是占位符，会被运行时替换成数值或动态内容；
- 想改某句中文/英文的说法，直接改冒号右边的文本即可，改完重启 plasmashell：
  `systemctl --user restart plasma-plasmashell.service`

> 为什么内置语言是 `.js` 而不是 JSON：QML 无法同步读取包内任意文件，
> 用脚本模块可以在启动瞬间同步加载，不依赖外部进程。

## 2. 添加/覆盖语言（JSON）

设置 → 连接与城市 → **语言文件目录** 选一个目录（或手动填路径），目录里放 `<代码>.json`：

```
~/weatherpane-lang/
├── ja.json        # 日文
└── zh_CN.json     # 覆盖内置中文（比如只想改几句措辞）
```

`ja.json` 内容（**纯 JSON**，没有 `.pragma library` 和 `var strings =` 外壳）：

```json
{
  "_name": "日本語",
  "_comment": "只需要写想覆盖的键，缺失的会回退到英文，再回退到中文",
  "popup.humidity": "湿度",
  "popup.wind": "風",
  "popup.sectionDaily": "7日間予報",
  "day.today": "今日",
  "day.tomorrow": "明日",
  "wind.8.w": "西の風"
}
```

然后在「界面语言」里选择该语言代码（`ja`）。

规则：

1. 下划线开头的键（`_name`、`_comment`）是说明，不会被当成文案；
2. 只写想改的键即可，**缺失的依次回退**：你的文件 → 内置该语言（若有）→ 英文 → 键名本身，所以不会出现空白；
3. 占位符要和原文一致（原文有 `%1`，你的译文里也要有）；
4. 文件用 UTF-8 保存；
5. 换语言后无需重启，弹窗下一次打开即生效（面板提示可能需等一次刷新）。

> 内部实现：QML 读不了任意文件，所以用 Plasma 的 `executable` 数据引擎执行
> `cat <目录>/<代码>.json` 读取内容；目录路径里含引号/分号等字符会被拒绝。

## 3. 键的组织方式

| 前缀 | 用途 |
| --- | --- |
| `panel.*` | 面板图标与工具提示 |
| `popup.*` | 详情弹窗 |
| `settings.*` | 设置对话框 |
| `wind.*` | 风向、风力（`wind.8.w`、`wind.16.wsw`、`wind.16std.wsw`、`wind.still`…） |
| `moon.*` / `uv.*` / `precip.*` / `severity.*` | 月相、紫外线、降水类型、预警等级 |
| `day.*` / `weekday.N` / `age.*` | 相对日期（今天/明天/后天、周几）与"多久前" |
| `error.*` | 接口错误（键由 `code/qweather.js` 的 `errorInfo()` 产生） |

代码里生成这些键的位置：

- `code/format.js` —— 只把数字/代码映射成键（纯 JS，可单测）；
- `code/qweather.js` → `errorInfo()` —— 把 HTTP/网络错误映射成 `error.*`；
- `ui/lib/Translation.qml` —— 加载字典、提供 `t(key, a, b)`。

## 4. 校验

新增或修改语言文件后跑一遍测试，会检查：

- 中英两份的键集合是否完全一致；
- 是否有空字符串；
- `%1/%2` 占位符是否两边匹配；
- QML 里出现的每个 `t("…")` 键是否都有定义。

```bash
node --test tests/
```
