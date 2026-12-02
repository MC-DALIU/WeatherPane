# 天气窗 WeatherPane — 设计定稿

Plasma 6 面板天气小程序（Plasma Applet），显示实时天气，点击展开详情 + 未来 7 天预报。
数据来自 **和风天气 / QWeather** 开发服务，API KEY 认证。

插件名为「天气窗 / WeatherPane」：和风天气只是数据源，不与品牌混同（见 README 的商标与免责声明）。

- Applet ID：`org.mcdaliu.plasma.weatherpane`
- 目标环境：Plasma 6.8 / Qt 6.12 / KF6（本机 Manjaro，`pwd` = 项目根）
- 安装位置：用户级 `~/.local/share/plasma/plasmoids/org.mcdaliu.plasma.weatherpane`

---

## 1. 三条硬约束（决定了插件的整体形态）

1. **按账号独立的 API Host**：和风天气为每个开发者账号分配唯一 Host
   （形如 `h2a9cf3mhs.xy.qweatherapi.com`），Host 本身是身份认证的一部分；
   公共地址 `api.qweather.com` / `devapi.qweather.com` / `geoapi.qweather.com`
   **自 2026 年起逐步停服**。→ 插件必须让用户填自己的 API Host，不能硬编码。
2. **接口为 v1（经纬度走路径参数）**：返回结构是嵌套对象
   （`temperature.value`、`humidity` 为 0–1 小数、`condition.code` 等），
   解析必须按 v1 契约，不能沿用旧版扁平字段。
3. **错误语义是 HTTP 状态码 + RFC 7807 `application/problem+json`**
   （`error.status/type/title/detail/invalidParams`），没有 JSON 体内的 `code:"200"`。
   → 判断成功与否只能看 HTTP 状态码。

## 2. 接口契约（已核对官方文档）

### 2.1 认证（本项目只用 API KEY）

| 方式 | 用法 |
| --- | --- |
| 请求头 | `X-QW-Api-Key: <key>` ← 本项目采用 |
| 查询参数 | `?key=<key>` |

- 不要同时使用多种认证方式。
- JWT（Ed25519）本可支持，但 QML 无原生 Ed25519，收益低，**按用户选择不做**。

### 2.2 端点

所有请求：`https://{apiHost}{path}?{params}`，`path` 中的经纬度最多 2 位小数。

| 用途 | 方法与路径 | 关键查询参数 |
| --- | --- | --- |
| 实时天气 | `GET /weather/v1/current/{lat}/{lon}` | `localTime=true`、`lang` |
| 逐小时 | `GET /weather/v1/hourly/{lat}/{lon}` | `hours`(1–240，默认 24)、`localTime=true`、`lang` |
| 逐日预报 | `GET /weather/v1/daily/{lat}/{lon}` | `days`(1–10，默认 7)、`localTime=true`、`lang` |
| 空气质量 | `GET /airquality/v1/current/{lat}/{lon}` | `lang` |
| 天气预警 | `GET /weatheralert/v1/current/{lat}/{lon}` | `localTime=true`、`lang` |
| 城市搜索 | `GET /geo/v2/city/lookup` | `location=<名称>`、`number`(1–20)、`lang` |

### 2.3 响应字段（用到的部分）

```
current:  metadata{tag,attributions[]} validTime
          condition{text,code} temperature{value,unit} feelsLike{value,unit}
          humidity(0..1) wind{direction{degree,compass},speed{value,unit},scale}
          windGust{value,unit} precipitation{amount{value,unit},intensity{value,unit},type}
          pressure{value,unit} visibility{value,unit} dewPoint{value,unit}
          cloudCover(0..1) uvIndex(0..15)

hourly:   hours[]{forecastTime, condition{text,code}, temperature{value,unit},
                  feelsLike, humidity, wind{...}, windGust, precipitation{amount,intensity,type,probability},
                  pressure, visibility, dewPoint, cloudCover, uvIndex}

daily:    days[]{forecastStartTime, forecastEndTime,
                 astro{sunrise,sunset,moonrise,moonset,moonPhase,...},
                 temperatureMax{value,unit} temperatureMin temperatureAvg, uvIndexMax,
                 daytime{condition{text,code}, temperatureMax,temperatureMin, humidity,
                         wind{...}, windGustMax, precipitation{amount,type,probability}, cloudCover},
                 nighttime{同上}}

air:      indexes[]{code,name,aqi,aqiDisplay,level,category,color{red,green,blue,alpha},
                    primaryPollutant{code,name,fullName},
                    health{effect, advice{generalPopulation,sensitivePopulation}}}
          pollutants[]{code,name,fullName,concentration{value,unit},subIndexes[]}

alerts:   zeroResult(bool) alerts[]{id,senderName,issuedTime,messageType{code},
                 eventType{name,code},urgency,severity,certainty,icon,color{...},
                 effectiveTime,onsetTime,expireTime,headline,description,criteria,
                 responseTypes[],instruction}

geo:      code:"200" location[]{name,id,lat,lon,adm2,adm1,country,tz,utcOffset,isDst,type,rank,fxLink}
```

