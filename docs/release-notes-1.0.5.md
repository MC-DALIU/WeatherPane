## English

Minor fix for weather alert display.

- The issuer of an English alert is reported as an identifier (`Ganzhou_Meteorological_Observatory`);
  underscores are now shown as spaces
- Alert bodies come from the API in the requested language. QWeather only has English versions for some
  alerts, so an English UI can show a mix of English and Chinese alerts — that is upstream data, not a
  missing translation in the widget
- The API parameter for this is `lang`; `language` is ignored, which is why both values used to look identical

## 中文

预警显示的细节修正。

- 英文预警的发布单位会以 `Ganzhou_Meteorological_Observatory` 这类标识符返回，现在把下划线显示为空格
- 预警正文由接口按请求语言返回；和风只对部分预警提供英文版，
  所以英文界面可能出现中英混排——这是上游数据，不是插件漏翻
- 该参数名是 `lang`，写成 `language` 会被忽略
