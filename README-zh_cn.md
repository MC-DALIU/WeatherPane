# 天气窗 WeatherPane · KDE Plasma 6 面板天气插件

**简体中文** | [English](README.md)

任务栏/面板小组件：显示**实时天气**，左键单击展开**详情与未来 7 天预报**。
天气数据来自 [和风天气（QWeather）开发服务](https://dev.qweather.com/docs/start/)，使用 **API KEY** 认证。

> **本项目由 AI 生成**
>
> 需求、产品取舍与验收由人类负责；代码、文档与界面文案由 AI 编程助手（DeepSeek Harness）编写并反复修改。
> 逻辑层有单元测试覆盖，界面在真实 Plasma 6 面板上验证过，但仍可能存在缺陷——请按「AI 编写的开源组件」对待：
> 审阅后再使用，发现问题欢迎开 issue。

> **非官方插件**。本项目是第三方开源组件，与和风天气无隶属、赞助或背书关系；
> 「和风天气」「QWeather」为其所有者的商标，本项目仅以描述性方式提及并调用其公开 API。

| 面板 | 弹窗 |
| --- | --- |
| ![面板](docs/screenshots/panel.png) | ![弹窗](docs/screenshots/popup.png) |

| 设置 · 连接与城市 | 设置 · 显示 |
| --- | --- |
| ![设置](docs/screenshots/settings.png) | ![显示设置](docs/screenshots/settings-display.png) |

- Applet ID：`org.mcdaliu.plasma.weatherpane`
- 环境：Plasma 6 / KF6 / Qt 6.6+（在 Plasma 6.8.2、Qt 6.12 上开发验证）
- 安装：用户级 `~/.local/share/plasma/plasmoids/`，**不需要 root**

---

## 安装

```bash
scripts/install.sh
```

或手动：

```bash
kpackagetool6 --type Plasma/Applet --install package     # 首次
kpackagetool6 --type Plasma/Applet --upgrade package     # 更新
```

然后在面板上右键 →「添加或管理组件」→ 搜索「天气窗」→ 拖到面板。
已经加过组件、又更新过代码时，重启一次 shell 才会加载新代码：

```bash
systemctl --user restart plasma-plasmashell.service
```

卸载：

```bash
scripts/uninstall.sh
```

## 配置

1. 登录 <https://console.qweather.com>，注册/创建项目。
2. 控制台 →「设置」→ 复制你的 **API Host**（形如 `h2a9cf3mhs.xy.qweatherapi.com`）。
   ⚠️ 不是 `api.qweather.com`，每个账号都不一样。
3. 控制台 →「项目管理」→ 选中项目 →「添加凭据」→ 认证方式选 **API KEY** → 复制 Key。
4. 右键面板组件 →「配置 天气窗」：
   - 填 API Host 与 API KEY，点 **测试连接** 应显示「连接成功：多云 21°C」；
   - 在「城市」里搜索并点选你的城市（例如「杭州」）；
   - 设置自动刷新间隔、语言，按需关闭不用的区块；
   - 点「应用」。

计费：每月 **前 50 000 次请求 0 元**。本插件默认配置约 **11 000 次/月**，见下表。

## 功能

**面板（紧凑视图）**
- 天气图标 + 当前温度（竖向面板自动改为上下排列）
- **多语言**：内置中文/English，可在设置里切换；支持把自己的语言文件（JSON）放进一个目录新增语言
- 图标来源三选一（设置 → 显示）：**单色字体**（默认，随文字色、任何尺寸都锐利，
  且能区分小雨/中雨/大雨/暴雨）、**系统图标主题**（Breeze/Adwaita/Papirus 的彩色 weather-* 图标）、
  **自定义图标目录**（放 `<代码>.png` / `<代码>.svg` 即可，缺的自动回退单色）。
  注意：桌面主题只有「阵雨 / 雨 / 雷雨」几种，选主题图标时图标只表达天气类型，
  雨量强度请看图标旁边的文字
- 三种图标来源都按「`<code>.png` → `<code>.svg` → 单色字体」回退，不会出现空白图标
- 有生效中的天气预警时，图标右上角显示红点
- 悬停 tooltip：城市、体感、风向、湿度、更新时间
- 左键单击 → 弹出详情；中键单击 → 立即刷新

**弹窗（详情）**
- 头部：城市、更新时间（N 分钟前）、设置按钮、手动刷新按钮（请求中显示转圈）
- 未配置时弹窗里有「打开设置」按钮，桌上组件不必依赖右键菜单
- 桌面组件：右键它不会弹菜单（Qt Quick Controls 的 Page 会吞掉右键），
  请右键**桌面**进入「编辑模式」后用组件右上角的设置按钮，或直接点弹窗里的「打开设置」
- 实时：图标、温度、天气现象、体感、今日最高/最低
- 天气预警：级别配色、标题、描述、发布单位、有效期（可多张）
  预警正文由接口按其 `lang` 直接返回；和风只对部分预警提供英文版，
  所以英文界面下可能出现"中英混排"
- 空气质量：AQI 徽标（按等级配色）、等级、首要污染物、健康建议
- 六项指标：湿度、风（风向/风力/风速）、气压、能见度、紫外线、降水
- 未来 24 小时横向条（左右翻页按钮，含降水概率）
- 未来 7 天：星期、图标、天气、降水概率、最低/最高气温 + 温度区间条
  （「今天」只用剩余时段，和 24 小时条一致；悬停可看全天区间）
  （灰条全长 = 本周最低～最高温，彩色段 = 当天区间；标题右侧标注本周区间，悬停显示具体温度，
  可在设置里关掉）
- 日出、日落、月相
- 底部标注数据来源「和风天气 QWeather」与图标署名（服务条款要求）

**设置**
- API KEY 以密码形式显示，点输入框右侧的眼睛图标可临时显示明文
- 内容居中且有最大宽度，标签在左、输入框在右（一行约 30px，不再被拉成一条）
- 页面自带滚动条：城市搜索结果再多也不会被对话框裁掉
- 「测试连接」直接验证 Host/Key 是否可用
- 风向有四种显示口径可选：**16 方位「西偏南风」**、**16 方位「西西南风」**（气象标准拼法）、
  8 方位（西风）、原始角度（254°）

**刷新策略**

| 数据 | 端点 | 刷新间隔 | 每天 |
| --- | --- | --- | --- |
| 实时天气、预警 | `/weather/v1/current/*`、`/weatheralert/v1/current/*` | 用户设定（默认 10 分钟） | 288 |
| 未来 24 小时 | `/weather/v1/hourly/*` | ≥30 分钟 | 48 |
| 空气质量 | `/airquality/v1/current/*` | ≥60 分钟 | 24 |
| 未来 7 天 | `/weather/v1/daily/*` | ≥180 分钟 | 8 |

- 打开弹窗时若数据已过期才请求，点「刷新」按钮或中键则强制全量刷新。
- 请求失败按指数退避（最多 30 分钟），401/403/404 直接停止自动刷新并给出提示——和风天气文档明确警告：持续重放错误请求可能被判定滥用而冻结账号。

## 多语言

内置简体中文与 English，设置 → 连接与城市 →「界面语言」切换。
想要别的语言：把一个 `<代码>.json` 放进设置里指定的目录即可（缺失键自动回退），
写法见 [docs/TRANSLATIONS.md](docs/TRANSLATIONS.md)。

## 故障排查

| 现象 | 原因 / 处理 |
| --- | --- |
| 弹窗提示「API Host 不正确（403）」 | Host 填成了 `api.qweather.com`，或复制时少了前缀；去控制台「设置」重新复制 |
| 「API KEY 无效（401）」 | Key 错、含空格，或与 Host 不属于同一账号 |
| 「接口路径不存在（404）」 | Host 里带了路径/协议，只填主机名即可（填 `https://` 也能识别） |
| 「网络不可用」 | 需要代理时请给 plasmashell 设置代理，或检查防火墙 |
| 「请求太频繁（429）」 | 调大刷新间隔，等退避结束 |
| 风向254°(例) 显示西风/西南风与其他软件不一致 | 两种口径都对：按 45° 扇区四舍五入是「西风」（离正西 16°、离西南 29°），按 16 方位代码 `wsw` 会叫「西南风」。设置 → 显示 → 风向显示 里可切换 16 方位（两种拼法）/ 8 方位 / 角度 |
| 空气质量一直为空 | 该地点不在 AQI 覆盖范围（接口返回 400 data-not-available，已按「无数据」处理，不报错） |
| 面板显示「尚未配置」 | 还没填凭据，右键 →「配置」 |
| 改了 QML 但面板行为没变 | `systemctl --user restart plasma-plasmashell.service` |
| 换了城市但数据还是旧的 | 正常情况下切换后立即刷新；若仍复现，请附上 journal 里的请求日志提 issue |
| 面板图标尺寸奇怪 | 竖向面板会自动改为上下布局；图标尺寸跟随 `Kirigami.Units.gridUnit` |

## 开发

不需要真实凭据也能开发：

```bash
# 纯逻辑测试（URL 构造、错误映射、响应归一化、时区换算、翻译完整性、
# 主题图标映射、逐小时标注），26 项
node --test tests/

# 全部：逻辑测试 + 假 API + 切换城市回归测试 + 渲染界面截图
tests/run-tests.sh

# 单独起假 API（插件里把 API Host 填 http://127.0.0.1:8899 即可）
python3 scripts/mock-api.py --port 8899
python3 scripts/mock-api.py --port 8899 --fail 401     # 模拟鉴权失败
```

界面渲染（不依赖 plasmashell，用 `grabWindow` 直接出图）：

```bash
QT_ASSUME_STDERR_HAS_CONSOLE=1 QT_QPA_PLATFORM=offscreen \
  qml6 tests/preview-full.qml -- --mode normal --out /tmp/popup.png
```

> `QT_ASSUME_STDERR_HAS_CONSOLE=1` 是这个 Qt 版本下 qml6 打印 `console.log` 的必要条件。

打包给 KDE Store：

```bash
scripts/build.sh    # -> dist/org.mcdaliu.plasma.weatherpane-<version>.tar.gz
```

图标相关文件都由脚本生成，别手改：

```bash
python3 scripts/gen-icon-map.py   # 字体 CSS -> code/icons.js（单色字形码位）
```



## 目录结构

```
package/                       # 可直接 kpackagetool6 --install 的包
├── metadata.json
└── contents/
    ├── config/{main.xml,config.qml}     # KConfigXT 配置模型 + 设置页签
    ├── code/
    │   ├── qweather.js                  # 网络、错误映射、响应归一化
    │   ├── format.js                    # 时区/风向/相对时间（只产出翻译键）
    │   ├── icons.js                     # 字形码位表（脚本生成）
    │   ├── theme-icons.js               # 天气代码 -> 系统图标名
    │   └── i18n.js                      # 字典存储与小工具
    ├── translations/{zh_CN,en}.js       # 内置语言文件
    ├── fonts/qweather-icons.ttf         # 单色图标字体（CC BY 4.0）
    └── ui/
        ├── main.qml                     # PlasmoidItem 根
        ├── CompactRepresentation.qml    # 面板
        ├── FullRepresentation.qml       # 弹窗
        ├── WeatherProvider.qml          # 分层刷新 / 退避 / 派生数据
        ├── lib/Translation.qml          # 语言加载与切换
        ├── config/ConfigGeneral.qml     # 凭据 + 城市搜索 + 界面语言
        ├── config/ConfigDisplay.qml     # 图标来源 + 区块开关
        └── components/                  # 图标、AQI、预警、24h 条、7 天行…
scripts/                       # 安装/卸载/打包/字形码位生成/假 API
tests/                         # Node 逻辑测试 + QML 渲染预览
docs/                          # 图标许可、多语言、发布说明
DESIGN.md                      # 接口契约与设计决策（含踩坑记录）
```

设计与接口契约细节见 [DESIGN.md](DESIGN.md)。

## 已知限制

- API KEY 以明文保存在 `~/.config/plasma-org.kde.plasma.desktop-appletsrc`；这是 Plasma 小组件的通用做法，个人机器可接受。
- 只支持 Plasma 6（Plasma 5 的 `plasmoid.expanded` 等 API 不同）。
- 不做本地持久缓存：plasmashell 重启后第一轮会重新拉取 5 个端点。
- 预警只做红点 + 弹窗展示，不发系统通知。
- 只支持公制单位（和风天气 v1 默认返回公制）。

## 商标与免责声明

- 本插件名为「天气窗 / WeatherPane」，与任何天气服务商无隶属关系。
- 「和风天气」「QWeather」及其 Logo 是其所有者的商标。本项目**不**使用其名称作为产品名、
  **不**使用其 Logo，仅在其公开 API 的语境下以描述性方式提及（nominative use），
  并按其[署名要求](https://dev.qweather.com/docs/terms/attribution/)在界面中标注数据来源。
- 若权利人认为有不妥之处，请通过仓库 issue 联系，我会立即调整。

## 许可与署名

- 代码：**GPL-3.0-or-later**（见 [LICENSE](LICENSE)）
- 天气数据：© [和风天气 QWeather](https://www.qweather.com)，依据其[署名要求](https://dev.qweather.com/docs/terms/attribution/)在弹窗底部展示
- 随包图标：QWeather Icons v1.8.0 单色字体（图标 CC BY 4.0 / 字体 MIT），未修改
- 彩色图标**不随包分发**：可选「系统图标主题」（只按名字引用）或自备图标目录
- 图标细节：[docs/ICON-LICENSE.md](docs/ICON-LICENSE.md)
- 多语言与自定义语言文件：[docs/TRANSLATIONS.md](docs/TRANSLATIONS.md)
