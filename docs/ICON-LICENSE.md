# 图标来源与许可 / Icon sources and licence

本插件随包分发的自有图标素材只有一套单色字体；彩色图标通过引用系统图标主题或读取
用户自有目录实现，**不随包分发任何第三方彩色素材**。

## 1. 随包图标（唯一分发项）

`package/contents/fonts/qweather-icons.ttf`

- 来源：[QWeather Icons](https://icons.qweather.com) v1.8.0
- 许可：图标部分 **CC BY 4.0**（<https://creativecommons.org/licenses/by/4.0/>），
  字体/代码部分 **MIT**
- 本项目未做修改，仅作为字形来源；对应的码位表由 `scripts/gen-icon-map.py` 生成

署名方式：弹窗底部固定展示「图标 QWeather Icons (CC BY 4.0)」并链接到上述站点。

## 2. 系统图标主题（不涉及分发）

用户选择「系统图标主题」时，插件仅按 `weather-*` 名称向当前主题请求图标，
文件名与图形都不进入本仓库或安装包。所用名称限定在 Breeze / Adwaita / Papirus
共同具备的集合内（`weather-clear`、`weather-few-clouds`、`weather-overcast`、
`weather-showers`、`weather-showers-scattered`、`weather-snow`、`weather-fog`、
`weather-storm` 及夜间变体）。映射表见 `package/contents/code/theme-icons.js`。

## 3. 自定义图标目录（用户自备）

用户可在设置里指定一个目录，插件读取其中按天气代码命名的 `<代码>.png` / `<代码>.svg`。
这些文件的版权与许可由用户自行负责，本仓库不包含、也不分发任何此类文件。
缺失的代码自动回退到单色字体。

## 4. 项目代码

GPL-3.0-or-later，见仓库根目录 [LICENSE](../LICENSE)。

## 5. 商标

「和风天气」「QWeather」为其所有者的商标。本项目不使用其名称作为产品名、不使用其 Logo，
仅在描述数据来源时以叙述性方式提及，并按[署名要求](https://dev.qweather.com/docs/terms/attribution/)
在界面中标注数据来源。