要点：
- `humidity`/`cloudCover`/`probability` 都是 **0–1 小数**，显示时 ×100。
- 日出日落/月出月落/月相 **已包含在 daily 的 astro 里**，无需单独调用 `/v7/astronomy/*`。
- 时间字符串带时区信息；显示时统一换算到**所选城市的时区**（用 geo lookup 返回的
  `utcOffset`，如 `+08:00`），而不是机器本地时区，否则跨时区城市会显示错时间。

### 2.4 错误

HTTP 4xx/5xx + `application/problem+json`：`error.{status,type,title,detail,invalidParams}`。
需要映射的中文提示：

| 状态 | 含义 | 提示 |
| --- | --- | --- |
| 400 | 参数错误 / 无此地点 / 数据不可用 | 检查城市或参数 |
| 401 | 凭据无效 | API Key 错误 |
| 403 | 额度不足 / 逾期 / 请求限制 / **Host 错误** / 已弃用 | 分别提示；`INVALID HOST` 最常见 |
| 404 | 路径错误 | Host 可能填错（例如把 `https://` 拼进 Host 字段） |
| 429 | QPM 超限 | 退避，不要继续请求 |
| 5xx | 服务故障 | 稍后重试 |

**绝不能放任错误请求持续重放**（官方明确警告可能被判定为滥用而冻结账号）→ 实现指数退避。

### 2.5 配额

按量计费，每月前 **50 000 次请求 0 元**。本插件预算：

| 数据 | 刷新 | 每天请求数 |
| --- | --- | --- |
| current + alerts | 10 分钟 | 288 |
| hourly（24h） | 30 分钟 | 48 |
| daily（7d） | 3 小时 | 8 |
| air | 60 分钟 | 24 |

≈ 370 次/天 ≈ **11k 次/月**，约为免费额度的 22%。手动刷新会强制拉全部 5 个端点。

## 3. 架构

```
package/
├── metadata.json                 # KPlugin 元数据（KPackageStructure=Plasma/Applet）
└── contents/
    ├── config/main.xml           # KConfigXT 配置 schema（cfg_* 键）
    ├── config/config.qml         # 设置对话框的页签列表
    ├── code/
    │   ├── qweather.js           # 纯 JS：URL 构造、XHR、错误映射、响应归一化、TTL 缓存
    │   ├── format.js             # 纯 JS：时区换算、时间/日期格式化、风向、月相、AQI 文案
    │   └── icons.js              # 生成文件：天气代码 → QWeather 图标字体码位
    ├── fonts/qweather-icons.ttf  # QWeather Icons，图标 CC BY 4.0
    └── ui/
        ├── main.qml              # PlasmoidItem 根：compact/full 表示、tooltip、配置绑定
        ├── CompactRepresentation.qml
        ├── FullRepresentation.qml
        ├── WeatherProvider.qml   # 非可视状态机：分层刷新、退避、派生视图数据
        ├── config/ConfigGeneral.qml   # API Host/Key、城市搜索、刷新间隔
        ├── config/ConfigDisplay.qml   # 显示项开关
        └── components/*.qml      # WeatherIcon, DetailCell, AqiCard, AlertRow,
                                  # HourlyStrip, DailyRow, AstroFooter, Attribution
scripts/
├── gen-icon-map.py               # CSS → icons.js
├── install.sh / uninstall.sh     # kpackagetool6
├── build.sh                      # 生成 KDE Store 用的 .plasmoid 压缩包
└── mock-api.py                   # 本地假 API（离线开发/自测）
tests/
├── preview-*.qml                 # 用假数据渲染各视图并截图（grabWindow）
└── test-qweather.mjs             # Node 下跑 qweather.js/format.js 的纯逻辑测试
```

数据流：`Plasmoid.configuration` → `WeatherProvider`（分层 TTL 缓存 + 退避）→
派生只读属性（`hourlyRows`、`dailyRows`、`aqiInfo`、`activeAlerts`）→ 视图。
视图组件只吃普通属性，不直接发请求 → 可在 `tests/` 里用假数据独立渲染截图。

## 4. 配置项（`cfg_*`）

