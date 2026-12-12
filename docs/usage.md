# 使用说明

本文介绍 LingoShelf 在 Android 上的安装更新、阅读页功能、翻译与 AI 配置、离线词库、字体下载以及 WebDAV 同步设置。本项目基于原版 Anx Reader 开发，保留原版署名并采用 MIT 许可。数据流向请同步阅读 [隐私说明](privacy.md)，许可边界见 [使用条款](terms.md)。

## 安装与更新

- 请从 [最新版](https://github.com/seihn2/lingoshelf/releases/latest) 下载通用 Android 安装包，文件名以 `-universal.apk` 结尾。
- 下载后请核对发布页中该文件旁边的 SHA256 校验值
- 应用 ID 为 `com.seihn2.lingoshelf`，后续同签名发布的安装包可直接覆盖更新旧版 LingoShelf
- LingoShelf 可与原版 Anx Reader 共存于同一台设备，原版 Anx Reader 的书架不会自动迁入

## EPUB 阅读页与界面交互

- 支持导入与阅读 EPUB 电子书，阅读日文作品时可在阅读页开启日语假名注音
- 应用内选择框采用统一样式，选项较多的长列表支持直接搜索定位

- 在设置首页可直接点击阅读、翻译、AI 设置或离线词典，顶部支持切换主题。朗读和外观位于第二组，WebDAV 和导入导出可从同步进入。
- 打开底栏生词本后可按语言筛选词条，点击右上角即可打开笔记。在设置的外观页可选择显示或隐藏底栏生词本，隐藏后仍可从设置进入。

<p align="center">
  <img src="images/settings.png" alt="设置" width="30%">
  <img src="images/vocabulary.png" alt="生词本" width="30%">
  <img src="images/notes.png" alt="笔记" width="30%">
</p>

## 翻译与 AI 精读功能

### 划词翻译

- 前往 设置 → 翻译，可设置划词翻译的默认目标语言
- 划词后点击结果顶部的 `+` 可添加多种目标语言，点击语言名即可切换
- 添加的语言只在需要查看时才会发起翻译，不会在划词时一次性翻译全部语种

### 全文翻译

<p align="center">
  <img src="images/context6.png" alt="全文翻译" width="30%">
  <img src="images/reference6.png" alt="AI 参考上下文" width="30%">
  <img src="images/languages6.png" alt="译文语言" width="30%">
</p>

- 全文翻译与划词翻译分开配置，前往 设置 → 翻译 → 全文翻译，在目标栏多选所需语言后点击保存
- 翻译范围可选当前屏幕，或最多提前 600、1000、2400、6000 字，默认为最多提前 1000 字
- 选择 AI 后，可单独选择只发待译原文，或最多参考 480、1200、2400、6000 字，默认为最多参考 1200 字
- 支持自定义翻译提示词
- 同时选择多个目标语种以及增加参考上下文，都会提高发送给 AI 的输入量，可按章节长度与接口费用自行调节

### AI 查词与生词本

- AI 语境查词会结合当前上下文给出释义，词条例句取自原文
- 由于例句来自原文，内容有时会是短语或空白，应用不会额外生成新的例句和翻译
- 查词结果中可直接勾选条目保存到生词本，生词本支持按词条语种筛选

### 其他精读功能与语音朗读

- 内置长难句拆解、短语解析、渐进翻译、前情提要与本书术语记忆，并支持创建自定义 AI 技能
- 前情提要与各类语境功能会附带书中相关文本作为输入
- 语音朗读与 AI 设置分开配置，支持选用 OpenAI TTS，使用时向朗读设置中所选的服务发送待朗读文本

## AI 配置与 API Key 安全

- 在 AI 设置中选择所需服务商协议（支持 OpenAI Responses 等接口），填写接口地址、模型名称以及你自己的 API key
- 模型推理、服务可用性与费用由所选服务商提供并结算。AI 输出内容可能出现错误或遗漏，关键信息请结合原文或词典核实
- 仅在使用 AI 功能时，应用才会将相应的书摘、划词内容、相关文本与提示词发送给你在 AI 设置中配置的服务商。在线翻译与语音朗读分别发送给各自选择的服务
- 请妥善保管个人 API key，不要在公开截图、Issue 或日志中泄露密钥，建议在服务商后台为该密钥设置消费上限

## 离线词库按需下载与本地导入

- 在词库管理中可按需下载英英、英中、日中、日日、中中五类离线词库，资源来自仓库发布页的 `dictionary-packs-v1`
- 支持从本地存储导入 MDict 2.x 词库文件，实际可用性取决于该文件是否在当前兼容范围内

## 阅读页字体与按需下载

<p align="center">
  <img src="images/fonts6.png" alt="阅读推荐" width="30%">
  <img src="images/font-verified6.png" alt="衬线" width="30%">
  <img src="images/fonts-allsans6.png" alt="无衬线" width="30%">
</p>

- 在阅读页依次进入 样式 → 字体 → 下载字体 → 阅读推荐，离线状态下即可先查看字样，选定后点击下载
- 下载完成后不会自动切换当前正文，需返回阅读页的字体列表再选中该字体
- 阅读推荐内置 10 款覆盖日文、中文、英文与法文的衬线与无衬线字体，常见阅读场景可按下面参考选择
  - 日文小说可选 Shippori Mincho，需要看清假名注音或小字时可选 BIZ UDPGothic
  - 简繁中文可选 Noto Serif SC/TC 与 Noto Sans SC/TC
  - 英文与法文可选 Literata、Source Serif 4、Source Sans 3 与 Atkinson Hyperlegible
- 两组风格的主要差异体现在笔画与阅读观感。衬线体（Shippori Mincho、Noto Serif SC/TC、Literata、Source Serif 4）横竖粗细有变化且笔画末端带笔锋，长篇正文阅读时行间引导感更强，视觉更接近纸书印刷。无衬线体（BIZ UDPGothic、Noto Sans SC/TC、Source Sans 3、Atkinson Hyperlegible）笔画粗细更均匀、结构更利落，在小字号、假名注音或需要较高字形辨识度时更清晰
- 下载完整字体文件时会从 Google Fonts GitHub 按需拉取并执行 SHA256 校验，网络异常时自动尝试 jsDelivr
- 查看“更多字体”或切换页面时，应用可能会访问 `fonts.anxcye.com` 加载外部字体列表、字样示例与字体文件

## WebDAV 同步与备份

- WebDAV 为可选功能，可在同步设置中填写自己指定的服务器地址与账号凭据
- WebDAV 同步不包含离线词库和生词本，也不承诺覆盖所有数据类型，重要书籍、生词本与笔记请定期自行备份

遇到配置或使用异常时，可查看 [故障排查](troubleshooting.md) 与 [使用条款](terms.md)。返回 [项目首页](../README.md)。
