<p align="center">
  <img src="docs/images/lingoshelf.png" alt="LingoShelf" width="84">
</p>

<h1 align="center">LingoShelf</h1>

<p align="center">Android 开源外语 EPUB 阅读器，专注划词查词与对照翻译。</p>

<p align="center">
  <strong>简体中文</strong> · <a href="README_en.md">English</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a> · <a href="README_fr.md">Français</a> · <a href="README_es.md">Español</a>
</p>

<p align="center">
  <a href="https://github.com/seihn2/lingoshelf/releases/tag/v1.1"><img alt="Android 1.1" src="https://img.shields.io/badge/Android-1.1-6545C5?style=flat-square"></a>
  <a href="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml"><img alt="Android CI" src="https://github.com/seihn2/lingoshelf/actions/workflows/lingoshelf-android.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/License-MIT-277767?style=flat-square"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk">下载 Android 1.1 安装包</a></strong> ·
  <a href="https://github.com/seihn2/lingoshelf/releases/download/v1.1/LingoShelf-1.1-android-universal.apk.sha256">SHA-256</a> ·
  <a href="https://github.com/seihn2/lingoshelf/releases">所有版本与校验文件</a>
</p>

<p align="center">
  <img src="docs/images/library.png" alt="书架" width="30%">
  <img src="docs/images/reader-tools.png" alt="阅读工具" width="30%">
  <img src="docs/images/library-dark.png" alt="深色书架" width="30%">
</p>

## 快速开始

1. 下载通用 APK 后核对同名 `.sha256` 校验文件，同签名安装包可直接覆盖旧版 LingoShelf。
2. 在书架点击 `+` 导入 EPUB 文件，轻点继续阅读卡即可回到上次位置。
3. 长按词句即可查词或翻译，并将释义与例句保存到底栏生词本。生词本支持按语种筛选，右上角提供笔记入口。
4. 新版设置首页可直接进入阅读、翻译、AI 设置与离线词典，WebDAV 和备份功能位于同步中。

[**使用指南**](docs/usage.md) · [故障排查](docs/troubleshooting.md) · [反馈问题](https://github.com/seihn2/lingoshelf/issues/new/choose)

## 实用功能

- **多语言阅读**　划词默认翻译为一种目标语言，也可按需添加更多语种。全文多语对照时，可分别设置提前翻译和参考上下文的字符数上限。
- **离线词典**　可按需下载英英、英中、日中、日日、中中五种离线词库。支持导入部分 MDict 2.x（MDX/MDD）词库。
- **AI 精读**　阅读时可在语境中查词、识别短语、拆解长句并逐步查看译文。续读时还能回顾前情、记录每本书的专属术语，并创建自定义 AI 技能。
- **排版**　支持日语假名注音，内置 10 款中、英、日、法衬线与无衬线阅读字体，可离线预览并按需下载。

## 联网与隐私

本地阅读与已下载词典完全离线可用。AI（含 OpenAI Responses）、在线翻译与可选的 OpenAI TTS 会将相关文本发往所选服务商，可能产生费用。WebDAV 同步为可选项。

[隐私说明](docs/privacy.md) · [使用条款](docs/terms.md)

## 本地构建

需准备 Flutter 3.47.2、JDK 17、Android SDK 36、NDK 28.2.13676358、Node.js 与 Git。

```bash
git clone https://github.com/seihn2/lingoshelf.git
cd lingoshelf
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs

flutter test
node --test test/epub_spine_test.mjs
flutter build apk --debug
```

反馈问题请附上应用版本、设备型号与复现步骤，并移除密钥和私密书摘。

[**贡献与构建**](CONTRIBUTING.md) · [反馈问题](https://github.com/seihn2/lingoshelf/issues/new/choose)

## 许可与致谢

LingoShelf 为独立维护项目，基于 Anxcye 开发的 [Anx Reader 1.15.0 Beta 3](https://github.com/Anxcye/anx-reader)，保留原作者的 [MIT](LICENSE) 版权声明。字体与词典分别遵循各自许可。
