# Release notes · 1.0.0

## English

The first public release of WeatherPane, a weather widget for KDE Plasma 6.

### Features

- **Panel**: weather icon and current temperature, stacked automatically on vertical panels; a red dot
  while a weather alert is active; middle click refreshes immediately; hover tooltip with city,
  feels-like, wind, humidity and update time
- **Details popup**: current conditions, weather alerts (severity colouring and validity), air quality
  (AQI), humidity / wind / pressure / visibility / UV index / precipitation, the next 24 hours, the next
  7 days with a temperature range bar, sunrise, sunset and moon phase
- **Settings**: API Host and API KEY (masked field with a reveal toggle), connection test, city search,
  refresh interval, interface language, icon source, per-section switches
- **Four wind direction conventions**: 16-point “west by south”, 16-point “west-south-west”, 8-point
  (“west”), or the raw bearing
- **Three icon sources**: monochrome font (default), system icon theme, custom icon folder — all falling
  back automatically so no icon is ever blank
- **Translations**: Simplified Chinese and English built in, plus support for your own JSON language files
- **Open settings from the popup**, so a widget placed on the desktop does not depend on a context menu

### Install

```bash
kpackagetool6 --type Plasma/Applet --install org.mcdaliu.plasma.weatherpane-1.0.0.tar.gz
# use --upgrade when replacing an older version
# if the panel does not change afterwards: systemctl --user restart plasma-plasmashell.service
```

Then right-click the panel → *Add or Manage Widgets* → search for “WeatherPane / 天气窗”.

### Before first use (free)

1. Create a project and credential at <https://console.qweather.com> (authentication: **API KEY**)
2. Copy **your own API Host** from the console's *Settings* page
   (looks like `abc1234xyz.re.qweatherapi.com`; unique per account, the public hosts are being retired)
3. Copy the API Key from *Project management*
4. Right-click the widget → *Configure WeatherPane*, fill both in, press *Test connection*, then search for
   and select your city

The free tier covers 50 000 requests per month; the default configuration uses about 11 000 per month.

### Known limitations

- Plasma 6 only
- The API key is stored in plain text in Plasma's applet configuration file (normal for Plasma widgets)
- No persistent local cache across restarts; alerts are shown as a red dot and in the popup, without
  system notifications
- Metric units only

### Licence

- Code: GPL-3.0-or-later
- Data: © QWeather, credited at the bottom of the popup as their attribution policy requires
- Icons: only the QWeather Icons v1.8.0 monochrome font ships with the package (icons CC BY 4.0 / font
  MIT). Coloured icons come from the system icon theme or from a folder supplied by the user, and are not
  redistributed here
- This is a third-party open-source component, not an official QWeather product
- This project is AI-generated: requirements, design decisions and acceptance testing were done by a
  human; the code, docs and UI copy were written by an AI coding agent

---

## 中文

KDE Plasma 6 面板天气组件首个公开版本。

### 功能

- **面板**：天气图标 + 当前温度，竖排面板自动改为上下布局；有生效预警时图标显示红点；
  中键单击立即刷新；悬停显示城市、体感、风向、湿度与更新时间
- **详情弹窗**：实时天气、天气预警（分级配色 + 有效期）、空气质量 AQI、湿度/风/气压/能见度/紫外线/
  降水六项指标、未来 24 小时、未来 7 天（含温度区间条）、日出日落与月相
- **设置**：API Host / API KEY（密码框，可临时显示明文）、连接测试、城市搜索、自动刷新间隔、
  界面语言、图标来源、各区块开关
- **风向四种口径**：16 方位（西偏南风）/ 16 方位（西西南风）/ 8 方位 / 原始角度
- **图标三档来源**：单色字体（默认）/ 系统图标主题 / 自定义图标目录，缺失自动回退
- **多语言**：内置简体中文与英文，支持导入自定义语言文件
- **弹窗内可直接打开设置**，桌面组件不必依赖右键菜单

### 安装

```bash
kpackagetool6 --type Plasma/Applet --install org.mcdaliu.plasma.weatherpane-1.0.0.tar.gz
# 替换旧版本时用 --upgrade
# 装完面板无变化：systemctl --user restart plasma-plasmashell.service
```

然后在面板右键 →「添加或管理组件」→ 搜索「天气窗」。

### 使用前准备（免费）

1. 在 <https://console.qweather.com> 创建项目与凭据（认证方式选 **API KEY**）
2. 控制台「设置」页复制**你自己的 API Host**（形如 `abc1234xyz.re.qweatherapi.com`，每账号不同，
   公共地址已停服）
3. 控制台「项目管理」复制 API Key
4. 右键组件 →「配置 天气窗」填好，点「测试连接」→ 搜索并选择城市

免费额度为每月 50000 次请求，本插件默认配置约 11000 次/月。

### 已知限制

- 仅支持 Plasma 6
- API Key 以明文保存在 Plasma 的 applet 配置文件里（Plasma 小组件的通行做法）
- 不做跨重启的本地缓存；预警只做红点与弹窗，不发系统通知
- 仅公制单位

### 许可

- 代码：GPL-3.0-or-later
- 数据：© 和风天气，按其署名要求在弹窗底部标注
- 图标：随包仅含 QWeather Icons v1.8.0 单色字体（CC BY 4.0 / MIT），
  彩色图标通过系统图标主题或用户自有目录提供，不随包分发
- 本项目为第三方开源组件，非和风天气官方产品
- 本项目由 AI 生成：需求、产品取舍与验收由人类负责，代码、文档与界面文案由 AI 编程助手编写