| 键 | 类型 | 默认 | 说明 |
| --- | --- | --- | --- |
| `apiHost` | String | `""` | 用户专属 Host，可粘贴带 `https://` 的形式 |
| `apiKey` | String | `""` | API KEY |
| `locationName` | String | `北京` | 显示用城市名 |
| `locationDetail` | String | `北京市, 中国` | 次级信息（adm1, country） |
| `latitude` / `longitude` | Double | `39.92` / `116.41` | 请求坐标 |
| `utcOffsetMinutes` | Int | `480` | 城市 UTC 偏移，用于时间显示 |
| `refreshMinutes` | Int | `10` | 自动刷新间隔（5–120） |
| `windFormat` | String | `16` | 风向显示：`16`(西偏南风) / `16std`(西西南风) / `8`(西风) / `degree`(254°) |
| `uiLanguage` | String | `auto` | 界面语言：`auto` / `zh_CN` / `en` / 自定义语言代码 |
| `translationDir` | String | `""` | 自定义语言文件目录（`<代码>.json`） |
| `iconSource` | String | `font` | 图标来源：`font`(单色字体) / `theme`(系统图标主题) / `custom`(自定义目录) |
| `customIconDir` | String | `""` | `custom` 模式下的图标目录（`<code>.png` 或 `<code>.svg`） |
| `showTempBar` | Bool | `true` | 7 天列表里的温度区间条 |
| `showCityName` | Bool | `false` | 面板里是否显示城市名 |
| `showAqi` / `showHourly` / `showDaily` / `showAstro` | Bool | `true` | 详情页各区块开关 |
| `notifyOnAlert` | Bool | `true` | 有预警时面板图标角标 |

## 5. 测试策略（本机无 `plasmoidviewer`）

1. **纯逻辑**：`tests/test-qweather.mjs` 用 Node 直接跑 `qweather.js` / `format.js`
   （两者不依赖 Qt 全局），覆盖 URL 构造、Host 归一化、错误映射、归一化解析、时区换算。
2. **UI**：`tests/preview-*.qml` 用假数据实例化 `Compact/FullRepresentation`，
   `grabWindow()` 截图，人工核对排版（不依赖合成器截屏权限）。
3. **端到端**：`scripts/install.sh` 装入用户目录 → 通过
   `qdbus6 org.kde.plasmashell /PlasmaShell evaluateScript` 临时加入面板 → 用假 API/
   真实 API 验证 → 移除。等用户提供真实 Host/Key 后做一次真实联调。

## 6. 署名（强制）

- 天气数据来源 **和风天气 QWeather**：详情页底部必须显示，并链接到
  <https://www.qweather.com>，文案见 <https://dev.qweather.com/docs/terms/attribution/>。
- 图标 **QWeather Icons**（<https://icons.qweather.com>）：CC BY 4.0，About 里署名。

## 7. 待确认事项（遇到时再问）

- `localTime=true` 时返回的时间串是否带城市偏移（待真实凭据联调确认；代码已做兼容：
  有偏移用偏移，无偏移按城市 `utcOffset` 补算）。

---

## 8. 实现记录（Plasma 6 / Qt 6.12 实测踩坑）

这些都是在真机上撞到并确认过的，写下来免得下次再踩。

1. **`expanded` 在 PlasmoidItem 上，不在 `Plasmoid` 附加属性上。**
   `Plasmoid.expanded = ...` 是给 `undefined` 赋值：不报错、不生效，点击面板图标毫无反应。
   `expanded`/`activationTogglesExpanded`/`hideOnWindowDeactivate` 都属于
   `PlasmaQuick::AppletQuickItem`，即 `main.qml` 里 `PlasmoidItem` 的根对象。
   → 紧凑视图通过 `property var appletItem` 拿到根对象，再 `appletItem.expanded = !...`。
   （`Plasmoid.configuration.*`、`Plasmoid.formFactor`、`Plasmoid.location` 是正常的。）

2. **Qt 6.12 不允许「先赋 font 组、再赋 font.bold」。**
   `Property has already been assigned a value`，整份 QML 加载失败。
   要么只用 `font.pointSize` / `font.bold` 这类子属性，要么整体用 `Qt.font({...})`。

3. **`Page` + `ScrollView` 会 `implicitWidth` 绑定循环。**
   `PlasmaExtras.Representation` 是 `T.Page`，其 implicit 尺寸来自 `contentItem.implicitWidth`；
   `ScrollView.contentWidth: availableWidth` 又反向依赖宽度。
   改为 `Flickable`（`contentWidth: width`、`contentHeight: body.implicitHeight`）+ 外部
   `ScrollBar`，并给 Representation 显式 `implicitWidth/implicitHeight`。

4. **`.pragma library` 脚本里可以用 `XMLHttpRequest` 和 `Qt`**（Qt 6 实测）。
   因此网络层能写成纯 JS，同一个文件也能被 Node 直接加载做单元测试。

5. **`qml6` 默认不打印 `console.log`**，需要 `QT_ASSUME_STDERR_HAS_CONSOLE=1`。

