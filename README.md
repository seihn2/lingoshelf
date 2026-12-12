<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="80">
</p>

# LingoShelf

[简体中文](README_zh.md) · [English](README_en.md) · [Русский](README_RU.md) · [Türkçe](README_tr.md)

LingoShelf 是一款开源的 Android EPUB 外语阅读器，专为结合词典与 AI 精读原版书而设计。无论是读日语小说时打开假名注音，还是看英文书时随手查生词、拆解长难句，都可以在阅读页里顺畅完成。

[下载 Android Beta 6](https://github.com/seihn2/lingoshelf/releases/download/lingoshelf-android-beta.6/LingoShelf-1.15.0-beta.6-android-universal.apk) · [所有版本与校验文件](https://github.com/seihn2/lingoshelf/releases)

<p align="center">
  <img src="docs/images/library.png" alt="书架" width="29%">
  <img src="docs/images/reading.png" alt="阅读页" width="29%">
  <img src="docs/images/lookup.png" alt="查词模拟示例" width="29%">
</p>

右侧查词截图为模拟示例。

## 主要功能

### 沉浸阅读与排版

- 支持导入与阅读 EPUB 电子书，阅读日文书籍时可开启日语假名注音
- 阅读页的样式与字体入口内置 10 款覆盖中、英、日、法文的衬线与无衬线字体，支持离线预览字样并按需下载完整字体
- 统一应用内选择框样式，选项较多的长列表支持直接搜索定位

### 划词翻译与全文对照

- 划词翻译支持按需切换多种目标语言
- 支持全文多语言对照，预译字符预算与上下文字符预算分开配置，便于按章节长度与调用开销灵活调整

### AI 精读与生词积累

- AI 语境查词会结合当前段落给出释义，可直接勾选条目加入生词本，生词本支持按语种筛选
- 内置长难句拆解、短语解析、渐进翻译、前情提要与本书术语记忆，并支持创建自定义 AI 技能
- 支持 OpenAI Responses 接口与可选的 OpenAI TTS 朗读

### 离线词库与可选同步

- 支持按需下载英英、英中、日中、日日、中中五类离线词库，也可导入兼容范围内的本地 MDict 2.x 词库
- 支持可选的 WebDAV 同步

## 安装说明

点击上方直链即可获取当前测试版，也可以前往 [所有版本与校验文件](https://github.com/seihn2/lingoshelf/releases) 找到最新 LingoShelf Android Beta 发布，下载其中以 `-universal.apk` 结尾的文件并核对旁边的 SHA256 校验值。

应用 ID 为 `com.seihn2.lingoshelf`。同签名安装包可直接覆盖更新旧版 LingoShelf，也可与原版 Anx Reader 同时安装，原版 Anx Reader 的书架不会自动迁入。

## 文档与构建

详细配置请阅读 [使用说明](docs/usage.md)，常见问题与反馈指引见 [故障排查](docs/troubleshooting.md) 与 [问题分类](docs/issue-triage.md)，本地构建步骤见 [贡献指南](CONTRIBUTING.md)。

## 隐私与署名

数据流向与许可范围见 [隐私说明](docs/privacy.md) 与 [使用条款](docs/terms.md)。本项目基于 [Anx Reader](https://github.com/Anxcye/anx-reader) 1.15.0 Beta 3 独立维护，非原版官方发布，保留原作者 Anxcye 的 MIT 版权声明及第三方字库、词库原许可证，详见 [LICENSE](LICENSE)。