6. **升级 plasmoid 后必须重启 plasmashell**：已加载的 QML 组件被缓存在进程里，
   `remove()` + `addWidget()` 不足以加载新代码。

7. **`PlasmaComponents3.ComboBox` 在 FormLayout 里会报 `implicitWidth/implicitHeight`
   绑定循环**——与用法无关（最小复现也有），属该版本 Plasma ComboBox 自身问题，可忽略。

8. **配置页不要再套 `ScrollView`**：小组件配置对话框本身负责滚动，套一层会出双滚动条。

9. **验证弹窗不能用 `spectacle` 截屏**：截图会抢焦点，弹窗随即关闭（表现为"闪一下"）。
   开发期用 `tests/preview-*.qml` 的 `grabWindow` 出图；真机验证用临时
   `root.expanded = true` + `journalctl` 日志确认状态。

10. **`onXChanged` 隐式参数已废弃**：`onExpandedChanged: { if (expanded) ... }` 会打印
    "Injection of parameters into signal handlers is deprecated"，应写成
    `onExpandedChanged: function (isExpanded) { ... }`。

11. **配置是逐键写入的**：设置对话框每 Apply 一次会一个个写 KConfig 键，`latitude` 先变、
    `longitude` 后变。若在每次属性变化时立刻发请求，就会用「新纬度 + 旧经度」查一次，
    两轮响应互相覆盖，最终显示的是旧城市数据（"换城市不刷新"）。
    → 250 ms 防抖合并这一串写入，并用 `_generation` 代次校验丢弃过期响应。

12. **`Image` 的 PNG 缺失会在日志里刷错误**：彩色图标不是每个代码都有，
    由 `code/colored-icons.js` 白名单控制，运行时先查表再设 `source`（默认路径走字体，无需白名单）。

13. **小组件配置对话框不会滚动它的页面**：内容超出高度就直接被裁掉（城市搜索结果消失）。
    页面必须自己带 `Flickable` + `ScrollBar.vertical`。

14. **`Kirigami.FormLayout` 在窄列下会退化成单列**（`wideMode: width >= wideImplicitWidth`），
    标签被压到输入框上方，每行高度翻倍——这就是"元素之间间隔太大"的真正原因。
    内容限宽后必须显式 `wideMode: true`。

15. **图标要按来源分层**：随包分发的只有 CC BY 4.0 的单色字体（任何尺寸都锐利、
    跟随主题文字色，浅/深色主题都不会消失）。彩色需求通过两条不涉及分发素材的路径满足：
    按名字引用桌面图标主题，或由用户指定自己的图标目录。三种来源都必须能回退到单色，
    否则某个天气代码就会渲染成空白。

16. **多语言**：QML 的 `.pragma library` 之间不能互相 import，所以 `format.js`
    只把数字映射成**键**（`wind.16.wsw`、`day.today`），翻译交给调用方；
    字典放在 `translations/*.js`（同步加载）+ 用户 JSON（用 `executable` 数据引擎
    `cat` 读取，QML 读不了任意文件）。语言切换依赖 `revision` 属性触发绑定重算，
    provider 收到 `i18nRevision` 后重跑 `_rebuild()`，否则预格式化好的行仍是旧语言。

## 9. 已完成的验证

| 验证项 | 方式 | 结果 |
| --- | --- | --- |
| URL 构造 / Host 归一化 / 错误映射 / 响应解析 / 时区换算 | `node --test tests/`（14 项） | 通过 |
| 弹窗正常态、错误态、面板、设置页渲染 | `qml6 tests/preview-*.qml` + 截图 | 通过 |
| 城市搜索 + 测试连接 | 设置页对假 API 实际请求 | 通过 |
| 真机加载、配置读写、5 个端点按序请求 | plasmoid 装入面板 + `journalctl` + 假 API 日志 | 通过 |
| 切换城市后刷新（竞态回归测试 tests/test-provider-race.qml） | 假 API 记录请求，断言只有一轮、坐标一致 | 通过 |
| 真机弹窗渲染 | 临时自动展开 + 实体截图 | 通过 |
| 彩色图标 / 单色回退 | 70 个彩色 PNG + 字体字形兜底 | 通过 |
| 设置页可滚动、行距紧凑 | 660×300 矮窗口下 contentH>viewH，滚动条 visible=true | 通过 |
| 点击展开弹窗 | 日志证明点击命中 MouseArea；`root.expanded` 可写且弹窗不会自动关闭 | 通过（根因见第 8 节第 1 条） |

**尚未验证**：真实和风天气凭据下的返回（等用户提供 Host + Key 做一次联调），
主要是确认 `localTime=true` 时时间串是否带城市偏移（代码对两种形式都做了兼容）。
